import SathiCore
import SwiftUI

struct CalendarSplitColumn: View {
    let day: DayKey
    let kind: ReportRange
    let blocks: [CalendarLaidBlock]
    let grid: CalendarGridLayout
    let width: CGFloat
    let now: Date?
    let calendar: Calendar
    let categories: [ActivityCategory]
    var narrow = false
    var calendarNames: [String: String] = [:]
    var actions = CalendarGridActions()
    var popover: Binding<CalendarPopoverTarget?> = .constant(nil)

    static func eventColors(_ blocks: [CalendarLaidBlock]) -> [String: Color] {
        Dictionary(blocks.flatMap { [$0] + $0.hidden }.compactMap { b in
            if case let .event(hex) = b.block.style { return (b.id, Color(hex: hex)) }
            return nil
        }) { first, _ in first }
    }

    static func calendarName(_ laid: CalendarLaidBlock, names: [String: String]) -> String? {
        guard case let .event(info) = laid.block.source else { return nil }
        return names[info.calendarID]
    }

    var body: some View {
        let halves = CalendarSplitGeometry.halves(column: width, kind: kind)
        let cards = blocks.filter { !$0.isTodo }
        let colors = Self.eventColors(blocks)
        ZStack(alignment: .topLeading) {
            Color.clear
                .frame(width: width, height: grid.height)
                .contentShape(Rectangle())
                .onTapGesture(coordinateSpace: .local) { p in
                    let anchor = CGRect(x: 0, y: p.y, width: width, height: UIMetrics.calendarLine)
                    actions.slot(day, CalendarSplitClock.slotStart(y: p.y, grid: grid, day: day, calendar: calendar), anchor)
                }
            if kind == .day {
                CalendarDayLinks(blocks: cards, halves: halves, colors: colors)
                    .allowsHitTesting(false)
            }
            ForEach(cards) { laid in
                let r = CalendarSplitGeometry.rect(laid, halves: halves)
                card(laid, rect: r, colors: colors)
                    .background(ring(laid))
                    .contentShape(Rectangle())
                    .onTapGesture { actions.block(day, laid.block, r) }
                    .accessibilityIdentifier("calendar.split.block." + laid.id)
                    .offset(x: r.minX, y: r.minY)
            }
            CalendarSplitTodos(todos: blocks.filter(\.isTodo), halves: halves)
            nowLine
        }
        .frame(width: width, height: grid.height, alignment: .topLeading)
        .environment(\.calendarHiddenOpener) { laid in
            actions.hidden(day, laid.hidden, CalendarSplitGeometry.rect(laid, halves: halves))
        }
        .popover(isPresented: shows, attachmentAnchor: .rect(.rect(anchor)), arrowEdge: .trailing) {
            if let target = popover.wrappedValue {
                CalendarPopupContent(target: target, blocks: blocks) { block in
                    actions.block(day, block, target.anchor)
                } close: {
                    popover.wrappedValue = nil
                }
                .id(target.id)
            }
        }
    }

    @ViewBuilder private func card(_ laid: CalendarLaidBlock, rect: CGRect, colors: [String: Color]) -> some View {
        if kind == .day {
            CalendarDayCard(
                laid: laid, size: rect.size, calendar: calendar, categories: categories,
                calendarName: Self.calendarName(laid, names: calendarNames)
            ) { actions.block(day, laid.block, rect) }
        } else {
            CalendarWeekBlock(
                laid: laid, size: rect.size, narrow: narrow, calendar: calendar, categories: categories,
                doneColor: laid.doneDuring.flatMap { colors[$0] }
            )
        }
    }

    @ViewBuilder private func ring(_ laid: CalendarLaidBlock) -> some View {
        if laid.isRaised {
            RoundedRectangle(cornerRadius: kind == .day ? UIMetrics.calendarDayCardRadius : UIMetrics.calendarWeekBlockRadius, style: .continuous)
                .fill(Night.bg)
                .padding(-UIMetrics.calendarRaisedRing)
                .accessibilityIdentifier("calendar.block.ring")
        }
    }

    @ViewBuilder private var nowLine: some View {
        if let now, CalendarPageDay.interval(of: day, calendar: calendar).contains(now) {
            let y = CalendarNowMark.y(grid, now: now, day: day, calendar: calendar)
            CalendarNowLine()
                .frame(width: width)
                .position(x: width / 2, y: y)
                .allowsHitTesting(false)
        }
    }

    private var shows: Binding<Bool> {
        Binding(
            get: { popover.wrappedValue?.day == day },
            set: { if !$0, popover.wrappedValue?.day == day { popover.wrappedValue = nil } }
        )
    }

    private var anchor: CGRect {
        popover.wrappedValue?.anchor ?? .zero
    }
}
