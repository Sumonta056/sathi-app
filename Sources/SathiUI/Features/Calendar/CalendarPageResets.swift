import SathiCore
import SwiftUI

struct CalendarRangeReset: ViewModifier {
    let range: CalendarPageRange
    let rowMinutes: Int
    @Binding var focus: CalendarPageFocus
    @Binding var failure: String?

    func body(content: Content) -> some View {
        content.onChange(of: range) { _ in
            focus = CalendarPageFocus()
            failure = nil
        }
        .onChange(of: rowMinutes) { _ in focus = CalendarPageFocus() }
    }
}
