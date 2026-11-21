import SathiCore
import SwiftUI

struct ActivityEditWhen: View {
    @Binding var draft: ActivityEditDraft
    let accent: Color
    let calendar: Calendar

    var body: some View {
        VStack(alignment: .leading, spacing: UIMetrics.activitiesEditGap) {
            ActivityFieldLabel(text: Copywriter.calendarPopupWhen)
            HStack(spacing: UIMetrics.calendarTimeRowSpacing) {
                if let day = draft.pageDay(calendar: calendar) {
                    CalendarDateChip(day: Binding(get: { day }, set: { draft.pickPageDay($0, calendar: calendar) }), accent: Night.tracker)
                }
                TimeMenu(minutes: $draft.startMinutes, accent: Night.tracker)
                Text(verbatim: Copywriter.calendarEventTo)
                    .font(Typography.hint)
                    .foregroundStyle(Night.muted)
                TimeMenu(minutes: $draft.endMinutes, accent: Night.tracker)
                Spacer(minLength: 0)
                Text(verbatim: Copywriter.activitiesLength(draft.lengthSeconds))
                    .font(Typography.tracker(UIMetrics.activitiesGapFont, .heavy))
                    .foregroundStyle(accent)
                    .fixedSize()
                    .accessibilityIdentifier("activity.edit.length")
            }
            TrackerFlowLayout(spacing: UIMetrics.activitiesChipGap) {
                ForEach(Limits.activityEditLengthChips, id: \.self) { minutes in
                    PromptBox(
                        label: Copywriter.activitiesChipLength(minutes), on: false,
                        id: "activity.length.\(minutes)", look: .activityEdit(accent)
                    ) { draft.setLength(minutes) }
                }
                Text(verbatim: Copywriter.activitiesSetsEnd)
                    .font(Typography.tracker(UIMetrics.activitiesChipFont, .medium))
                    .foregroundStyle(Night.faint)
                    .frame(height: UIMetrics.activitiesChipHeight)
            }
        }
    }
}
