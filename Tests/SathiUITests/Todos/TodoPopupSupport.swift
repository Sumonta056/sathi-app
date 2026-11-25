import Foundation
import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import ViewInspector

@MainActor
enum PopupFind {
    static func todo(_ h: EngineHarness, _ id: String) -> Todo {
        h.engine.todoSnapshot.todos.first { $0.id == id }!
    }

    static func card(
        _ h: EngineHarness,
        _ popup: TodoPopup,
        todo: Todo? = nil,
        form: TodoEditForm? = nil,
        confirming: Bool = false,
        failure: String? = nil
    ) throws -> InspectableView<ViewType.ClassifiedView> {
        h.engine.openTodoPopup(popup)
        let resolved = todo ?? popup.todoID.map { Self.todo(h, $0) }
        let view = TodoPopupCard(popup: popup, todo: resolved, form: form, confirmingDelete: confirming, failure: failure)
        return try hosted(view, h).inspect()
    }

    static func button(_ sut: InspectableView<some BaseViewType>, _ id: String) throws -> InspectableView<ViewType.Button> {
        let view = try sut.find(viewWithAccessibilityIdentifier: id)
        if let b = try? view.button() { return b }
        return try view.find(ViewType.Button.self, relation: .parent)
    }

    static func has(_ sut: InspectableView<some BaseViewType>, _ id: String) -> Bool {
        (try? sut.find(viewWithAccessibilityIdentifier: id)) != nil
    }

    static func settle() async {
        await waitUntil { false }
    }
}
