import Foundation
import SathiCore
import SathiTestSupport
import Testing

@MainActor
@Suite("Engine add past Away activity")
struct EngineAddPastAwayTests {
    private let work = Activity(text: "Spec", category: "Coding", start: wed(9), end: wed(10))

    private func harness() -> EngineHarness {
        EngineHarness.tracker(at: wed(17), activities: [work])
    }

    private func awayAdd(
        _ start: Date, _ end: Date, place: AwayPlace? = .other, name: String? = "Sleep",
        calendar: ActivityCalendarChoice = .keep
    ) -> ActivityEdit {
        ActivityEdit(
            text: "", category: nil, start: start, end: end,
            awayPlace: place, awayPlaceName: name, calendar: calendar, kind: .away
        )
    }

    @Test func anAwayAddStoresAnAwayRowWithItsPlace() {
        let h = harness()
        guard case let .saved(id) = h.engine.addPastActivity(awayAdd(wed(7), wed(8, 30))) else {
            Issue.record("not saved")
            return
        }
        let row = h.saved.first { $0.id == id }
        #expect(row?.kind == .away)
        #expect(row?.awayPlace == .other)
        #expect(row?.awayPlaceName == "Sleep")
        #expect(row?.text == Copywriter.trackerAwayText(.other, name: "Sleep"))
        #expect(row?.category == nil)
        #expect(row?.calendarID == nil)
        #expect(row?.eventID == nil)
        #expect(row?.start == wed(7))
        #expect(row?.end == wed(8, 30))
    }

    @Test func anAwayAddWithABuiltInPlaceUsesItsText() {
        let h = harness()
        guard case let .saved(id) = h.engine.addPastActivity(awayAdd(wed(12), wed(13), place: .lunch, name: nil)) else {
            Issue.record("not saved")
            return
        }
        let row = h.saved.first { $0.id == id }
        #expect(row?.kind == .away)
        #expect(row?.awayPlace == .lunch)
        #expect(row?.awayPlaceName == nil)
        #expect(row?.text == Copywriter.trackerAwayText(.lunch))
    }

    @Test func anAwayAddWithACalendarWritesNoEvent() {
        let h = harness()
        guard case let .saved(id) = h.engine.addPastActivity(awayAdd(wed(7), wed(8), calendar: .calendar("home"))) else {
            Issue.record("not saved")
            return
        }
        #expect(h.calendarWriter.saved.isEmpty)
        #expect(h.saved.first { $0.id == id }?.calendarID == nil)
        #expect(h.saved.first { $0.id == id }?.eventID == nil)
    }

    @Test func anAwayAddThatOverlapsIsRefused() {
        let h = harness()
        #expect(h.engine.addPastActivity(awayAdd(wed(9, 30), wed(10, 30))) == .overlap)
        #expect(h.saved == [work])
    }

    @Test func anAwayAddThatEndsAfterNowIsRefused() {
        let h = harness()
        #expect(h.engine.addPastActivity(awayAdd(wed(16, 30), wed(17, 10))) == .inFuture)
        #expect(h.saved == [work])
    }

    @Test func anAwayAddPastTheDayEndIsRefused() {
        let h = EngineHarness.tracker(at: day(2026, 3, 5, 9))
        let work = ActivityEdit(text: "Mail", category: "Coding", start: wed(23, 30), end: day(2026, 3, 5, 0, 30))
        let workResult = h.engine.addPastActivity(work)
        #expect(h.saved.isEmpty)
        #expect(h.engine.addPastActivity(awayAdd(wed(23, 30), day(2026, 3, 5, 0, 30))) == workResult)
        #expect(h.saved.isEmpty)
    }

    @Test func anAddWithoutAKindStaysAWorkRow() {
        let h = harness()
        let e = ActivityEdit(text: "Mail", category: "Coding", start: wed(11), end: wed(11, 30))
        guard case let .saved(id) = h.engine.addPastActivity(e) else {
            Issue.record("not saved")
            return
        }
        let row = h.saved.first { $0.id == id }
        #expect(row?.kind == .work)
        #expect(row?.text == "Mail")
        #expect(row?.category == "Coding")
    }

    @Test func aWorkAddWithEmptyTextIsStillRefused() {
        let h = harness()
        let e = ActivityEdit(text: "", category: nil, start: wed(11), end: wed(11, 30))
        #expect(h.engine.addPastActivity(e) == .emptyText)
    }
}
