import Foundation
import SathiCore
import SathiTestSupport
import Testing

@Suite("CalendarEventForm moves to another day")
struct CalendarEventFormDayTests {
    let zone = FixedZone.berlin

    private func form(start: Date, end: Date) -> CalendarEventForm {
        CalendarEventForm(eventID: "ev1", title: "Design", start: start, end: end, calendarID: "work", readOnly: false)
    }

    private func key(_ y: Int, _ m: Int, _ d: Int) -> DayKey {
        DayKey(zone.date(y, m, d, 12), calendar: zone.calendar)
    }

    @Test func aPickedDayKeepsTheClockTimes() {
        let f = form(start: zone.date(2026, 3, 4, 10), end: zone.date(2026, 3, 4, 11)).withDay(key(2026, 3, 6), calendar: zone.calendar)
        #expect(f.start == zone.date(2026, 3, 6, 10))
        #expect(f.end == zone.date(2026, 3, 6, 11))
    }

    @Test func anEarlierDayMovesBack() {
        let f = form(start: zone.date(2026, 3, 4, 14, 15), end: zone.date(2026, 3, 4, 15)).withDay(key(2026, 3, 2), calendar: zone.calendar)
        #expect(f.start == zone.date(2026, 3, 2, 14, 15))
        #expect(f.end == zone.date(2026, 3, 2, 15))
    }

    @Test func aDayInAnotherMonthKeepsTheClockTimes() {
        let f = form(start: zone.date(2026, 3, 31, 9), end: zone.date(2026, 3, 31, 9, 45)).withDay(key(2026, 4, 2), calendar: zone.calendar)
        #expect(f.start == zone.date(2026, 4, 2, 9))
        #expect(f.end == zone.date(2026, 4, 2, 9, 45))
    }

    @Test func anEarlyEventStaysOnTheNextDateOfTheNewPageDay() {
        let f = form(start: zone.date(2026, 3, 5, 1), end: zone.date(2026, 3, 5, 2)).withDay(key(2026, 3, 9), calendar: zone.calendar)
        #expect(f.start == zone.date(2026, 3, 10, 1))
        #expect(f.end == zone.date(2026, 3, 10, 2))
    }

    @Test func anEventThatCrossesTheDateKeepsItsLength() {
        let f = form(start: zone.date(2026, 3, 4, 23), end: zone.date(2026, 3, 5, 1, 30)).withDay(key(2026, 3, 7), calendar: zone.calendar)
        #expect(f.start == zone.date(2026, 3, 7, 23))
        #expect(f.end == zone.date(2026, 3, 8, 1, 30))
    }

    @Test func aDaylightDayKeepsTheWallClockTimes() {
        let f = form(start: zone.date(2026, 3, 27, 9), end: zone.date(2026, 3, 27, 10)).withDay(key(2026, 3, 30), calendar: zone.calendar)
        #expect(zone.wallClock(f.start) == [2026, 3, 30, 9, 0])
        #expect(zone.wallClock(f.end) == [2026, 3, 30, 10, 0])
        #expect(f.end.timeIntervalSince(f.start) == Timing.hour)
    }

    @Test func theDaylightDayItselfKeepsTheWallClockTimes() {
        let f = form(start: zone.date(2026, 3, 27, 9), end: zone.date(2026, 3, 27, 10)).withDay(key(2026, 3, 29), calendar: zone.calendar)
        #expect(zone.wallClock(f.start) == [2026, 3, 29, 9, 0])
        #expect(zone.wallClock(f.end) == [2026, 3, 29, 10, 0])
    }

    @Test func theSameDayChangesNothing() {
        let f = form(start: zone.date(2026, 3, 4, 10), end: zone.date(2026, 3, 4, 11))
        #expect(f.withDay(key(2026, 3, 4), calendar: zone.calendar) == f)
    }

    @Test func onlyTheTimesChange() {
        var f = form(start: zone.date(2026, 3, 4, 10), end: zone.date(2026, 3, 4, 11))
        f.readOnly = true
        let moved = f.withDay(key(2026, 3, 6), calendar: zone.calendar)
        #expect(moved.eventID == "ev1")
        #expect(moved.title == "Design")
        #expect(moved.calendarID == "work")
        #expect(moved.readOnly)
        #expect(moved.start != f.start)
    }
}
