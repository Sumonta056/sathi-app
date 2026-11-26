import SathiCore
import SwiftUI

struct TodoRowMeta: View {
    let todo: Todo
    var below = false
    @Environment(\.mainLayout) private var layout
    @EnvironmentObject var e: Engine

    var body: some View {
        if below {
            VStack(alignment: .leading, spacing: UIMetrics.todoBoardMetaGap) {
                if todo.repeats || todo.due != nil { line }
                if !tags.isEmpty { TodoTagPills(todoID: todo.id, tags: tags, max: Limits.todoTagsShown, wraps: true) }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("todos.row.meta.below.\(todo.id)")
        } else {
            line
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("todos.row.meta.\(todo.id)")
        }
    }

    private var line: some View {
        HStack(spacing: below ? UIMetrics.todoBoardMetaSpacing : UIMetrics.todoChipSpacing) {
            if todo.repeats {
                HStack(spacing: below ? UIMetrics.todoBoardMetaIconSpacing : UIMetrics.todoMetaIconSpacing) {
                    Image(systemName: "repeat")
                    if below || Self.showsRepeatsWord(layout) { Text(verbatim: Copywriter.todoRepeats) }
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel(Text(verbatim: Copywriter.todoRepeats))
                .foregroundStyle(Night.muted)
            }
            if below && todo.repeats && todo.due != nil {
                Text(verbatim: Copywriter.todoBoardMetaSeparator)
                    .foregroundStyle(Night.muted)
                    .accessibilityIdentifier("todos.row.meta.sep.\(todo.id)")
            }
            if !below, !tags.isEmpty { TodoTagPills(todoID: todo.id, tags: tags, max: Self.tagsShown(layout)) }
            if let due = todo.due {
                Text(verbatim: Copywriter.todoDueText(due, now: e.now, calendar: e.calendar))
                    .foregroundStyle(dueColor)
                    .frame(minWidth: below ? nil : UIMetrics.todoRowDueMinWidth, alignment: below ? .leading : .trailing)
                    .accessibilityIdentifier("todos.row.due.\(todo.id)")
            }
        }
        .font(Typography.tracker(UIMetrics.todoRowMetaFont, .semibold))
        .lineLimit(1)
        .fixedSize()
    }

    static func showsRepeatsWord(_ layout: MainLayout) -> Bool { !layout.isNarrow }

    static func tagsShown(_ layout: MainLayout) -> Int {
        layout.isNarrow ? Limits.todoTagsShownNarrow : Limits.todoTagsShown
    }

    static func hasMeta(_ todo: Todo, tags: [String]) -> Bool {
        todo.repeats || todo.due != nil || !tags.isEmpty
    }

    private var tags: [String] { e.todoTags(todo.id) }

    private var dueColor: Color {
        if TodoRules.isOverdue(todo, now: e.now, calendar: e.calendar) { return Night.todoOverdue }
        if TodoRules.isDueToday(todo, now: e.now, calendar: e.calendar) { return Night.todoDueToday }
        return Night.muted
    }
}
