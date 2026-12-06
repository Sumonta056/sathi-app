import Foundation
import SathiCore
import SathiTestSupport
import Testing

@Suite("Manual merge check for Away rows")
struct ManualMergeAwayTests {
    private let cal = Calendar.current
    private static let sleepText = Copywriter.trackerAwayText(.other, name: "Sleep")

    private func sleep(_ h1: Int, _ h2: Int) -> Activity {
        Activity(kind: .away, text: Self.sleepText, start: wed(h1), end: wed(h2), awayPlace: .other, awayPlaceName: "Sleep")
    }

    private func unnamed(_ h1: Int, _ h2: Int) -> Activity {
        Activity(kind: .away, text: Copywriter.trackerAwayText(nil), start: wed(h1), end: wed(h2))
    }

    private func lunch(_ h1: Int, _ h2: Int) -> Activity {
        Activity(kind: .away, text: Copywriter.trackerAwayText(.lunch), start: wed(h1), end: wed(h2), awayPlace: .lunch)
    }

    private func work(_ text: String, _ h1: Int, _ h2: Int) -> Activity {
        Activity(text: text, category: "Work", start: wed(h1), end: wed(h2))
    }

    private func check(_ selected: [Activity], in rows: [Activity]) -> ManualMergeCheck {
        ManualMergeCheck.check(Set(selected.map(\.id)), dayRows: rows, calendar: cal)
    }

    private func plan(_ c: ManualMergeCheck) -> ManualMergePlan? {
        if case let .ok(p) = c { return p }
        return nil
    }

    private func block(_ c: ManualMergeCheck) -> ManualMergeBlock? {
        if case let .blocked(b) = c { return b }
        return nil
    }

    @Test func fourAdjacentSleepRowsMergeIntoOneSleepRow() throws {
        let a = sleep(0, 1), b = sleep(1, 2), c = sleep(2, 3), d = sleep(3, 4)
        let p = try #require(plan(check([a, b, c, d], in: [a, b, c, d])))
        #expect(p.merged.id == a.id)
        #expect(p.merged.kind == .away)
        #expect(p.merged.start == wed(0))
        #expect(p.merged.end == wed(4))
        #expect(p.merged.awayPlace == .other)
        #expect(p.merged.awayPlaceName == "Sleep")
        #expect(p.merged.text == Self.sleepText)
        #expect(p.merged.category == nil)
        #expect(p.rows.map(\.id) == [a.id, b.id, c.id, d.id])
        #expect(p.removedAway.isEmpty)
        #expect(p.keptEventRow == nil)
        #expect(p.droppedEventRows.isEmpty)
    }

    @Test func unsortedSelectionStillKeepsTheFirstRow() throws {
        let a = sleep(0, 1), b = sleep(2, 3)
        let p = try #require(plan(check([b, a], in: [b, a])))
        #expect(p.merged.id == a.id)
        #expect(p.merged.start == wed(0))
        #expect(p.merged.end == wed(3))
    }

    @Test func theEndIsTheLatestSelectedEnd() throws {
        let a = sleep(0, 1), b = sleep(1, 5), c = sleep(2, 3)
        let p = try #require(plan(check([a, b, c], in: [a, b, c])))
        #expect(p.merged.end == wed(5))
    }

    @Test func anUnselectedUnnamedAwayBetweenSleepRowsIsAbsorbed() throws {
        let a = sleep(0, 1), gap = unnamed(1, 2), b = sleep(2, 3)
        let p = try #require(plan(check([a, b], in: [a, gap, b])))
        #expect(p.removedAway.map(\.id) == [gap.id])
        #expect(p.rows.map(\.id) == [a.id, b.id])
        #expect(p.merged.awayPlaceName == "Sleep")
        #expect(p.merged.end == wed(3))
    }

    @Test func aSelectedUnnamedAwayFirstKeepsItsIdAndTheSleepPlace() throws {
        let gap = unnamed(0, 1), a = sleep(1, 2), b = sleep(2, 3)
        let p = try #require(plan(check([gap, a, b], in: [gap, a, b])))
        #expect(p.merged.id == gap.id)
        #expect(p.merged.kind == .away)
        #expect(p.merged.start == wed(0))
        #expect(p.merged.end == wed(3))
        #expect(p.merged.awayPlace == .other)
        #expect(p.merged.awayPlaceName == "Sleep")
        #expect(p.merged.text == Self.sleepText)
        #expect(p.rows.map(\.id) == [gap.id, a.id, b.id])
    }

    @Test func twoUnnamedAwayRowsMergeIntoAnUnnamedAway() throws {
        let a = unnamed(9, 10), b = unnamed(11, 12)
        let p = try #require(plan(check([a, b], in: [a, b])))
        #expect(p.merged.id == a.id)
        #expect(p.merged.kind == .away)
        #expect(p.merged.awayPlace == nil)
        #expect(p.merged.awayPlaceName == nil)
        #expect(p.merged.text == Copywriter.trackerAwayText(nil))
        #expect(p.merged.start == wed(9))
        #expect(p.merged.end == wed(12))
    }

    @Test func twoLunchRowsMergeAndKeepLunch() throws {
        let a = lunch(12, 13), b = lunch(13, 14)
        let p = try #require(plan(check([a, b], in: [a, b])))
        #expect(p.merged.awayPlace == .lunch)
        #expect(p.merged.awayPlaceName == nil)
        #expect(p.merged.text == Copywriter.trackerAwayText(.lunch))
    }

    @Test func sleepAndLunchHaveDifferentPlaces() {
        let a = sleep(11, 12), b = lunch(12, 13)
        #expect(block(check([a, b], in: [a, b])) == .differentPlaces)
    }

    @Test func otherPlacesWithDifferentNamesHaveDifferentPlaces() {
        let a = sleep(0, 1)
        let gym = Activity(
            kind: .away, text: Copywriter.trackerAwayText(.other, name: "Gym"), start: wed(1), end: wed(2),
            awayPlace: .other, awayPlaceName: "Gym"
        )
        #expect(block(check([a, gym], in: [a, gym])) == .differentPlaces)
    }

    @Test func anUnselectedWorkRowBetweenSleepRowsBlocks() {
        let a = sleep(0, 1), mid = work("Code", 1, 2), b = sleep(2, 3)
        #expect(block(check([a, b], in: [a, mid, b])) == .rowBetween)
    }

    @Test func anUnselectedLunchRowBetweenSleepRowsBlocks() {
        let a = sleep(10, 11), mid = lunch(11, 12), b = sleep(12, 13)
        #expect(block(check([a, b], in: [a, mid, b])) == .rowBetween)
    }

    @Test func otherRowsBetweenSleepRowsBlockWithTheirOwnReason() {
        let a = sleep(0, 1), b = sleep(2, 3)
        let buddy = Activity(kind: .buddy, text: "Water", start: wed(1), end: wed(2))
        let ev = Activity(kind: .event, text: "Standup", start: wed(1), end: wed(2))
        let tb = Activity(kind: .timeBlock, text: "Focus", start: wed(1), end: wed(2))
        #expect(block(check([a, b], in: [a, buddy, b])) == .buddyRow)
        #expect(block(check([a, b], in: [a, ev, b])) == .eventRow)
        #expect(block(check([a, b], in: [a, tb, b])) == .timeBlockRow)
    }

    @Test func rowsOutsideTheAwaySpanAreIgnored() {
        let before = work("Early", 5, 6), a = sleep(7, 8), b = sleep(8, 9), after = work("Late", 10, 11)
        #expect(plan(check([a, b], in: [before, a, b, after])) != nil)
    }

    @Test func workRowsWithASelectedSleepRowStillGiveNamedAway() {
        let a = work("Code", 9, 10), s = sleep(10, 11), b = work("Mail", 11, 12)
        #expect(block(check([a, s, b], in: [a, s, b])) == .namedAway)
    }

    @Test func oneAwayRowIsTooFew() {
        let a = sleep(0, 1), b = sleep(1, 2)
        #expect(block(check([a], in: [a, b])) == .tooFew)
    }

    @Test func differentPlacesHasItsOwnLine() {
        #expect(Copywriter.mergeBlocked(.differentPlaces) == "Away rows with different places cannot merge.")
        let others: [ManualMergeBlock] = [
            .tooFew,
            .notStored,
            .differentDays,
            .eventRow,
            .buddyRow,
            .timeBlockRow,
            .namedAway,
            .rowBetween,
            .awayUndo
        ]
        #expect(!others.map(Copywriter.mergeBlocked).contains(Copywriter.mergeBlocked(.differentPlaces)))
    }
}
