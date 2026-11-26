import Foundation

extension Engine {
    package func todoTags(_ id: String) -> [String] { data.prefs.todos.tags[id] ?? [] }

    @discardableResult
    package func addTodo(_ f: TodoEditForm) async -> TodoWriteResult {
        let result = await addTodo(f.draft(calendar: calendar))
        if case let .done(id) = result { setTodoTags(id, f.tags, colors: f.newTagColors) }
        return result
    }

    package var allTodoTags: [String] { TodoTags.all(in: data.prefs.todos.tags) }

    package func todoTagColor(_ name: String) -> String {
        TodoTags.color(of: name, in: data.prefs.todos.tagColors)
    }

    package func setTodoTags(_ id: String, _ tags: [String], colors: [String: String] = [:]) {
        var prefs = data.prefs.todos
        let clean = TodoTags.cleaned(tags)
        prefs.tags[id] = clean.isEmpty ? nil : clean
        for tag in clean {
            let key = TodoTags.key(tag)
            guard prefs.tagColors[key] == nil, let hex = colors[key] ?? colors[tag], TodoTags.isPalette(hex) else { continue }
            prefs.tagColors[key] = hex
        }
        prefs.tagColors = Self.usedColors(prefs)
        guard prefs != data.prefs.todos else { return }
        data.prefs.todos = prefs
    }

    package func setTodoTagColor(_ name: String, _ hex: String) {
        let key = TodoTags.key(name)
        let known = allTodoTags.contains { TodoTags.key($0) == key }
        guard TodoTags.isPalette(hex), known, data.prefs.todos.tagColors[key] != hex else { return }
        data.prefs.todos.tagColors[key] = hex
    }

    func moveTodoTags(from old: String, to id: String, _ f: TodoEditForm) {
        if old != id { data.prefs.todos.tags[old] = nil }
        setTodoTags(id, f.tags, colors: f.newTagColors)
    }

    static func onlyTagsChanged(_ t: Todo, _ f: TodoEditForm, calendar: Calendar) -> Bool {
        let start = TodoEditForm(todo: t, calendar: calendar, tags: f.tags)
        return !f.isChanged(from: start, calendar: calendar)
    }

    func removeTodoTags(_ id: String) {
        guard data.prefs.todos.tags[id] != nil else { return }
        setTodoTags(id, [])
    }

    private static func usedColors(_ prefs: TodoPrefs) -> [String: String] {
        let used = Set(prefs.tags.values.flatMap { $0.map(TodoTags.key) })
        return prefs.tagColors.filter { used.contains($0.key) }
    }
}
