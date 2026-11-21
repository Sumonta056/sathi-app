import Foundation
@testable import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite("Calendar activity popup")
struct CalendarActivityPopoverTests {
    private static let coding = Activity(text: "Coding", category: "Cat 1", start: day(2026, 3, 4, 10), end: day(2026, 3, 4, 11))
    private static let lunch = Activity(
        kind: .away, text: Copywriter.trackerAwayText(.lunch), start: day(2026, 3, 4, 12), end: day(2026, 3, 4, 12, 30), awayPlace: .lunch
    )
    private static let categories = (1 ... 12).map { ActivityCategory(name: "Cat \($0)", colorHex: 0x4CC3F5) }

    private func harness() -> EngineHarness {
        EngineHarness(at: day(2026, 3, 4, 15), activities: InMemoryActivityStore(activities: [Self.coding, Self.lunch])) {
            $0.prefs.tracker.isOn = true
            $0.prefs.tracker.categories = Self.categories
        }
    }

    private var march4: DayKey { DayKey(day(2026, 3, 4, 12), calendar: .current) }

    private func popup(_ h: EngineHarness, _ id: ActivityID) throws -> InspectableView<ViewType.ClassifiedView> {
        try hosted(CalendarActivityPopover(id: id, day: march4, onClose: {}), h).inspect()
    }

    @Test func aWorkRowShowsTheFullEditForm() throws {
        let h = harness()
        let sut = try popup(h, Self.coding.id)
        #expect(throws: Never.self) { try sut.find(ActivityEditSection.self) }
        #expect(throws: Never.self) { try sut.find(text: Copywriter.activitiesEditTitle) }
        #expect(Copywriter.activitiesEditTitle == "Edit activity")
        #expect(throws: Never.self) { try sut.find(viewWithAccessibilityIdentifier: "calendar.date.chip") }
        #expect(throws: Never.self) { try sut.find(viewWithAccessibilityIdentifier: "activity.away.switch") }
    }

    @Test func everyCategoryChipShows() throws {
        let h = harness()
        let sut = try popup(h, Self.coding.id)
        for c in h.engine.activityCategories {
            #expect(throws: Never.self) { try sut.find(viewWithAccessibilityIdentifier: "activity.category." + c.name) }
        }
        #expect(h.engine.activityCategories.count == 12)
    }

    @Test func everyWritableCalendarChipShows() throws {
        let h = harness()
        let sut = try popup(h, Self.coding.id)
        for c in h.calendarWriter.choices {
            #expect(throws: Never.self) { try sut.find(viewWithAccessibilityIdentifier: "activity.calendar." + c.id) }
        }
    }

    @Test func anAwayRowShowsTheFormWithTheAwaySwitch() throws {
        let h = harness()
        let sut = try popup(h, Self.lunch.id)
        #expect(throws: Never.self) { try sut.find(ActivityEditSection.self) }
        #expect(throws: Never.self) { try sut.find(viewWithAccessibilityIdentifier: "activity.away.switch") }
        #expect(throws: Never.self) { try sut.find(viewWithAccessibilityIdentifier: "calendar.date.chip") }
    }

    @Test func theDateChipShowsTheRowsDay() throws {
        let h = harness()
        let chip = try popup(h, Self.coding.id).find(viewWithAccessibilityIdentifier: "calendar.date.chip")
        #expect(throws: Never.self) { try chip.find(text: "Wed 4 Mar") }
    }

    @Test func aRowThatIsNotStoredShowsNoForm() throws {
        let h = harness()
        let sut = try popup(h, ActivityID())
        #expect((try? sut.find(ActivityEditSection.self)) == nil)
    }
}

@Suite("Calendar activity popup page day")
struct CalendarActivityPopoverDayShiftTests {
    @Test func aRowBeforeSixAMBelongsToThePreviousPageDay() {
        let cal = FixedZone.berlin.calendar
        #expect(CalendarActivityPopover.dayShift(FixedZone.berlin.date(2026, 3, 5, 1), calendar: cal) == 1)
        #expect(CalendarActivityPopover.dayShift(FixedZone.berlin.date(2026, 3, 5, 9), calendar: cal) == 0)
    }
}
