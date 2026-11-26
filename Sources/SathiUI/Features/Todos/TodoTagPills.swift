import SathiCore
import SwiftUI

struct TodoTagPills: View {
    let todoID: String
    let tags: [String]
    let max: Int
    var wraps = false
    @EnvironmentObject var e: Engine

    var body: some View {
        let split = TodoTags.split(tags, max: max)
        let layout = wraps ? AnyLayout(FlowLayout(spacing: UIMetrics.todoTagGap)) : AnyLayout(HStackLayout(spacing: UIMetrics.todoTagGap))
        layout {
            ForEach(split.shown, id: \.self) { pill($0) }
            if split.more > 0 {
                Text(verbatim: Copywriter.todoTagMore(split.more))
                    .font(Typography.tracker(UIMetrics.todoTagFont, .bold))
                    .foregroundStyle(Night.muted)
                    .accessibilityIdentifier("todos.row.tags.more.\(todoID)")
            }
        }
    }

    private func pill(_ name: String) -> some View {
        let color = Night.todoList(e.todoTagColor(name))
        return HStack(spacing: UIMetrics.todoTagDotSpacing) {
            Circle().fill(color).frame(width: UIMetrics.todoTagDot, height: UIMetrics.todoTagDot)
            Text(verbatim: name)
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: UIMetrics.todoTagTextMax, alignment: .leading)
        }
        .font(Typography.tracker(UIMetrics.todoTagFont, .bold))
        .foregroundStyle(Night.text)
        .padding(UIMetrics.todoTagPadding)
        .background(Capsule().fill(color.opacity(UIMetrics.todoTagTintOpacity)))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("todos.row.tag.\(todoID).\(name)")
    }
}
