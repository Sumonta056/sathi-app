import SathiCore
import SwiftUI

struct CalendarActivityPopover: View {
    let id: ActivityID
    let day: DayKey
    let onClose: () -> Void
    @EnvironmentObject var e: Engine

    var body: some View {
        EmptyView()
    }
}
