import SathiCore
import SwiftUI

struct TodoPopupDue: View {
    @Binding var hasDate: Bool
    @Binding var date: Date
    @Binding var minutes: Int?

    var body: some View {
        HStack(spacing: UIMetrics.todoChipSpacing) {
            TodoDueDateChip(date: pickedDate, emptyLabel: hasDate ? nil : Copywriter.todoNoDate)
            if hasDate {
                if minutes != nil {
                    TimeMenu(minutes: time, accent: Night.todo, active: true)
                    chip(Copywriter.todoNoTimeChoice, "todos.popup.noTime") { minutes = nil }
                } else {
                    chip(Copywriter.todoAddTimeChip, "todos.popup.addTime") { minutes = Limits.todoDefaultDueMinutes }
                }
                Button(action: removeDate) {
                    Image(systemName: "xmark")
                        .font(Typography.chip)
                        .foregroundStyle(Night.muted)
                        .padding(UIMetrics.timeButtonPadding)
                        .contentShape(Rectangle())
                        .accessibilityIdentifier("todos.popup.removeDate")
                }
                .buttonStyle(.plain)
                .help(Copywriter.todoRemoveDate)
                .accessibilityLabel(Copywriter.todoRemoveDate)
            }
        }
    }

    private var pickedDate: Binding<Date> {
        Binding(get: { date }, set: { picked in
            date = picked
            hasDate = true
        })
    }

    private var time: Binding<Int> {
        Binding(get: { minutes ?? Limits.todoDefaultDueMinutes }, set: { minutes = $0 })
    }

    private func removeDate() {
        hasDate = false
        minutes = nil
    }

    private func chip(_ title: String, _ id: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(verbatim: title).accessibilityIdentifier(id)
        }
        .buttonStyle(GhostButton(accent: Night.chipText))
    }
}
