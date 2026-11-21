import SathiCore
import SwiftUI

struct CalendarEventDoneDuring: View {
    let rows: [CalendarInfoRow]

    var body: some View {
        VStack(alignment: .leading, spacing: UIMetrics.activitiesFieldGap) {
            ActivityFieldLabel(text: Copywriter.calendarPopupDoneDuring(rows.count))
            ForEach(rows) { row in
                HStack(spacing: UIMetrics.calendarChoiceSpacing) {
                    Text(verbatim: row.title)
                        .font(Typography.tracker(UIMetrics.activitiesChipFont, .bold))
                        .foregroundStyle(Night.text)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(verbatim: Copywriter.calendarPopupRow(row.time, row.length))
                        .font(Typography.tracker(UIMetrics.activitiesChipFont, .medium))
                        .foregroundStyle(Night.muted)
                        .fixedSize()
                }
                .padding(UIMetrics.calendarChoicePadding)
                .background(RoundedRectangle(cornerRadius: UIMetrics.buttonRadius, style: .continuous).fill(Night.bg))
            }
        }
    }
}

struct CalendarEventActions: View {
    let eventID: String?
    let canStart: Bool
    let onClose: () -> Void
    @EnvironmentObject var e: Engine

    var body: some View {
        if let eventID {
            HStack(spacing: UIMetrics.chipSpacing) {
                if canStart {
                    button(Copywriter.calendarPopupStart, icon: "play.fill", id: "calendar.event.start") {
                        e.startActivity(fromEvent: eventID)
                    }
                }
                button(Copywriter.calendarOpenInCalendar, icon: "arrow.up.right.square", id: "calendar.event.open") {
                    e.openEventInCalendar(eventID)
                }
            }
        }
    }

    private func button(_ title: String, icon: String, id: String, action: @escaping () -> Void) -> some View {
        Button {
            action()
            onClose()
        } label: {
            Label(title, systemImage: icon)
        }
        .buttonStyle(GhostButton(accent: Night.chipText, height: UIMetrics.activitiesChipHeight))
        .accessibilityIdentifier(id)
    }
}

struct CalendarCloseButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.system(size: UIMetrics.activitiesRowIcon, weight: .bold))
                .foregroundStyle(Night.chipText)
                .frame(width: UIMetrics.activitiesEditClose, height: UIMetrics.activitiesEditClose)
                .overlay(RoundedRectangle(cornerRadius: UIMetrics.promptBoxRadius, style: .continuous)
                    .strokeBorder(Night.border, lineWidth: UIMetrics.cardBorder))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: Copywriter.activitiesClose))
    }
}
