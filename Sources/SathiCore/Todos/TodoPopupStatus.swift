import Foundation

package struct TodoPopupStatus: Equatable {
    package var start: TodoEditForm?
    package var changed = false
    package var saving = false
    package var session = 0

    package init() {}
}
