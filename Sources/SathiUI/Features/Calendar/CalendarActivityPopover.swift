import SathiCore
import SwiftUI

struct CalendarActivityPopover: View {
    let id: ActivityID
    let day: DayKey
    let onClose: () -> Void
    @EnvironmentObject var e: Engine

    var body: some View {
        Group {
            if let a = e.activityDay(day).activities.first(where: { $0.id == id }) {
                section(a)
            }
        }
        .frame(width: UIMetrics.calendarActivityPopoverWidth)
        .background(Night.card)
    }

    private func section(_ a: Activity) -> some View {
        let calendar = e.rangeCalendar
        let calendars = e.calendarChoices()
        var draft = ActivityEditDraft(a, calendar: calendar, writable: calendars.map(\.id))
        draft.day = day
        let actions = ActivityDayActions.engine(e)
        return ActivityEditSection(
            draft: draft, title: Copywriter.activitiesEditTitle,
            accent: a.kind == .away ? Night.chipText : ActivityColors.color(a.category, in: e.activityCategories),
            categories: e.activityCategories, calendars: calendars, places: e.awayPlaces, calendarNames: e.activityCalendarTitles,
            dayStart: day.start(in: calendar), calendar: calendar, save: { actions.edit(id, $0) },
            delete: {
                guard actions.delete(id) else { return false }
                onClose()
                return true
            },
            close: onClose
        )
    }
}
