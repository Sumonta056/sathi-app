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
        let b = laid.block
        let kind = kind(of: b)
        let (time, length) = when(laid.rounded, calendar: calendar)
        var canStart = false
        if case let .event(e) = b.source { canStart = CalendarEventStart.allows(e, now: now, trackerOn: trackerOn) }
        return CalendarBlockInfo(
            id: b.id, kind: kind, title: b.title, time: time, length: length,
            doneDuring: kind == .event ? rows(doneDuring(b.id, in: day), calendar: calendar) : [],
            alsoHere: rows(laid.hidden.map(\.block), calendar: calendar),
            canStart: canStart
        )
    }

    private static func when(_ r: DateInterval, calendar: Calendar) -> (String, String?) {
        if r.duration == 0 { return (Copywriter.trackerClock(r.start, calendar: calendar), nil) }
        return (Fmt.shortRange(r.start, r.end, calendar: calendar), Copywriter.calendarBlockLength(r))
    }

    private static func rows(_ blocks: [CalendarBlock], calendar: Calendar) -> [CalendarInfoRow] {
        blocks.map {
            let (time, length) = when(CalendarRounding.rounded($0.interval), calendar: calendar)
            return CalendarInfoRow(id: $0.id, title: $0.title, time: time, length: length)
        }
    }

    private static func doneDuring(_ eventID: String, in day: [CalendarLaidBlock]) -> [CalendarBlock] {
        day.flatMap { [$0] + $0.hidden }.filter { $0.doneDuring == eventID }.map(\.block)
    }

    private static func kind(of b: CalendarBlock) -> CalendarBlockKind {
        switch b.source {
        case .event: return .event
        case .todo: return .todo
        case let .activity(a, _): return a.kind == .away ? .away : .activity
        }
    }
}
