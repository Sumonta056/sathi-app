import Foundation

package enum TodoPopup: Hashable, Sendable {
    case create(listID: String, due: TodoDue?)
    case edit(id: String, fromCalendar: Bool)

    package var todoID: String? {
        guard case let .edit(id, _) = self else { return nil }
        return id
    }
}
