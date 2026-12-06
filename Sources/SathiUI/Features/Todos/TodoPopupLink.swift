import SathiCore
import SwiftUI

struct TodoPopupLink: View {
    let url: URL

    var body: some View {
        HStack(spacing: UIMetrics.todoChipSpacing) {
            TodoLinkChip(url: url, label: TodoPreview.host(url), id: "todos.popup.link.open")
            Text(verbatim: Copywriter.todoLinkHint)
                .font(Typography.hint)
                .foregroundStyle(Night.muted)
                .lineLimit(1)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("todos.popup.link")
    }

    static func shows(_ url: URL?) -> URL? { TodoPreview.webLink(url) }
}
