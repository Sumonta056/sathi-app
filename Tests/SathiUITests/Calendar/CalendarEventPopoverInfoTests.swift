import Foundation
@testable import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite("Calendar event popup date chip and details")
struct CalendarEventPopoverInfoTests {
    private let standup = CalendarEventInfo(id: "s", title: "Standup", start: day(2026, 3, 4, 9), end: day(2026, 3, 4, 10), calendarID: "work")
    private let notesRow = CalendarInfoRow(id: "n", title: "Scrum notes", time: "9:05 – 9:50 AM", length: "45m")

    private func harness(at now: Date = day(2026, 3, 4, 12), tracker: Bool = false) -> EngineHarness {
        let h = EngineHarness(at: now) { $0.prefs.tracker.isOn = tracker }
        h.calendarWriter.eventsValue = [standup]
        _ = h.engine.calendarPageBase(.containing(day(2026, 3, 4, 12), kind: .day, calendar: h.engine.rangeCalendar))
        return h
    }

    private func info(canStart: Bool = false, doneDuring: [CalendarInfoRow] = []) -> CalendarBlockInfo {
        CalendarBlockInfo(
            id: "s", kind: .event, title: "Standup", time: "9:00 – 10:00 AM", length: "1h", doneDuring: doneDuring, canStart: canStart
        )
    }

    private func popup(
        _ h: EngineHarness, _ form: CalendarEventForm, info: CalendarBlockInfo? = nil
    ) throws -> InspectableView<ViewType.ClassifiedView> {
        try hosted(CalendarEventPopover(form: form, info: info, onClose: {}), h).inspect()
    }

    private func has(_ sut: InspectableView<ViewType.ClassifiedView>, id: String) -> Bool {
        (try? sut.find(viewWithAccessibilityIdentifier: id)) != nil
    }

    private func texts(_ sut: InspectableView<ViewType.ClassifiedView>) -> [String] {
        sut.findAll(ViewType.Text.self).compactMap { try? $0.string() }
    }

    @Test func aNewEventHasTheDateChip() throws {
        let h = harness()
        let sut = try popup(h, h.engine.calendarPageNewEvent(at: day(2026, 3, 4, 9, 10)))
        let chip = try sut.find(viewWithAccessibilityIdentifier: "calendar.date.chip")
        #expect(throws: Never.self) { try chip.find(text: "Wed 4 Mar") }
    }

    @Test func anEditedEventHasTheDateChip() throws {
        let h = harness()
        #expect(try has(popup(h, h.engine.calendarPageForm(for: standup)), id: "calendar.date.chip"))
    }

    @Test func doneDuringRowsShowTitleTimeAndLength() throws {
        let h = harness()
        let found = try texts(popup(h, h.engine.calendarPageForm(for: standup), info: info(doneDuring: [notesRow])))
        #expect(found.contains("Scrum notes"))
        #expect(found.contains { $0.contains("9:05 – 9:50 AM") })
        #expect(found.contains { $0.contains("45m") })
    }

    @Test func noDoneDuringRowsShowNoDoneDuringTitles() throws {
        let h = harness()
        let found = try texts(popup(h, h.engine.calendarPageForm(for: standup), info: info()))
        #expect(!found.contains("Scrum notes"))
    }

    @Test func startShowsOnlyWhenTheEventCanStart() throws {
        let h = harness()
        let form = h.engine.calendarPageForm(for: standup)
        #expect(try has(popup(h, form, info: info(canStart: true)), id: "calendar.event.start"))
        #expect(try !has(popup(h, form, info: info(canStart: false)), id: "calendar.event.start"))
        #expect(try !has(popup(h, form), id: "calendar.event.start"))
    }

    @Test func startStartsAnActivityFromTheEvent() throws {
        let h = harness(at: day(2026, 3, 4, 9, 10), tracker: true)
        let sut = try popup(h, h.engine.calendarPageForm(for: standup), info: info(canStart: true))
        try sut.find(ViewType.Button.self, where: { (try? $0.accessibilityIdentifier()) == "calendar.event.start" }).tap()
        #expect(h.engine.data.live.tracker.running?.sourceEventID == "s")
    }

    @Test func aSavedEventHasOpenInCalendar() throws {
        let h = harness()
        let sut = try popup(h, h.engine.calendarPageForm(for: standup), info: info())
        let open = try sut.find(ViewType.Button.self, where: { (try? $0.accessibilityIdentifier()) == "calendar.event.open" })
        try open.tap()
        #expect(h.links.opened.map(\.absoluteString) == ["ical://ekevent/s"])
    }

    @Test func aNewEventHasNoOpenInCalendar() throws {
        let h = harness()
        #expect(try !has(popup(h, h.engine.calendarPageNewEvent(at: day(2026, 3, 4, 9, 10))), id: "calendar.event.open"))
    }
}
