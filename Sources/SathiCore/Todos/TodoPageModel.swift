import Foundation

package struct TodoPageModel: Equatable {
    package var selection: TodoSelection
    package var title: String
    package var open: [Todo]
    package var completed: [Todo]
    package var canAdd: Bool
    package var targetListID: String?
    package var defaultDue: TodoDue?
    package var sections: [TodoListSection]

    package init(
        selection: TodoSelection,
        title: String,
        open: [Todo],
        completed: [Todo],
        targetListID: String?,
        defaultDue: TodoDue? = nil,
        sections: [TodoListSection] = []
    ) {
        self.selection = selection
        self.title = title
        self.open = open
        self.completed = completed
        self.targetListID = targetListID
        self.defaultDue = defaultDue
        self.sections = sections
        canAdd = targetListID != nil
    }
}

extension TodoPageModel {
    package func addTarget(chosen: String?, board: Bool) -> String? {
        guard targetListID != nil else { return nil }
        if board, let chosen, sections.contains(where: { $0.list.id == chosen && $0.list.canEdit }) { return chosen }
        return targetListID
    }
}
