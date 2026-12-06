import SathiCore
import SwiftUI

enum CalendarPopoverKind {
    case event(CalendarEventForm, CalendarBlockInfo?)
    case activity(ActivityID, DayKey)
    case hidden([CalendarLaidBlock])
}

struct CalendarPopoverTarget: Identifiable {
    let id = UUID()
    let day: DayKey
    let anchor: CGRect
    let kind: CalendarPopoverKind

    var y: CGFloat { anchor.minY }

    var form: CalendarEventForm? {
        if case let .event(form, _) = kind { return form }
        return nil
    }
}

struct CalendarPageFocus {
    var popover: CalendarPopoverTarget?
}

struct CalendarGridActions {
    var slot: (DayKey, Date, CGRect) -> Void = { _, _, _ in }
    var block: (DayKey, CalendarBlock, CGRect) -> Void = { _, _, _ in }
    var hidden: (DayKey, [CalendarLaidBlock], CGRect) -> Void = { _, _, _ in }
    var failed: (String) -> Void = { _ in }
}
