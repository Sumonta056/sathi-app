import SathiCore
import SwiftUI

struct CalendarHiddenList: View {
    let blocks: [CalendarLaidBlock]
    let pick: (CalendarLaidBlock) -> Void
    @EnvironmentObject var e: Engine

    var body: some View {
        VStack(alignment: .leading, spacing: UIMetrics.calendarFieldSpacing) {
            HStack(spacing: UIMetrics.calendarChoiceSpacing) {
                ActivityFieldLabel(text: Copywriter.calendarPopupAlsoHere).textCase(.uppercase)
                ActivityFieldLabel(text: span)
            }
            ForEach(blocks) { row($0) }
        }
        .padding(UIMetrics.calendarPopoverPadding)
        .frame(width: UIMetrics.calendarPopoverWidth, alignment: .leading)
        .background(Night.card)
    }

    private var span: String {
        let starts = blocks.map(\.rounded.start)
        let ends = blocks.map(\.rounded.end)
        guard let start = starts.min(), let end = ends.max() else { return "" }
        return Fmt.shortRange(start, end, calendar: e.rangeCalendar)
    }

    private func dot(_ style: CalendarBlockStyle) -> Color {
        switch style {
        case let .event(hex), let .todo(hex): Color(hex: hex)
        case let .activity(category), let .joined(category): ActivityColors.color(category, in: e.activityCategories)
        case .away: Night.chipText
        }
    }

    private func row(_ laid: CalendarLaidBlock) -> some View {
        let shape = RoundedRectangle(cornerRadius: UIMetrics.buttonRadius, style: .continuous)
        return Button { pick(laid) } label: {
            HStack(spacing: UIMetrics.calendarChoiceSpacing) {
                Circle().fill(dot(laid.block.style)).frame(width: UIMetrics.calendarChoiceDot, height: UIMetrics.calendarChoiceDot)
                Text(verbatim: laid.block.title)
                    .font(Typography.chip)
                    .foregroundStyle(Night.text)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(verbatim: Copywriter.calendarPopupRow(
                    Fmt.shortRange(laid.rounded.start, laid.rounded.end, calendar: e.rangeCalendar),
                    Copywriter.calendarBlockLength(laid.rounded)
                ))
                .font(Typography.hint)
                .foregroundStyle(Night.muted)
                .fixedSize()
            }
            .padding(UIMetrics.calendarChoicePadding)
            .background(shape.fill(Night.bg))
            .overlay(shape.strokeBorder(Night.border, lineWidth: UIMetrics.cardBorder))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("calendar.hidden.row." + laid.id)
    }
}
