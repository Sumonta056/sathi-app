import SathiCore
import SwiftUI

extension TodoPopupCard {
    var start: TodoEditForm {
        if e.todoPopup == popup, let held = e.todoPopupStart { return held }
        if let todo { return TodoEditForm(todo: todo, calendar: e.calendar) }
        guard case let .create(listID, due) = popup else {
            return TodoEditForm(listID: "", due: nil, today: e.now, calendar: e.calendar)
        }
        return TodoEditForm(listID: listID, due: due, today: e.now, calendar: e.calendar)
    }

    var form: TodoEditForm { edited ?? start }

    var canEdit: Bool {
        let listID = todo?.listID ?? start.listID
        return e.todoSnapshot.lists.first { $0.id == listID }?.canEdit ?? false
    }

    var footerKind: TodoPopupFooter.Kind {
        if !canEdit { return .readOnly(fromCalendar: fromCalendar) }
        if confirmingDelete, let todo { return .confirming(todo.title) }
        if todo == nil { return .create }
        return .edit(fromCalendar: fromCalendar)
    }

    private var fromCalendar: Bool {
        if case let .edit(_, fromCalendar) = popup { return fromCalendar }
        return false
    }

    var footerActions: TodoPopupFooter.Actions {
        TodoPopupFooter.Actions(
            close: cancel,
            save: save,
            askDelete: { confirmingDelete = true },
            keep: { confirmingDelete = false },
            delete: delete,
            done: markDone,
            reminders: openReminders
        )
    }

    func field<V>(_ path: WritableKeyPath<TodoEditForm, V>) -> Binding<V> {
        Binding(get: { form[keyPath: path] }, set: { v in
            var f = form
            f[keyPath: path] = v
            edited = f
            e.setTodoPopupChanged(f.isChanged(from: start, calendar: e.calendar))
        })
    }

    func save() {
        guard canEdit, form.isValid, !confirmingDelete, !e.todoPopupSaving else { return }
        if todo != nil, !form.isChanged(from: start, calendar: e.calendar) { return e.closeTodoPopup() }
        guard let session = e.beginTodoPopupWrite() else { return }
        let engine = e
        let f = form
        let t = todo
        Task {
            if let t {
                await finish(session, engine.saveTodo(t, f))
            } else {
                await finish(session, engine.addTodo(f.draft(calendar: engine.calendar)))
            }
        }
    }

    private func cancel() {
        guard !e.todoPopupSaving else { return }
        e.closeTodoPopup()
    }

    private func finish(_ session: Int, _ result: TodoSaveResult) {
        switch result {
        case .saved: done(session, failure: nil)
        case .partlySaved: done(session, failure: Copywriter.todoMoveFailed)
        case .failed: done(session, failure: Copywriter.todoSaveFailed)
        }
    }

    private func finish(_ session: Int, _ result: TodoWriteResult) {
        if case .done = result { done(session, failure: nil) } else { done(session, failure: Copywriter.todoAddFailed) }
    }

    private func done(_ session: Int, failure line: String?) {
        if line != nil, e.isTodoPopupSession(session) { failure = line }
        e.finishTodoPopupWrite(session, close: line == nil)
    }

    private func delete() {
        guard let id = todo?.id, let session = e.beginTodoPopupWrite() else { return }
        let engine = e
        Task {
            let result = await engine.deleteTodo(id)
            if case .done = result { done(session, failure: nil) } else { done(session, failure: Copywriter.todoDeleteFailed) }
        }
    }

    private func markDone() {
        guard let id = todo?.id, canEdit, !e.todoPopupSaving else { return }
        e.completeCalendarTodo(id)
        e.closeTodoPopup()
    }

    private func openReminders() {
        e.openReminders()
        e.closeTodoPopup()
    }
}
