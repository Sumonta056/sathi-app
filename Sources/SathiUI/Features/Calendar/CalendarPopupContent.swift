import SathiCore
import SwiftUI

struct CalendarPopupContent: View {
    let target: CalendarPopoverTarget
    let blocks: [CalendarLaidBlock]
    let open: (CalendarBlock) -> Void
    let close: () -> Void
    @EnvironmentObject var e: Engine

    var body: some View {
        switch target.kind {
        case let .event(form, info):
            CalendarEventPopover(form: form, info: info ?? Self.info(form, blocks: blocks, engine: e), onClose: close)
        case let .activity(id, day):
            CalendarActivityPopover(id: id, day: day, onClose: close)
        case let .hidden(list):
            CalendarHiddenList(blocks: list) { open($0.block) }
        }
    }

    static func info(_ form: CalendarEventForm, blocks: [CalendarLaidBlock], engine: Engine) -> CalendarBlockInfo? {
        guard let id = form.eventID else { return nil }
        let laid = blocks.flatMap { [$0] + $0.hidden }.first {
            if case let .event(info) = $0.block.source { return info.id == id }
            return false
        }
        return laid.map { engine.calendarBlockInfo($0, among: blocks) }
    }
}
