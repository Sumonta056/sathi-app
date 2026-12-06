import SathiCore
import SwiftUI

struct TodoNewTagPopover: View {
    let add: (String, String) -> Void
    @State private var name = ""
    @State private var hex = Limits.todoListColors.first ?? ""
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: UIMetrics.todoTagPopoverSpacing) {
            HStack(spacing: UIMetrics.todoChipSpacing) {
                Circle().fill(Night.todoList(hex)).frame(width: UIMetrics.todoChipDot, height: UIMetrics.todoChipDot)
                TextField(Copywriter.todoTagPlaceholder, text: $name)
                    .font(Typography.tracker(UIMetrics.todoFieldFont, .semibold))
                    .foregroundStyle(Night.text)
                    .focused($focused)
                    .onSubmit(submit)
                    .accessibilityIdentifier("todos.edit.tag.field")
            }
            .modifier(TodoPopupFieldBox(focused: true))
            TodoTagSwatches(selection: hex, id: "todos.edit.tag.swatch") { hex = $0 }
            Text(verbatim: Copywriter.todoTagHint)
                .font(Typography.hint)
                .foregroundStyle(Night.muted)
        }
        .padding(UIMetrics.todoTagPopoverPadding)
        .frame(width: UIMetrics.todoTagPopoverWidth, alignment: .leading)
        .onAppear { DispatchQueue.main.async { focused = true } }
    }

    private func submit() {
        guard TodoTags.clean(name) != nil else { return }
        add(name, hex)
    }
}

struct TodoTagColorPopover: View {
    let name: String
    let hex: String
    let pick: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: UIMetrics.todoTagPopoverSpacing) {
            Text(verbatim: Copywriter.todoTagColorTitle(name))
                .font(Typography.tracker(UIMetrics.todoRowMetaFont, .semibold))
                .foregroundStyle(Night.chipText)
            TodoTagSwatches(selection: hex, id: "todos.edit.tag.color", pick: pick)
        }
        .padding(UIMetrics.todoTagPopoverPadding)
        .frame(width: UIMetrics.todoTagPopoverWidth, alignment: .leading)
    }
}
