import Foundation
import SathiCore
import SathiTestSupport
import Testing

@MainActor
@Suite("Engine edit moves an activity to another day")
struct EngineActivityMoveDayTests {
    private let spec = Activity(
        text: "Spec", category: "Coding", start: day(2026, 3, 4, 10), end: day(2026, 3, 4, 11),
        calendarID: "work", eventID: "ev9"
    )

    private func key(_ m: Int, _ d: Int) -> DayKey {
        DayKey(day(2026, m, d, 12), calendar: .current)
    }

    private func edit(_ start: Date, _ end: Date, _ choice: ActivityCalendarChoice = .keep) -> ActivityEdit {
        ActivityEdit(text: "Spec", category: "Coding", start: start, end: end, calendar: choice)
    }

    @Test func aRowMovesToAnotherDay() {
        let h = EngineHarness.tracker(at: day(2026, 3, 10, 9), activities: [spec])
        #expect(h.engine.editActivity(spec.id, edit(day(2026, 3, 6, 10), day(2026, 3, 6, 11))) == .saved(spec.id))
        #expect(h.engine.activityDay(key(3, 6)).activities.map(\.id) == [spec.id])
        #expect(h.engine.activityDay(key(3, 4)).activities.isEmpty)
        #expect(h.saved.count == 1)
    }

    @Test func aRowMovesToAnotherMonth() {
        let h = EngineHarness.tracker(at: day(2026, 4, 10, 9), activities: [spec])
        #expect(h.engine.editActivity(spec.id, edit(day(2026, 4, 2, 10), day(2026, 4, 2, 11))) == .saved(spec.id))
        let april = h.activities.month(MonthKey(day(2026, 4, 2), calendar: .current)).items
        let march = h.activities.month(MonthKey(day(2026, 3, 4), calendar: .current)).items
        #expect(april.map(\.id) == [spec.id])
        #expect(april.first?.start == day(2026, 4, 2, 10))
        #expect(!march.contains { $0.id == spec.id })
        #expect(h.engine.activityDay(key(4, 2)).activities.map(\.id) == [spec.id])
        #expect(h.engine.activityDay(key(3, 4)).activities.isEmpty)
    }

    @Test func theRowsCalendarEventMovesWithIt() {
        let h = EngineHarness.tracker(at: day(2026, 3, 10, 9), activities: [spec])
        h.engine.editActivity(spec.id, edit(day(2026, 3, 6, 10), day(2026, 3, 6, 11)))
        let moves = h.calendarWriter.updated + h.calendarWriter.timesUpdated
        #expect(moves.contains { $0.0 == "ev9" && $0.1.start == day(2026, 3, 6, 10) && $0.1.end == day(2026, 3, 6, 11) })
        #expect(h.calendarWriter.saved.isEmpty)
        #expect(h.calendarWriter.deleted.isEmpty)
        #expect(h.saved.first?.eventID == "ev9")
        #expect(h.saved.first?.calendarID == "work")
    }

    @Test func anOverlapOnTheNewDayIsRefused() {
        let other = Activity(text: "Review", category: "Coding", start: day(2026, 3, 6, 10, 30), end: day(2026, 3, 6, 12))
        let h = EngineHarness.tracker(at: day(2026, 3, 10, 9), activities: [spec, other])
        #expect(h.engine.editActivity(spec.id, edit(day(2026, 3, 6, 10), day(2026, 3, 6, 11))) == .overlap)
        #expect(h.saved.first { $0.id == spec.id }?.start == day(2026, 3, 4, 10))
        #expect(h.calendarWriter.updated.isEmpty)
        #expect(h.calendarWriter.timesUpdated.isEmpty)
    }

    @Test func aMoveIntoTheFutureIsRefused() {
        let h = EngineHarness.tracker(at: day(2026, 3, 5, 9), activities: [spec])
        #expect(h.engine.editActivity(spec.id, edit(day(2026, 3, 6, 10), day(2026, 3, 6, 11))) == .inFuture)
        #expect(h.saved.first?.start == day(2026, 3, 4, 10))
    }
}
