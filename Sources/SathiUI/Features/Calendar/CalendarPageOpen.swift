import SathiCore
import SwiftUI

struct CalendarActivityEdit: Equatable {
    let day: DayKey
    var target: ActivityEditTarget
}

enum CalendarOpen: Equatable {
    case event(CalendarEventForm)
    case activity(CalendarActivityEdit)
}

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

    init(day: DayKey, anchor: CGRect, kind: CalendarPopoverKind) {
        self.day = day
        self.anchor = anchor
        self.kind = kind
    }

    init(day: DayKey, y: CGFloat, form: CalendarEventForm) {
        self.init(day: day, anchor: CGRect(x: 0, y: y, width: 0, height: 0), kind: .event(form, nil))
    }

    var y: CGFloat { anchor.minY }

    var form: CalendarEventForm? {
        if case let .event(form, _) = kind { return form }
        return nil
    }
}

struct CalendarPageFocus {
    var popover: CalendarPopoverTarget?
    var editing: CalendarActivityEdit?
}

struct CalendarGridActions {
    var slot: (DayKey, Date, CGFloat) -> Void = { _, _, _ in }
    var block: (DayKey, CalendarBlock, CGFloat) -> Void = { _, _, _ in }
    var hidden: (DayKey, [CalendarLaidBlock], CGRect) -> Void = { _, _, _ in }
    var failed: (String) -> Void = { _ in }
}
