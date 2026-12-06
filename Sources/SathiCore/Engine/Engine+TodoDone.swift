import Foundation

extension Engine {
    @discardableResult
    package func startTodo(_ id: String, draft: ActivityDraft, switchAt: Date? = nil) -> Bool {
        guard startActivity(draft, switchAt: switchAt) else { return false }
        data.live.tracker.running?.todoID = id
        return true
    }

    @discardableResult
    package func doneTodo(_ id: String) -> Bool {
        guard data.prefs.todos.isOn else { return false }
        let ok = writeTodoDone(id)
        refreshTodos()
        return ok
    }

    package func doneTodoNow(_ id: String) async -> Bool {
        guard data.prefs.todos.isOn else { return false }
        let ok = writeTodoDone(id)
        await refreshTodosAfterWrite()
        return ok
    }

    package func markTodoDone(_ yes: Bool) {
        guard let p = data.live.tracker.prompt, p.kind != .todoDue, let id = p.todoIDs.first else { return }
        if yes, data.prefs.todos.isOn {
            storeTodoDone(id, true)
            todoRuntime.stale = true
            refreshTodos()
        }
        data.live.tracker.prompt?.todoIDs = []
        reshowTrackerPrompt()
    }

    @discardableResult
    func storeTodoDone(_ id: String, _ done: Bool) -> TodoWriteResult {
        let before = todoSnapshot.todos.first { $0.id == id }
        let result = todos.setDone(id, done)
        guard done else {
            todoRuntime.doneMemory.forget(id)
            return result
        }
        if case .done = result, let before, !before.isDone { todoRuntime.doneMemory.remember(before, at: clock.now) }
        return result
    }

    func expireTodoDoneMemory() {
        guard todoRuntime.doneMemory.prune(now: clock.now), data.prefs.todos.isOn else { return }
        todoRuntime.stale = true
        refreshTodos()
    }

    private func writeTodoDone(_ id: String) -> Bool {
        let ok = storeTodoDone(id, true) != .failed
        todoRuntime.stale = true
        guard var p = data.live.tracker.prompt, p.kind == .todoDue, p.todoIDs.contains(id) else { return ok }
        p.todoIDs.removeAll { $0 == id }
        guard !p.todoIDs.isEmpty else {
            closeTrackerPrompt()
            return ok
        }
        data.live.tracker.prompt = p
        reshowTrackerPrompt()
        return ok
    }
}
