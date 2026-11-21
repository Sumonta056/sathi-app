import Foundation
import SathiCore
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite("Activity add away switch")
struct ActivityAddAwaySwitchTests {
    typealias Fix = ActivityViewSupport

    private var dayStart: Date { Fix.key(4).start(in: Fix.calendar) }

    private func adding() -> ActivityEditDraft {
        ActivityEditDraft.adding(start: Fix.at(4, 7), end: Fix.at(4, 8), calendar: Fix.calendar)
    }

    private func section(_ d: ActivityEditDraft) -> ActivityEditSection {
        ActivityEditSection(
            draft: d, title: "Add activity", accent: Night.tracker,
            categories: ActivityCategory.defaults, calendars: Fix.calendars, dayStart: dayStart,
            calendar: Fix.calendar, save: { _ in .saved(ActivityID()) }, delete: nil, close: {}
        )
    }

    @Test func anAddingDraftCanSwitchAndStartsAsWork() {
        let d = adding()
        #expect(d.canSwitchKind)
        #expect(!d.isAway)
        #expect(d.kindChange == nil)
        #expect(d.edit(dayStart: dayStart, calendar: Fix.calendar).kind == nil)
    }

    @Test func switchingOnAndPickingAUserPlaceSendsAnAwayAdd() {
        var d = adding()
        d.setAway(true)
        d.pickPlace(named: "Sleep")
        #expect(d.isAway)
        #expect(d.kindChange == .away)
        #expect(!d.showsCalendar)
        let e = d.edit(dayStart: dayStart, calendar: Fix.calendar)
        #expect(e.kind == .away)
        #expect(e.awayPlace == .other)
        #expect(e.awayPlaceName == "Sleep")
        #expect(e.start == Fix.at(4, 7))
        #expect(e.end == Fix.at(4, 8))
    }

    @Test func switchingOnAndPickingABuiltInPlaceSendsThatPlace() {
        var d = adding()
        d.setAway(true)
        d.pickPlace(.lunch)
        let e = d.edit(dayStart: dayStart, calendar: Fix.calendar)
        #expect(e.kind == .away)
        #expect(e.awayPlace == .lunch)
        #expect(e.awayPlaceName == nil)
    }

    @Test func switchingOffAgainGoesBackToAWorkAdd() {
        var d = adding()
        d.setAway(true)
        #expect(d.isAway)
        d.setAway(false)
        #expect(!d.isAway)
        #expect(d.kindChange == nil)
        #expect(d.showsCalendar)
        #expect(d.edit(dayStart: dayStart, calendar: Fix.calendar).kind == nil)
    }

    @Test func theAddSectionShowsTheSwitch() {
        #expect(throws: Never.self) { try section(adding()).inspect().find(viewWithAccessibilityIdentifier: "activity.away.switch") }
    }

    @Test func theAddPanelPassesTheUserPlaces() throws {
        let panel = ActivityEditPanel(
            day: Fix.day(), target: .add(DateInterval(start: Fix.at(4, 7), end: Fix.at(4, 8))),
            categories: ActivityCategory.defaults, calendar: Fix.calendar, calendars: Fix.calendars,
            calendarNames: [:], places: ["Sleep"], actions: ActivityDayActions(), editing: .constant(nil)
        )
        let section = try panel.inspect().find(ActivityEditSection.self).actualView()
        #expect(section.places == ["Sleep"])
    }

    @Test func thePlainNewDraftStillCannotSwitch() {
        let d = ActivityEditDraft(start: Fix.at(4, 7), end: Fix.at(4, 8), calendar: Fix.calendar)
        #expect(!d.canSwitchKind)
    }
}
