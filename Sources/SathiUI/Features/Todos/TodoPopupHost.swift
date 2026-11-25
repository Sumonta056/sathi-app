import SathiCore
import SwiftUI

struct TodoPopupHost: View {
    @EnvironmentObject var e: Engine

    var body: some View {
        if let popup = e.todoPopup, popup.todoID == nil || todo(for: popup) != nil {
            GeometryReader { proxy in
                ZStack {
                    MainDim(tapCloses: !e.todoPopupChanged && !e.todoPopupSaving, close: escape)
                        .accessibilityIdentifier("todos.popup.scrim")
                    TodoPopupCard(
                        popup: popup,
                        todo: todo(for: popup),
                        maxHeight: proxy.size.height * UIMetrics.todoPopupMaxHeightShare
                    )
                    .frame(width: min(UIMetrics.todoPopupWidth, proxy.size.width - 2 * UIMetrics.todoPopupMargin))
                    .id(popup)
                }
                .frame(width: proxy.size.width, height: proxy.size.height)
            }
            .transition(.opacity)
        }
    }

    private func escape() {
        guard !e.todoPopupSaving else { return }
        e.closeTodoPopup()
    }

    private func todo(for popup: TodoPopup) -> Todo? {
        popup.todoID.flatMap { id in e.todoSnapshot.todos.first { $0.id == id } }
    }
}
