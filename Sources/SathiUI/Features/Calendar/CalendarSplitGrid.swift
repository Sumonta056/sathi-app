import SathiCore
import SwiftUI

struct CalendarSplitGrid: View {
    let range: CalendarPageRange
    let data: CalendarPageData
    let now: Date
    let calendar: Calendar
    let categories: [ActivityCategory]
    var actions = CalendarGridActions()
    var popover: Binding<CalendarPopoverTarget?> = .constant(nil)
    var narrow = false
    var calendarNames: [String: String] = [:]
    var measured: (CalendarSplitMeasure) -> Void = { _ in }
    private var grid: CalendarGridLayout { data.grid ?? CalendarGridLayout(rows: [], days: [:], height: 0, pointsPerMinute: 0) }

    static func column(total: CGFloat, days: Int) -> CGFloat {
        max(0, total - UIMetrics.calendarHourLabelWidth) / CGFloat(max(1, days))
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: UIMetrics.calendarGridRadius, style: .continuous)
        GeometryReader { geo in
            let column = Self.column(total: geo.size.width, days: range.days.count)
            VStack(spacing: 0) {
                header(column)
                if !data.allDay.isEmpty {
                    CalendarAllDayRow(days: range.days, blocks: data.allDay, categories: categories, calendar: calendar)
                        .fixedSize(horizontal: false, vertical: true)
                    line
                }
                scroller(column)
            }
            .onAppear { measured(CalendarSplitMeasure(column: column, kind: range.kind)) }
            .onChange(of: CalendarSplitMeasure(column: column, kind: range.kind)) { measured($0) }
        }
        .background(shape.fill(Night.card))
        .clipShape(shape)
        .overlay(shape.strokeBorder(Night.border, lineWidth: UIMetrics.cardBorder))
    }

    @ViewBuilder private func header(_ column: CGFloat) -> some View {
        if range.kind == .week {
            CalendarWeekHeaders(days: range.days, today: today, calendar: calendar, column: column)
            line
        } else if let day = range.days.first {
            HStack(spacing: 0) {
                Color.clear.frame(width: UIMetrics.calendarHourLabelWidth)
                CalendarDayHeader(
                    blocks: grid.days[day] ?? [],
                    actualWidth: CalendarSplitGeometry.halves(column: column, kind: .day).actualWidth
                )
                .frame(width: column, alignment: .leading)
            }
            .frame(height: UIMetrics.calendarSplitLabelHeight)
            line
        }
    }

    private var today: DayKey { CalendarPageDay.key(holding: now, calendar: calendar) }
    private var showsNow: Bool { range.days.contains(today) }

    private var line: some View {
        Night.divider.frame(height: UIMetrics.calendarLine)
    }

    private func scroller(_ column: CGFloat) -> some View {
        ScrollViewReader { proxy in
            ScrollView(.vertical, showsIndicators: false) {
                HStack(alignment: .top, spacing: 0) {
                    CalendarSplitRail(grid: grid, now: showsNow ? now : nil, day: today, calendar: calendar)
                    columns(column)
                        .background(alignment: .topLeading) { lines(column) }
                }
                .frame(height: CGFloat(grid.height), alignment: .top)
            }
            .onAppear { proxy.scrollTo(initialRow, anchor: .top) }
            .onChange(of: range) {
                proxy.scrollTo(CalendarSplitClock.initialRow(grid, range: $0, now: now, calendar: calendar), anchor: .top)
            }
        }
    }

    private func lines(_ column: CGFloat) -> some View {
        CalendarSplitLines(
            grid: grid, showsFoldText: range.kind == .week, columns: range.days.count, width: column, kind: range.kind
        )
    }

    private var initialRow: Int {
        CalendarSplitClock.initialRow(grid, range: range, now: now, calendar: calendar)
    }

    private func columns(_ width: CGFloat) -> some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(range.days, id: \.self) { day in
                CalendarSplitColumn(
                    day: day, kind: range.kind, blocks: grid.days[day] ?? [], grid: grid, width: width, now: day == today ? now : nil,
                    calendar: calendar, categories: categories, narrow: narrow, calendarNames: calendarNames,
                    actions: actions, popover: popover
                )
            }
        }
    }
}
