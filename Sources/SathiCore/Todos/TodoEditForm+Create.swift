import Foundation

extension TodoEditForm {
    package init(listID: String, due: TodoDue?, today: Date, calendar: Calendar) {
        title = ""
        notes = ""
        self.listID = listID
        hasDate = due != nil
        date = due?.date ?? calendar.startOfDay(for: today)
        minutes = due?.minutes(calendar: calendar)
    }

    package func draft(calendar: Calendar) -> TodoDraft {
        TodoDraft(listID: listID, title: trimmedTitle, notes: notes, due: due(calendar: calendar))
    }

    package func isChanged(from start: TodoEditForm, calendar: Calendar) -> Bool {
        title != start.title || notes != start.notes || listID != start.listID
            || due(calendar: calendar) != start.due(calendar: calendar)
            || tagKeys != start.tagKeys
    }

    private var tagKeys: Set<String> { Set(tags.map(TodoTags.key)) }

    private func due(calendar: Calendar) -> TodoDue? {
        TodoDue.make(hasDate: hasDate, date: date, minutes: minutes, calendar: calendar)
    }
}
