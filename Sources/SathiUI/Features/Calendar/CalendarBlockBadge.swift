import SathiCore
import SwiftUI

struct CalendarBlockBadge: View {
    let text: String

    var body: some View {
        Text(verbatim: text)
            .font(Typography.tracker(UIMetrics.calendarCopiesFont, .bold))
            .foregroundStyle(Night.onAccent)
            .padding(UIMetrics.calendarCopiesPadding)
            .background(Capsule().fill(Night.text))
            .fixedSize()
    }
}

struct CalendarBlockBadges: View {
    let laid: CalendarLaidBlock
    var openHidden: (() -> Void)?
    @Environment(\.calendarHiddenOpener) private var opener

    var body: some View {
        if laid.block.copies > 1 { CalendarBlockBadge(text: Copywriter.calendarCopies(laid.block.copies)) }
        if !laid.hidden.isEmpty { hidden }
    }

    @ViewBuilder private var hidden: some View {
        let badge = CalendarBlockBadge(text: Copywriter.calendarHiddenCount(laid.hidden.count))
        if let open = openHidden ?? opener.map({ o in { o(laid) } }) {
            Button(action: open) { badge }
                .buttonStyle(.plain)
                .accessibilityIdentifier("calendar.block.hidden." + laid.id)
        } else {
            badge
        }
    }
}

private struct CalendarHiddenOpenerKey: EnvironmentKey {
    static let defaultValue: ((CalendarLaidBlock) -> Void)? = nil
}

extension EnvironmentValues {
    var calendarHiddenOpener: ((CalendarLaidBlock) -> Void)? {
        get { self[CalendarHiddenOpenerKey.self] }
        set { self[CalendarHiddenOpenerKey.self] = newValue }
    }
}
