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
    var dayShift = 0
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
        let moved = day.map { $0.start(in: calendar) }.flatMap { $0 == dayStart ? nil : $0 }
        let base = moved ?? dayStart
        let days = calendar.dateComponents([.day], from: dayStart, to: base).day ?? 0
        let start = startMinutes == originalStartMinutes
            ? Self.shift(originalStart, days: days, calendar: calendar) : Self.date(startMinutes, dayStart: base, calendar: calendar)
        var end = endMinutes == originalEndMinutes
            ? Self.shift(originalEnd, days: days, calendar: calendar) : Self.date(endMinutes, dayStart: base, calendar: calendar)
        let dayEnd = Self.date(Limits.minutesPerDay, dayStart: base, calendar: calendar)
        if endMinutes != originalEndMinutes || moved != nil, endMinutes == 0, end <= start { end = dayEnd }
        if let pickedLength, endMinutes == Self.endMinutes(startMinutes, length: pickedLength) {
            end = min(start.addingTimeInterval(TimeInterval(pickedLength) * Timing.minute), dayEnd)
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

    static func shift(_ date: Date, days: Int, calendar: Calendar) -> Date {
        days == 0 ? date : calendar.date(byAdding: .day, value: days, to: date) ?? date
    }

    func pageDay(calendar: Calendar) -> DayKey? {
        day.map { Self.add(-dayShift, to: $0, calendar: calendar) }
    }

    mutating func pickPageDay(_ key: DayKey, calendar: Calendar) {
        day = Self.add(dayShift, to: key, calendar: calendar)
    }

    private static func add(_ days: Int, to key: DayKey, calendar: Calendar) -> DayKey {
        DayKey(shift(key.start(in: calendar), days: days, calendar: calendar), calendar: calendar)
    }

    static func date(_ minutes: Int, dayStart: Date, calendar: Calendar) -> Date {
        if minutes >= Limits.minutesPerDay { return calendar.date(byAdding: .day, value: 1, to: dayStart) ?? dayStart }
        return calendar.date(
            bySettingHour: minutes / Limits.minutesPerHour, minute: minutes % Limits.minutesPerHour, second: 0, of: dayStart
        ) ?? dayStart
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
