import SathiCore
import SwiftUI

struct CalendarTodoPopover: View {
    let todoID: String
    let onClose: () -> Void
    @EnvironmentObject var e: Engine

    var body: some View {
        Group {
            if let todo = e.todoSnapshot.todos.first(where: { $0.id == todoID }) {
                VStack(alignment: .leading, spacing: UIMetrics.calendarPopoverSpacing) {
                    TodoEditCard(todo: todo, onClose: onClose)
                    footer
                }
            }
        }
        .padding(UIMetrics.calendarPopoverPadding)
        .frame(width: UIMetrics.calendarPopoverWidth, alignment: .leading)
        .background(Night.card)
    }

    private var footer: some View {
        HStack(spacing: UIMetrics.chipSpacing) {
            Button {
                e.completeCalendarTodo(todoID)
                onClose()
            } label: {
                Label(Copywriter.calendarTodoMarkDone, systemImage: "checkmark.circle")
            }
            .buttonStyle(GhostButton(accent: Night.text, height: UIMetrics.calendarActionHeight, border: Night.border))
            .accessibilityIdentifier("calendar.todo.popup.done")
            Button {
                e.openReminders()
                onClose()
            } label: {
                Label(Copywriter.calendarPopupOpenInReminders, systemImage: "arrow.up.right.square")
            }
            .buttonStyle(GhostButton(accent: Night.text, height: UIMetrics.calendarActionHeight, border: Night.border))
            .accessibilityIdentifier("calendar.todo.popup.reminders")
        }
    }
}
