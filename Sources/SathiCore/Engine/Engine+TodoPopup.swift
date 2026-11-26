import Foundation

extension Engine {
    package func newTodoPopup(_ s: TodoSelection, chosen: String?) -> TodoPopup? {
        guard todoPopupAllowed else { return nil }
        let page = todoPage(s)
        let board = data.prefs.todos.allView == .board
        guard let listID = page.addTarget(chosen: chosen, board: board)
            ?? todoOrderedLists.first(where: \.canEdit)?.id else { return nil }
        return .create(listID: listID, due: page.defaultDue)
    }

    package func openTodoPopup(_ popup: TodoPopup) {
        guard todoPopup == nil, todoPopupAllowed, todoPopupTargetExists(popup) else { return }
        var status = todoPopupStatus
        status.session += 1
        status.start = todoPopupStartForm(popup)
        status.changed = false
        status.saving = false
        todoPopupStatus = status
        todoPopup = popup
    }

    package func closeTodoPopup() {
        guard todoPopup != nil else { return }
        var status = todoPopupStatus
        status.start = nil
        status.changed = false
        status.saving = false
        todoPopupStatus = status
        todoPopup = nil
    }

    package var todoPopupStart: TodoEditForm? { todoPopupStatus.start }
    package var todoPopupChanged: Bool { todoPopupStatus.changed }
    package var todoPopupSaving: Bool { todoPopupStatus.saving }

    package func setTodoPopupChanged(_ changed: Bool) {
        guard todoPopup != nil, todoPopupStatus.changed != changed else { return }
        todoPopupStatus.changed = changed
    }

    package func beginTodoPopupWrite() -> Int? {
        guard todoPopup != nil, !todoPopupStatus.saving else { return nil }
        todoPopupStatus.saving = true
        return todoPopupStatus.session
    }

    package func finishTodoPopupWrite(_ session: Int, close: Bool) {
        guard isTodoPopupSession(session) else { return }
        if close { return closeTodoPopup() }
        todoPopupStatus.saving = false
    }

    package func isTodoPopupSession(_ session: Int) -> Bool {
        todoPopup != nil && session == todoPopupStatus.session
    }

    func pruneTodoPopup() {
        guard let popup = todoPopup else { return }
        if !todoPopupAllowed || !todoPopupTargetExists(popup) { closeTodoPopup() }
    }

    private var todoPopupAllowed: Bool {
        data.prefs.todos.isOn && todoAccess == .allowed
    }

    private func todoPopupStartForm(_ popup: TodoPopup) -> TodoEditForm? {
        switch popup {
        case let .create(listID, due):
            TodoEditForm(listID: listID, due: due, today: clock.now, calendar: calendar)
        case let .edit(id, _):
            todoSnapshot.todos.first { $0.id == id }.map { TodoEditForm(todo: $0, calendar: calendar, tags: todoTags($0.id)) }
        }
    }

    private func todoPopupTargetExists(_ popup: TodoPopup) -> Bool {
        switch popup {
        case let .create(listID, _): todoSnapshot.lists.contains { $0.id == listID && $0.canEdit }
        case let .edit(id, _): todoSnapshot.todos.contains { $0.id == id }
        }
    }
}
