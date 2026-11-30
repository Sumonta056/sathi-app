import SathiCore
import SwiftUI

struct TodoRowNote: View {
    let todo: Todo
    var preview: TodoPreview?

    var body: some View {
        let p = preview ?? TodoPreview.of(todo)
        VStack(alignment: .leading, spacing: UIMetrics.todoNoteSpacing) {
            if let note = p.note {
                Text(verbatim: note)
                    .font(Typography.tracker(UIMetrics.todoNoteFont, .medium))
                    .foregroundStyle(Night.muted)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityIdentifier("todos.row.note.\(todo.id)")
            }
            if let link = p.link, let label = p.linkLabel {
                TodoLinkChip(url: link, label: label, id: "todos.row.link.\(todo.id)")
            }
        }
    }

    static func hasContent(_ p: TodoPreview) -> Bool { p.note != nil || p.link != nil }
}
