import SathiCore
import SwiftUI

struct TodoRowNote: View {
    let todo: Todo
    var preview: TodoPreview?
    @EnvironmentObject var e: Engine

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
            if let link = p.link, let label = p.linkLabel { chip(link, label) }
        }
    }

    static func hasContent(_ p: TodoPreview) -> Bool { p.note != nil || p.link != nil }

    private func chip(_ link: URL, _ label: String) -> some View {
        Button { e.openTodoLink(link) } label: {
            HStack(spacing: UIMetrics.todoLinkSpacing) {
                Image(systemName: "link").font(.system(size: UIMetrics.todoLinkIcon, weight: .semibold))
                Text(verbatim: label).lineLimit(1).truncationMode(.middle)
            }
            .font(Typography.tracker(UIMetrics.todoLinkFont, .semibold))
            .foregroundStyle(Night.todoLink)
            .padding(UIMetrics.todoLinkPadding)
            .background(RoundedRectangle(cornerRadius: UIMetrics.todoLinkRadius, style: .continuous).fill(Night.todoLinkFill))
            .overlay(RoundedRectangle(cornerRadius: UIMetrics.todoLinkRadius, style: .continuous).strokeBorder(
                Night.border,
                lineWidth: UIMetrics.todoBorder
            ))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(link.absoluteString)
        .accessibilityLabel(Text(verbatim: Copywriter.todoOpenLink(host: label)))
        .accessibilityIdentifier("todos.row.link.\(todo.id)")
    }
}
