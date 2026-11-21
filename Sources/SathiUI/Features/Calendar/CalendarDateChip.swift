import SathiCore
import SwiftUI

struct CalendarDateChip: View {
    @Binding var day: DayKey
    let accent: Color
    @State private var isOpen = false
    @State private var offset = 0
    @EnvironmentObject var e: Engine

    var body: some View {
        Button {
            offset = 0
            isOpen.toggle()
        } label: {
            Text(verbatim: Copywriter.calendarEventDate(day, calendar: e.rangeCalendar))
                .font(Typography.chip)
                .foregroundStyle(Night.text)
                .fixedSize()
                .padding(UIMetrics.timeButtonPadding)
                .background(RoundedRectangle(cornerRadius: UIMetrics.buttonRadius, style: .continuous).fill(Night.bg))
                .overlay(
                    RoundedRectangle(cornerRadius: UIMetrics.buttonRadius, style: .continuous)
                        .strokeBorder(TimeMenu.border(isOpen: isOpen, active: true, accent: accent), lineWidth: UIMetrics.chipBorder)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .fixedSize()
        .accessibilityIdentifier("calendar.date.chip")
        .popover(isPresented: $isOpen, arrowEdge: .bottom) {
            MonthDayGrid(month: month, accent: accent, offset: $offset, markedValue: Copywriter.todoDueMarked) { key in
                day = key
                isOpen = false
            }
        }
    }

    private var month: DayOffMonth {
        let g = Calendar.gregorian(in: e.rangeCalendar.timeZone)
        return TodoDueMonth.month(selected: day.start(in: g), offset: offset, calendar: g)
    }
}
