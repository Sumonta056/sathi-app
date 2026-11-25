import SathiCore
import SwiftUI

struct TodoItemsColumn: View {
    let selection: TodoSelection
    @State private var showCompleted: Bool
    @State private var reorder = TodoReorder()
    @State private var frames = TodoRowFrames()
    @Environment(\.mainLayout) private var layout
    @EnvironmentObject var e: Engine

    init(selection: TodoSelection, showCompleted: Bool = false) {
        self.selection = selection
        _showCompleted = State(initialValue: showCompleted)
    }

    var body: some View {
        let page = e.todoPage(selection)
        let rows = showCompleted ? page.open + page.completed : page.open
        VStack(alignment: .leading, spacing: UIMetrics.todoItemsSpacing) {
            TodoItemsHeader(page: page, accent: accent, showCompleted: $showCompleted)
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    if rows.isEmpty {
                        Text(verbatim: Copywriter.todoEmptyList)
                            .font(Typography.hint)
                            .foregroundStyle(Night.faint)
                            .padding(UIMetrics.todoRowPadding)
                    }
                    if page.sections.isEmpty {
                        ForEach(rows, id: \.id) { item($0, peers: page.open) }
                    } else if isBoard {
                        TodoBoard(sections: page.sections, reorder: $reorder) { id in
                            if let popup = e.newTodoPopup(selection, chosen: id) { e.openTodoPopup(popup) }
                        }
                    } else {
                        ForEach(page.sections, id: \.list.id) { section in
                            TodoSectionHeader(list: section.list, count: section.todos.count)
                            ForEach(section.todos, id: \.id) { item($0, peers: section.todos) }
                        }
                    }
                }
                .coordinateSpace(name: TodoReorderRow.space)
                .onPreferenceChange(TodoRowFramesKey.self) { frames.all = $0 }
            }
        }
        .padding(Self.padding(layout))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    @ViewBuilder private func item(_ todo: Todo, peers: [Todo]) -> some View {
        if Self.canDrag(selection), !todo.isDone {
            TodoRow(todo: todo, canEdit: canEdit(todo)) { open(todo) }
                .todoReorder(todo.id, peers: peers.map(\.id), frames: frames, state: $reorder) { e.moveTodo($0, before: $1) }
        } else {
            TodoRow(todo: todo, canEdit: canEdit(todo)) { open(todo) }
        }
    }

    private func open(_ todo: Todo) {
        e.openTodoPopup(.edit(id: todo.id, fromCalendar: false))
    }

    static func canDrag(_ selection: TodoSelection) -> Bool {
        switch selection {
        case .list, .smart(.all): true
        case .smart: false
        }
    }

    private var isBoard: Bool {
        selection == .smart(.all) && e.data.prefs.todos.allView == .board
    }

    private var accent: Color {
        switch selection {
        case .smart(.all): Night.text
        case let .smart(list): Night.todoTile(list).dot
        case .list: Night.text
        }
    }

    static func padding(_ layout: MainLayout) -> EdgeInsets {
        layout.isNarrow ? UIMetrics.todoItemsPaddingNarrow : UIMetrics.todoItemsPadding
    }

    private func canEdit(_ todo: Todo) -> Bool {
        e.todoSnapshot.lists.first { $0.id == todo.listID }?.canEdit ?? false
    }
}
