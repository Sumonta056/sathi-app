import SwiftUI

struct TodoPopupScroll: ViewModifier {
    let maxHeight: CGFloat
    @State private var height: CGFloat = 0

    func body(content: Content) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            content.background(GeometryReader { geo in
                Color.clear.preference(key: TodoPopupHeightKey.self, value: geo.size.height)
            })
        }
        .frame(height: Self.height(measured: height, max: maxHeight))
        .onPreferenceChange(TodoPopupHeightKey.self) { height = $0 }
    }

    static func height(measured: CGFloat, max: CGFloat) -> CGFloat? {
        if measured > 0 { return min(measured, max) }
        return max.isFinite ? max : nil
    }
}

private struct TodoPopupHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}
