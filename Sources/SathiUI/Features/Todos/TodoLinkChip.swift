import SathiCore
import SwiftUI

struct TodoLinkChip: View {
    let url: URL
    let label: String
    let id: String
    @EnvironmentObject var e: Engine

    var body: some View {
        Button { e.openTodoLink(url) } label: {
            HStack(spacing: UIMetrics.todoLinkSpacing) {
                Image(systemName: "link").font(.system(size: UIMetrics.todoLinkIcon, weight: .semibold))
                Text(verbatim: label).lineLimit(1).truncationMode(.middle)
            }
            .font(Typography.tracker(UIMetrics.todoLinkFont, .semibold))
            .foregroundStyle(Night.todoLink)
            .padding(UIMetrics.todoLinkPadding)
            .background(shape.fill(Night.todoLinkFill))
            .overlay(shape.strokeBorder(Night.border, lineWidth: UIMetrics.todoBorder))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(url.absoluteString)
        .accessibilityLabel(Text(verbatim: Copywriter.todoOpenLink(host: label)))
        .accessibilityIdentifier(id)
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: UIMetrics.todoLinkRadius, style: .continuous)
    }
}
