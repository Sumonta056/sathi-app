import Foundation
import SathiCore
import SathiTestSupport
import Testing

@MainActor
@Suite("Engine manual merge of Away rows")
struct EngineManualMergeAwayRowsTests {
    private static let sleepText = Copywriter.trackerAwayText(.other, name: "Sleep")

    private func sleep(_ h1: Int, _ h2: Int) -> Activity {
        Activity(kind: .away, text: Self.sleepText, start: wed(h1), end: wed(h2), awayPlace: .other, awayPlaceName: "Sleep")
    }

    private func unnamed(_ h1: Int, _ h2: Int) -> Activity {
        Activity(kind: .away, text: Copywriter.trackerAwayText(nil), start: wed(h1), end: wed(h2))
    }

    private func harness(_ rows: [Activity]) -> EngineHarness {
        EngineHarness.tracker(at: wed(13), activities: rows)
    }

    @Test func fourSleepRowsAreStoredAsOneSleepRow() {
        let a = sleep(0, 1), b = sleep(1, 2), c = sleep(2, 3), d = sleep(3, 4)
        let h = harness([a, b, c, d])
        #expect(h.engine.mergeActivities([a.id, b.id, c.id, d.id]) == .merged(a.id))
        #expect(h.saved.count == 1)
        let row = h.saved.first
        #expect(row?.id == a.id)
        #expect(row?.kind == .away)
        #expect(row?.start == wed(0))
        #expect(row?.end == wed(4))
        #expect(row?.awayPlace == .other)
        #expect(row?.awayPlaceName == "Sleep")
        #expect(row?.text == Self.sleepText)
        #expect(row?.calendarID == nil)
        #expect(row?.eventID == nil)
        #expect(h.calendarWriter.saved.isEmpty)
        #expect(h.calendarWriter.updated.isEmpty)
        #expect(h.calendarWriter.deleted.isEmpty)
    }

    @Test func anUnnamedAwayBetweenIsAbsorbed() {
        let a = sleep(0, 1), gap = unnamed(1, 2), b = sleep(2, 3)
        let h = harness([a, gap, b])
        #expect(h.engine.mergeActivities([a.id, b.id]) == .merged(a.id))
        #expect(h.saved.count == 1)
        #expect(h.saved.first?.end == wed(3))
        #expect(h.saved.first?.awayPlaceName == "Sleep")
    }

    @Test func undoBringsBackEveryRowIncludingTheAbsorbedAway() {
        let a = sleep(0, 1), gap = unnamed(1, 2), b = sleep(2, 3), c = sleep(3, 4)
        let h = harness([a, gap, b, c])
        #expect(h.engine.mergeActivities([a.id, b.id, c.id]) == .merged(a.id))
        #expect(h.engine.mergeUndo != nil)
        #expect(h.engine.undoMerge() == .restored)
        #expect(h.saved == [a, gap, b, c])
        #expect(h.engine.mergeUndo == nil)
    }

    @Test func differentPlacesStoreNothing() {
        let a = sleep(11, 12)
        let lunch = Activity(
            kind: .away, text: Copywriter.trackerAwayText(.lunch), start: wed(12), end: wed(13), awayPlace: .lunch
        )
        let h = harness([a, lunch])
        #expect(h.engine.mergeCheck([a.id, lunch.id]) == .blocked(.differentPlaces))
        #expect(h.engine.mergeActivities([a.id, lunch.id]) == .blocked(.differentPlaces))
        #expect(h.saved == [a, lunch])
    }
}
