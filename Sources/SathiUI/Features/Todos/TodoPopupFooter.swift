import SathiCore
import SwiftUI

struct TodoPopupFooter: View {
    enum Kind: Equatable {
        case create
        case edit(fromCalendar: Bool)
        case confirming(String)
        case readOnly(fromCalendar: Bool)
    }

    struct Actions {
        let close: () -> Void
        let save: () -> Void
        let askDelete: () -> Void
        let keep: () -> Void
        let delete: () -> Void
        let done: () -> Void
        let reminders: () -> Void
    }

    let kind: Kind
    let canSave: Bool
    var busy = false
    let actions: Actions

    var body: some View {
        VStack(alignment: .leading, spacing: UIMetrics.todoPopupSpacing) {
            if kind == .edit(fromCalendar: true) { calendarRow(done: true) }
            if kind == .readOnly(fromCalendar: true) { calendarRow(done: false) }
            HStack(spacing: UIMetrics.todoChipSpacing) { row }
        }
    }

    @ViewBuilder private var row: some View {
        switch kind {
        case .create:
            Text(verbatim: Copywriter.todoPopupHint)
                .font(Typography.hint)
                .foregroundStyle(Night.faint)
                .accessibilityIdentifier("todos.popup.hint")
            Spacer(minLength: 0)
            cancel
            primary(Copywriter.todoAdd, "todos.popup.add")
        case .edit:
            ghost(Copywriter.todoDelete, "todos.popup.delete", Night.tracker, actions.askDelete)
            Spacer(minLength: 0)
            cancel
            primary(Copywriter.todoSave, "todos.popup.save")
        case let .confirming(title):
            Text(verbatim: Copywriter.todoDeleteConfirm(title))
                .font(Typography.hint)
                .foregroundStyle(Night.text)
                .lineLimit(1)
            Spacer(minLength: 0)
            ghost(Copywriter.todoKeep, "todos.popup.keep", Night.muted, actions.keep).disabled(busy)
            ghost(Copywriter.todoDelete, "todos.popup.confirmDelete", Night.tracker, actions.delete).disabled(busy)
        case .readOnly:
            Spacer(minLength: 0)
            ghost(Copywriter.todoClose, "todos.popup.close", Night.muted, actions.close)
        }
    }

    private var cancel: some View {
        ghost(Copywriter.todoCancel, "todos.popup.cancel", Night.muted, actions.close).disabled(busy)
    }

    private func calendarRow(done: Bool) -> some View {
        HStack(spacing: UIMetrics.todoChipSpacing) {
            if done {
                Button(action: actions.done) {
                    Label(Copywriter.calendarTodoMarkDone, systemImage: "checkmark.circle")
                        .accessibilityIdentifier("todos.popup.done")
                }
                .buttonStyle(GhostButton(accent: Night.chipText))
                .disabled(busy)
            }
            Button(action: actions.reminders) {
                Label(Copywriter.calendarPopupOpenInReminders, systemImage: "arrow.up.right.square")
                    .accessibilityIdentifier("todos.popup.reminders")
            }
            .buttonStyle(GhostButton(accent: Night.chipText))
        }
    }

    private func ghost(_ title: String, _ id: String, _ accent: Color, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(verbatim: title).accessibilityIdentifier(id)
        }
        .buttonStyle(GhostButton(accent: accent))
    }

    private func primary(_ title: String, _ id: String) -> some View {
        Button(action: actions.save) {
            Text(verbatim: title).accessibilityIdentifier(id)
        }
        .buttonStyle(TodoAddButtonStyle())
        .disabled(!canSave)
    }
}
