import SathiCore
import SwiftUI

extension CalendarPage {
    static func kind(_ block: CalendarBlock, engine: Engine) -> CalendarPopoverKind? {
        switch block.source {
        case let .event(info):
            return .event(engine.calendarPageForm(for: info), nil)
        case let .activity(a, running):
            guard !running else { return nil }
            return .activity(a.id, DayKey(a.start, calendar: engine.rangeCalendar))
        case .todo:
            return nil
        }
    }

    static func newEvent(at slot: Date, engine: Engine) -> CalendarEventForm {
        engine.calendarPageNewEvent(at: slot)
    }

    static func tap(_ block: CalendarBlock, day: DayKey, anchor: CGRect, engine: Engine, focus: inout CalendarPageFocus) {
        guard let kind = kind(block, engine: engine) else { return }
        focus.popover = CalendarPopoverTarget(day: day, anchor: anchor, kind: kind)
    }

    func gridActions() -> CalendarGridActions {
        .page(engine: e, focus: $focus, failure: $failure)
    }

    @ViewBuilder func side(_ data: CalendarPageData, kind: ReportRange) -> some View {
        if !layout.isNarrow, e.data.prefs.calendarPage.sidePanelShown(for: kind) {
            stats(data, kind: kind).frame(width: UIMetrics.calendarSideWidth)
        }
    }

    @ViewBuilder func floating(_ data: CalendarPageData, kind: ReportRange) -> some View {
        if layout.isNarrow, narrowStats {
            CalendarFloatingPanel { stats(data, kind: kind) }
        }
    }

    private func stats(_ data: CalendarPageData, kind: ReportRange) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            CalendarStatsPanel(stats: data.stats, kind: kind, categories: e.activityCategories)
        }
    }
}
