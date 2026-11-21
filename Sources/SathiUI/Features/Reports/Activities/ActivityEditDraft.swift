import Foundation
import SathiCore

struct ActivityEditDraft: Equatable {
    var text: String
    var category: String?
    var startMinutes: Int
    var endMinutes: Int
    var awayPlace: AwayPlace?
    var awayPlaceName: String?
    var calendarID: String?
    var keepsCalendar = false
    var day: DayKey?
    private(set) var unlistedCalendarID: String?
    private(set) var isAway: Bool
    private let calendarAllowed: Bool
    private var originalKind: ActivityKind?
    private var pickedLength: Int?
    private let originalStart: Date
    private let originalEnd: Date
    private let originalStartMinutes: Int
    private let originalEndMinutes: Int

    init(
        text: String = "", category: String? = nil, start: Date, end: Date, calendar: Calendar,
        isAway: Bool = false, awayPlace: AwayPlace? = nil, showsCalendar: Bool? = nil, calendarID: String? = nil
    ) {
        self.text = text
        self.category = category
        self.isAway = isAway
        calendarAllowed = showsCalendar ?? !isAway
        self.calendarID = calendarID
        self.awayPlace = awayPlace
        originalStart = start
        originalEnd = end
        originalStartMinutes = Self.minutes(start, calendar: calendar)
        originalEndMinutes = Self.minutes(end, calendar: calendar)
        startMinutes = originalStartMinutes
        endMinutes = originalEndMinutes
    }

    init(_ activity: Activity, calendar: Calendar, writable: [String]? = nil) {
        self.init(
            text: activity.text, category: activity.category, start: activity.start, end: activity.end, calendar: calendar,
            isAway: activity.kind == .away, awayPlace: activity.awayPlace,
            showsCalendar: [.work, .away].contains(activity.kind) && activity.sourceEventID == nil, calendarID: activity.calendarID
        )
        originalKind = activity.kind
        if activity.kind == .work, activity.sourceEventID != nil { originalKind = nil }
        awayPlaceName = activity.awayPlaceName
        if showsCalendar, let id = activity.calendarID, let writable, !writable.contains(id) {
            unlistedCalendarID = id
            keepsCalendar = true
        }
    }

    static func adding(start: Date, end: Date, calendar: Calendar) -> ActivityEditDraft {
        var draft = ActivityEditDraft(start: start, end: end, calendar: calendar)
        draft.originalKind = .work
        return draft
    }

    var showsCalendar: Bool { calendarAllowed && !isAway }

    var canSwitchKind: Bool { originalKind == .work || originalKind == .away }

    var kindChange: ActivityKind? {
        guard canSwitchKind, isAway != (originalKind == .away) else { return nil }
        return isAway ? .away : .work
    }

    mutating func setAway(_ on: Bool) {
        guard canSwitchKind, on != isAway else { return }
        isAway = on
        if !on, originalKind == .away { text = "" }
    }

    mutating func pickPlace(_ place: AwayPlace) {
        awayPlace = place
        awayPlaceName = nil
    }

    mutating func pickPlace(named name: String) {
        awayPlace = .other
        awayPlaceName = name
    }

    mutating func pickCalendar(_ id: String?) {
        calendarID = id
        keepsCalendar = id != nil && id == unlistedCalendarID
    }

    func edit(dayStart: Date, calendar: Calendar) -> ActivityEdit {
        let start = startMinutes == originalStartMinutes
            ? originalStart : Self.date(startMinutes, dayStart: dayStart, calendar: calendar)
        var end = endMinutes == originalEndMinutes
            ? originalEnd : Self.date(endMinutes, dayStart: dayStart, calendar: calendar)
        let midnight = Self.date(Limits.minutesPerDay, dayStart: dayStart, calendar: calendar)
        if endMinutes != originalEndMinutes, endMinutes == 0, end <= start { end = midnight }
        if let pickedLength, endMinutes == Self.endMinutes(startMinutes, length: pickedLength) {
            end = min(start.addingTimeInterval(TimeInterval(pickedLength) * Timing.minute), midnight)
        }
        return ActivityEdit(
            text: text, category: category, start: start, end: end,
            awayPlace: awayPlace, awayPlaceName: awayPlaceName, calendar: calendarChoice, kind: kindChange
        )
    }

    var calendarChoice: ActivityCalendarChoice {
        guard showsCalendar, !keepsCalendar else { return .keep }
        return calendarID.map(ActivityCalendarChoice.calendar) ?? .none
    }

    var lengthSeconds: TimeInterval {
        let end = endMinutes == 0 && startMinutes > 0 ? Limits.minutesPerDay : endMinutes
        return TimeInterval(max(0, end - startMinutes)) * Timing.minute
    }

    mutating func setLength(_ minutes: Int) {
        pickedLength = minutes
        endMinutes = Self.endMinutes(startMinutes, length: minutes)
    }

    private static func endMinutes(_ start: Int, length: Int) -> Int {
        min(start + length, Limits.minutesPerDay) % Limits.minutesPerDay
    }

    static func minutes(_ date: Date, calendar: Calendar) -> Int {
        let c = calendar.dateComponents([.hour, .minute], from: date)
        return (c.hour ?? 0) * Limits.minutesPerHour + (c.minute ?? 0)
    }

    static func date(_ minutes: Int, dayStart: Date, calendar: Calendar) -> Date {
        calendar.date(byAdding: .minute, value: minutes, to: dayStart) ?? dayStart
    }

    static func message(_ result: ActivityEditResult) -> String? {
        switch result {
        case .emptyText: return Copywriter.trackerEditEmpty
        case .tooShort: return Copywriter.trackerEditTooShort
        case .overlap: return Copywriter.trackerEditOverlap
        case .crossesMidnight: return Copywriter.trackerEditCrossesMidnight
        case .awayUndo: return Copywriter.trackerEditAwayUndo
        case .inFuture: return Copywriter.trackerEditInFuture
        case .calendarFailed: return Copywriter.activitiesCalendarFailed
        case .calendarUnchanged: return Copywriter.activitiesCalendarUnchanged
        case .saved, .notFound: return nil
        }
    }
}
