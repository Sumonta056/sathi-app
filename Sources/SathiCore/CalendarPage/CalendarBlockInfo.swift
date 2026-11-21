import Foundation

package enum CalendarBlockKind: Equatable, Sendable {
    case event
    case activity
    case todo
    case away
}

package struct CalendarInfoRow: Equatable, Identifiable, Sendable {
    package var id: String
    package var title: String
    package var time: String
    package var length: String?

    package init(id: String, title: String, time: String, length: String?) {
        self.id = id
        self.title = title
        self.time = time
        self.length = length
    }
}

package struct CalendarBlockInfo: Equatable, Sendable {
    package var id: String
    package var kind: CalendarBlockKind
    package var title: String
    package var time: String
    package var length: String?
    package var doneDuring: [CalendarInfoRow]
    package var alsoHere: [CalendarInfoRow]
    package var canStart: Bool

    package init(
        id: String, kind: CalendarBlockKind, title: String, time: String, length: String?,
        doneDuring: [CalendarInfoRow] = [], alsoHere: [CalendarInfoRow] = [], canStart: Bool = false
    ) {
        self.id = id
        self.kind = kind
        self.title = title
        self.time = time
        self.length = length
        self.doneDuring = doneDuring
        self.alsoHere = alsoHere
        self.canStart = canStart
    }

    package static func make(
        _ laid: CalendarLaidBlock, among day: [CalendarLaidBlock], now: Date?, trackerOn: Bool, calendar: Calendar
    ) -> CalendarBlockInfo {
        CalendarBlockInfo(id: laid.id, kind: .event, title: "", time: "", length: nil)
    }
}
