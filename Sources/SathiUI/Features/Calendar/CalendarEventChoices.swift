import SathiCore
import SwiftUI

struct CalendarEventChoices: View {
    let calendars: [CalendarChoice]
    @Binding var selection: String?

    var body: some View {
        VStack(alignment: .leading, spacing: UIMetrics.activitiesEditGap) {
            ActivityFieldLabel(text: Copywriter.calendarEventCalendar.uppercased())
            TrackerFlowLayout(spacing: UIMetrics.activitiesChipGap) {
                ForEach(calendars) { c in
                    PromptBox(
                        label: c.title, on: c.id == selection, id: "calendar.event.choice." + c.id,
                        dot: Color(hex: c.colorHex), look: .activityEdit(Color(hex: c.colorHex))
                    ) { selection = c.id }
                }
            }
        }
    }
}
