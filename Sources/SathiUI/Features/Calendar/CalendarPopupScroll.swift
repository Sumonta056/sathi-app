import AppKit
import SwiftUI

struct CalendarPopupScroll: ViewModifier {
    @State private var height: CGFloat = 0

    func body(content: Content) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            content.background(GeometryReader { geo in
                Color.clear.preference(key: CalendarPopupHeightKey.self, value: geo.size.height)
            })
        }
        .frame(height: height > 0 ? min(height, Self.maxHeight) : nil)
        .onPreferenceChange(CalendarPopupHeightKey.self) { height = $0 }
    }

    static var maxHeight: CGFloat {
        (NSScreen.main?.visibleFrame.height ?? UIMetrics.mainWindowSize.height) * UIMetrics.calendarPopupMaxScreenShare
    }
}

private struct CalendarPopupHeightKey: PreferenceKey {
    static let defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}
