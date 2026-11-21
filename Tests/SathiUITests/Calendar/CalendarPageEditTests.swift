import Foundation
@testable import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite("Calendar page edit")
struct CalendarPageEditTests {
    private let standup = CalendarEventInfo(id: "s", title: "Standup", start: day(2026, 3, 4, 9), end: day(2026, 3, 4, 10), calendarID: "work")
    private let coding = Activity(text: "Coding", category: "Coding", start: day(2026, 3, 4, 10), end: day(2026, 3, 4, 11))
    private let lunch = Activity(
        kind: .away, text: Copywriter.trackerAwayText(.lunch), start: day(2026, 3, 4, 11, 15), end: day(2026, 3, 4, 11, 45), awayPlace: .lunch
    )
    private let anchor = CGRect(x: 12, y: 40, width: 200, height: 46)

    private final class Box {
        var focus = CalendarPageFocus()
        var failure: String?
        var focusBinding: Binding<CalendarPageFocus> { Binding(get: { self.focus }, set: { self.focus = $0 }) }
        var failureBinding: Binding<String?> { Binding(get: { self.failure }, set: { self.failure = $0 }) }
    }

    private func harness() -> EngineHarness {
        let h = EngineHarness(at: day(2026, 3, 4, 12), activities: InMemoryActivityStore(activities: [coding, lunch])) {
            $0.prefs.tracker.isOn = true
        }
        h.calendarWriter.eventsValue = [standup]
        return h
    }

    private func range(_ h: EngineHarness, _ kind: ReportRange) -> CalendarPageRange {
        .containing(day(2026, 3, 4, 12), kind: kind, calendar: h.engine.rangeCalendar)
    }

    private func key(_ h: EngineHarness) -> DayKey {
        DayKey(day(2026, 3, 4, 12), calendar: h.engine.rangeCalendar)
    }

    private func block(_ h: EngineHarness, _ title: String) throws -> CalendarBlock {
        try #require(h.engine.calendarPageBase(range(h, .day)).blocks.first { $0.title == title })
    }

    private func activityTarget(_ focus: CalendarPageFocus) -> (ActivityID, DayKey)? {
        if case let .activity(id, day) = focus.popover?.kind { return (id, day) }
        return nil
    }

    @Test func anActivityBlockOpensTheActivityPopupOnItsDay() throws {
        let h = harness()
        var focus = CalendarPageFocus()
        try CalendarPage.tap(block(h, "Coding"), day: key(h), anchor: anchor, engine: h.engine, focus: &focus)
        let target = try #require(activityTarget(focus))
        #expect(target.0 == coding.id)
        #expect(target.1 == DayKey(coding.start, calendar: h.engine.rangeCalendar))
        #expect(focus.popover?.anchor == anchor)
        #expect(focus.popover?.day == key(h))
    }

    @Test func anAwayBlockOpensTheActivityPopup() throws {
        let h = harness()
        let away = try #require(h.engine.calendarPageBase(range(h, .day)).blocks.first {
            if case let .activity(a, _) = $0.source { a.id == lunch.id } else { false }
        })
        var focus = CalendarPageFocus()
        CalendarPage.tap(away, day: key(h), anchor: anchor, engine: h.engine, focus: &focus)
        #expect(activityTarget(focus)?.0 == lunch.id)
        #expect(activityTarget(focus)?.1 == DayKey(lunch.start, calendar: h.engine.rangeCalendar))
    }

    @Test func anEventBlockOpensTheEventPopupWithItsValues() throws {
        let h = harness()
        var focus = CalendarPageFocus()
        try CalendarPage.tap(block(h, "Standup"), day: key(h), anchor: anchor, engine: h.engine, focus: &focus)
        #expect(focus.popover?.form == h.engine.calendarPageForm(for: standup))
        #expect(focus.popover?.anchor == anchor)
    }

    @Test func aSecondTapReplacesTheFirstPopup() throws {
        let h = harness()
        var focus = CalendarPageFocus()
        try CalendarPage.tap(block(h, "Coding"), day: key(h), anchor: anchor, engine: h.engine, focus: &focus)
        let second = CGRect(x: 250, y: 0, width: 200, height: 60)
        try CalendarPage.tap(block(h, "Standup"), day: key(h), anchor: second, engine: h.engine, focus: &focus)
        #expect(activityTarget(focus) == nil)
        #expect(focus.popover?.form == h.engine.calendarPageForm(for: standup))
        #expect(focus.popover?.anchor == second)
        try CalendarPage.tap(block(h, "Coding"), day: key(h), anchor: anchor, engine: h.engine, focus: &focus)
        #expect(focus.popover?.form == nil)
        #expect(activityTarget(focus)?.0 == coding.id)
    }

    private func runningHarness() throws -> (EngineHarness, CalendarBlock) {
        let h = harness()
        h.engine.startActivity(ActivityDraft(text: "Focus", length: .minutes(60)))
        h.advance(minutes: 20)
        let running = try #require(h.engine.calendarPageBase(range(h, .day)).blocks.first {
            if case .activity(_, running: true) = $0.source { true } else { false }
        })
        return (h, running)
    }

    @Test func aTapOnTheRunningBlockOpensNothing() throws {
        let (h, running) = try runningHarness()
        var focus = CalendarPageFocus()
        CalendarPage.tap(running, day: key(h), anchor: anchor, engine: h.engine, focus: &focus)
        #expect(focus.popover == nil)
    }

    @Test func aTapOnAnActivityNeverOpensTheEditPanelOnThePage() throws {
        let h = harness()
        var focus = CalendarPageFocus()
        try CalendarPage.tap(block(h, "Coding"), day: key(h), anchor: anchor, engine: h.engine, focus: &focus)
        #expect(activityTarget(focus)?.0 == coding.id)
        let sut = try CalendarPage(range: range(h, .day)).environmentObject(h.engine).inspect()
        #expect((try? sut.find(ActivityEditPanel.self)) == nil)
        #expect(throws: Never.self) { try sut.find(CalendarStatsPanel.self) }
    }

    @Test func theHiddenActionOpensTheAlsoHereList() throws {
        let h = harness()
        let box = Box()
        let actions = CalendarGridActions.page(engine: h.engine, focus: box.focusBinding, failure: box.failureBinding)
        let b = try block(h, "Standup")
        let laid = CalendarLaidBlock(block: b, span: b.interval, half: .plan)
        actions.hidden(key(h), [laid], anchor)
        guard case let .hidden(blocks) = box.focus.popover?.kind else {
            Issue.record("no Also here popup")
            return
        }
        #expect(blocks.map(\.id) == [laid.id])
        #expect(box.focus.popover?.anchor == anchor)
    }

    @Test func anEmptySlotOpensANewEventAtTheSlot() {
        let h = harness()
        let form = CalendarPage.newEvent(at: day(2026, 3, 4, 14, 20), engine: h.engine)
        #expect(form.eventID == nil)
        #expect(form.start == day(2026, 3, 4, 14, 15))
        #expect(form.end == day(2026, 3, 4, 14, 45))
    }

    @Test func everyViewShowsThePanelAndTheHeaderSummaryAndNoLine() throws {
        let h = harness()
        h.engine.setCalendarSidePanelShown(true, for: .week)
        for kind in ReportRange.allCases {
            let sut = try CalendarPage(range: range(h, kind)).environmentObject(h.engine).inspect()
            #expect(throws: Never.self) { try sut.find(CalendarStatsPanel.self) }
            #expect(throws: Never.self) { try sut.find(CalendarPageHeader.self).find(CalendarHeaderSummary.self) }
            let texts = sut.findAll(ViewType.Text.self).compactMap { try? $0.string() }
            #expect(!texts.contains { $0.hasPrefix("Tracked this") })
        }
    }

    @Test func aTapOnABlockCallsTheBlockAction() throws {
        let h = harness()
        let data = h.engine.calendarPage(range(h, .day), metrics: CalendarSplitMetrics.metrics(kind: .day, rowMinutes: 60, narrow: false))
        let grid = try #require(data.grid)
        let blocks = grid.days[key(h)] ?? []
        let standup = try #require(blocks.first { $0.block.title == "Standup" })
        var tapped: [String] = []
        var actions = CalendarGridActions()
        actions.block = { _, b, _ in tapped.append(b.title) }
        let column = CalendarSplitColumn(
            day: key(h), kind: .day, blocks: blocks, grid: grid, width: 500, now: nil, calendar: h.engine.rangeCalendar,
            categories: ActivityCategory.defaults, actions: actions
        )
        try column.inspect().find(viewWithAccessibilityIdentifier: "calendar.split.block." + standup.id).callOnTapGesture()
        #expect(tapped == ["Standup"])
    }
}
