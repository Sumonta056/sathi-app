import SwiftUI

enum TodoPopupField: Hashable {
    case title
    case notes
}

struct TodoPopupFieldBox: ViewModifier {
    let focused: Bool

    func body(content: Content) -> some View {
        content
            .textFieldStyle(.plain)
            .padding(UIMetrics.todoPopupFieldPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(shape.fill(Night.todoField))
            .overlay(shape.strokeBorder(focused ? Night.todo : Night.fieldBorder, lineWidth: UIMetrics.todoBorder))
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: UIMetrics.todoPopupFieldRadius, style: .continuous)
    }
}
