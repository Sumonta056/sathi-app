import Foundation
@testable import SathiCore
import SathiTestSupport
import Testing

@MainActor
@Suite("Engine builds the calendar block popup info")
struct EngineCalendarBlockInfoTests {
    private func laid(_ b: CalendarBlock) -> CalendarLaidBlock {
        CalendarBlockInfoTests.laid(b)
    }

    private func info(_ e: CalendarEventInfo, at now: Date? = nil, among: [CalendarLaidBlock] = []) -> CalendarBlockInfo? {
        let h = EngineHarness.tracker(at: wed(10))
        h.useEvents([e])
        guard let block = h.pageDay.blocks.first(where: { $0.title == e.title }) else { return nil }
        h.clock.now = now ?? e.start
        return h.engine.calendarBlockInfo(laid(block), among: among)
    }

    @Test func anEventGetsItsTitleKindAndRoundedTime() {
        let i = info(meeting(from: wed(14), to: wed(15)))
        #expect(i?.kind == .event)
        #expect(i?.title == "Standup")
        #expect(i?.time == "2:00 – 3:00 PM")
        #expect(i?.length == "1h")
    }

    @Test func startShowsFiveMinutesBeforeTheStartButNotSix() {
        let e = meeting(from: wed(14), to: wed(15))
        #expect(info(e, at: wed(13, 55))?.canStart == true)
        #expect(info(e, at: wed(13, 54))?.canStart == false)
    }

    @Test func startUsesTheEngineClock() {
        let e = meeting(from: wed(14), to: wed(15))
        #expect(info(e, at: wed(14, 30))?.canStart == true)
        #expect(info(e, at: wed(15))?.canStart == false)
    }

    @Test func startIsHiddenWhenTheTrackerIsOff() {
        let e = meeting(from: wed(14), to: wed(15))
        let h = EngineHarness.tracker(at: wed(10))
        h.useEvents([e])
        let block = h.pageDay.blocks.first { $0.title == e.title }
        h.engine.data.prefs.tracker.isOn = false
        h.clock.now = e.start
        #expect(block.map { h.engine.calendarBlockInfo(laid($0), among: []).canStart } == false)
    }

    @Test func anEventListsTheDoneDuringActivitiesItIsGiven() {
        let e = meeting(from: wed(14), to: wed(15))
        let a = Activity(text: "Notes", start: wed(14, 5), end: wed(14, 50))
        var done = laid(CalendarBlock(
            id: "n", title: "Notes", interval: a.interval, style: .activity(category: nil),
            source: .activity(a, running: false), isAllDay: false, activityIDs: [a.id]
        ))
        done.doneDuring = EventRules.key(e)
        let i = info(e, among: [done])
        #expect(i?.doneDuring.map(\.title) == ["Notes"])
        #expect(i?.doneDuring.first?.length == "45m")
    }

    @Test func openRemindersOpensTheRemindersApp() {
        let h = EngineHarness(at: wed(10))
        h.engine.openReminders()
        #expect(h.links.opened == [URL(fileURLWithPath: "/System/Applications/Reminders.app")])
    }
}
