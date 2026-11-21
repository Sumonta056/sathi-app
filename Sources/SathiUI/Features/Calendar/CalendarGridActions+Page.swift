import SathiCore
import SwiftUI

@MainActor
extension CalendarGridActions {
    static func page(engine: Engine, focus: Binding<CalendarPageFocus>, failure: Binding<String?>) -> CalendarGridActions {
        var a = CalendarGridActions()
        a.slot = { day, slot, anchor in
            let form = CalendarPage.newEvent(at: slot, engine: engine)
            focus.wrappedValue = CalendarPageFocus(popover: CalendarPopoverTarget(day: day, anchor: anchor, kind: .event(form, nil)))
        }
        a.block = { day, block, anchor in CalendarPage.tap(block, day: day, anchor: anchor, engine: engine, focus: &focus.wrappedValue) }
        a.hidden = { day, blocks, anchor in
            focus.wrappedValue = CalendarPageFocus(popover: CalendarPopoverTarget(day: day, anchor: anchor, kind: .hidden(blocks)))
        }
        a.failed = { failure.wrappedValue = $0 }
        return a
    }
}
