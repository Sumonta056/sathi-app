import SathiCore
import SwiftUI

struct TodoEditTagChips: View {
    @Binding var tags: [String]
    @Binding var newColors: [String: String]
    @State private var adding = false
    @State private var coloring: String?
    @Environment(\.isEnabled) private var isEnabled
    @EnvironmentObject var e: Engine

    var body: some View {
        FlowLayout(spacing: UIMetrics.todoChipSpacing) {
            ForEach(names, id: \.self) { chip($0) }
            newChip
        }
    }

    var names: [String] {
        TodoTags.cleaned(e.allTodoTags + tags).sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }

    private func isOn(_ name: String) -> Bool { tags.contains { TodoTags.key($0) == TodoTags.key(name) } }

    private func hex(_ name: String) -> String { newColors[TodoTags.key(name)] ?? e.todoTagColor(name) }

    private func toggle(_ name: String) {
        if isOn(name) {
            tags.removeAll { TodoTags.key($0) == TodoTags.key(name) }
        } else {
            tags.append(name)
        }
    }

    private func add(_ raw: String, _ color: String) {
        adding = false
        guard let clean = TodoTags.clean(raw) else { return }
        if let known = names.first(where: { TodoTags.key($0) == TodoTags.key(clean) }) {
            if !isOn(known) { tags.append(known) }
            return
        }
        tags.append(clean)
        newColors[TodoTags.key(clean)] = color
    }

    private func recolor(_ name: String, _ color: String) {
        coloring = nil
        if e.allTodoTags.contains(where: { TodoTags.key($0) == TodoTags.key(name) }) {
            e.setTodoTagColor(name, color)
        } else {
            newColors[TodoTags.key(name)] = color
        }
    }

    private func chip(_ name: String) -> some View {
        let on = isOn(name)
        return Button { toggle(name) } label: {
            TodoTagChipLabel(text: name, dot: Night.todoList(hex(name)), on: on)
                .accessibilityIdentifier("todos.edit.tag.\(name)")
        }
        .buttonStyle(.plain)
        .overlay { if isEnabled { RightClickArea { coloring = name }.accessibilityHidden(true) } }
        .popover(isPresented: colorShown(name), arrowEdge: .bottom) {
            TodoTagColorPopover(name: name, hex: hex(name)) { recolor(name, $0) }
        }
        .accessibilityAddTraits(on ? .isSelected : [])
        .accessibilityAction(named: Text(verbatim: Copywriter.todoTagColorAction)) { if isEnabled { coloring = name } }
    }

    private var newChip: some View {
        Button { adding = true } label: {
            TodoTagChipLabel(text: Copywriter.todoNewTag, dot: nil, on: false)
                .accessibilityIdentifier("todos.edit.tag.new")
        }
        .buttonStyle(.plain)
        .popover(isPresented: $adding, arrowEdge: .bottom) {
            TodoNewTagPopover(add: add)
        }
    }

    private func colorShown(_ name: String) -> Binding<Bool> {
        Binding(get: { coloring == name }, set: { if !$0 { coloring = nil } })
    }
}

struct TodoTagChipLabel: View {
    let text: String
    let dot: Color?
    let on: Bool

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: UIMetrics.todoChipRadius, style: .continuous)
        HStack(spacing: UIMetrics.todoChipSpacing) {
            if let dot { Circle().fill(dot).frame(width: UIMetrics.todoChipDot, height: UIMetrics.todoChipDot) }
            Text(verbatim: text)
        }
        .font(Typography.tracker(UIMetrics.todoRowMetaFont, on ? .bold : .medium))
        .foregroundStyle(on ? Night.text : Night.chipText)
        .padding(UIMetrics.todoChipPadding)
        .background(shape.fill(on ? Night.todoFill : .clear))
        .overlay(shape.strokeBorder(on ? Night.todo : Night.fieldBorder, style: border))
        .contentShape(shape)
    }

    private var border: StrokeStyle {
        StrokeStyle(lineWidth: UIMetrics.todoBorder, dash: dot == nil ? [UIMetrics.todoTagDash] : [])
    }
}
