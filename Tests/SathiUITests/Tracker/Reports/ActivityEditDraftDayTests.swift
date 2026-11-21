import Foundation
import SathiCore
import SathiTestSupport
@testable import SathiUI
import Testing

@Suite("Activity edit draft moves to another day")
struct ActivityEditDraftDayTests {
    private let zone = FixedZone.berlin
    private var cal: Calendar { zone.calendar }

    private func draft(_ start: Date, _ end: Date) -> ActivityEditDraft {
        ActivityEditDraft(Activity(text: "Spec", category: "Coding", start: start, end: end), calendar: cal)
    }

    private func key(_ m: Int, _ d: Int) -> DayKey {
        DayKey(zone.date(2026, m, d, 12), calendar: cal)
    }

    private var march4: Date { zone.date(2026, 3, 4) }

    @Test func aPickedDayKeepsTheClockTimes() {
        var d = draft(zone.date(2026, 3, 4, 10), zone.date(2026, 3, 4, 11))
        d.day = key(3, 6)
        let e = d.edit(dayStart: march4, calendar: cal)
        #expect(e.start == zone.date(2026, 3, 6, 10))
        #expect(e.end == zone.date(2026, 3, 6, 11))
    }

    @Test func aPickedDayInAnotherMonthKeepsTheClockTimes() {
        var d = draft(zone.date(2026, 3, 4, 10), zone.date(2026, 3, 4, 11))
        d.day = key(4, 2)
        let e = d.edit(dayStart: march4, calendar: cal)
        #expect(e.start == zone.date(2026, 4, 2, 10))
        #expect(e.end == zone.date(2026, 4, 2, 11))
    }

    @Test func anEarlierDayMovesBack() {
        var d = draft(zone.date(2026, 3, 4, 14, 20), zone.date(2026, 3, 4, 15, 5))
        d.day = key(2, 27)
        let e = d.edit(dayStart: march4, calendar: cal)
        #expect(e.start == zone.date(2026, 2, 27, 14, 20))
        #expect(e.end == zone.date(2026, 2, 27, 15, 5))
    }

    @Test func newTimesAndANewDayBothApply() {
        var d = draft(zone.date(2026, 3, 4, 10), zone.date(2026, 3, 4, 11))
        d.day = key(3, 6)
        d.startMinutes = 13 * 60
        d.endMinutes = 13 * 60 + 30
        let e = d.edit(dayStart: march4, calendar: cal)
        #expect(e.start == zone.date(2026, 3, 6, 13))
        #expect(e.end == zone.date(2026, 3, 6, 13, 30))
    }

    @Test func aDaylightDayKeepsTheWallClockTimes() {
        var d = draft(zone.date(2026, 3, 27, 10), zone.date(2026, 3, 27, 11))
        d.day = key(3, 29)
        let e = d.edit(dayStart: zone.date(2026, 3, 27), calendar: cal)
        #expect(zone.wallClock(e.start) == [2026, 3, 29, 10, 0])
        #expect(zone.wallClock(e.end) == [2026, 3, 29, 11, 0])
    }

    @Test func aRowThatEndsAtTheDayEndStillEndsAtTheNewDayEnd() {
        var d = draft(zone.date(2026, 3, 4, 23), zone.date(2026, 3, 5))
        d.day = key(3, 6)
        let e = d.edit(dayStart: march4, calendar: cal)
        #expect(e.start == zone.date(2026, 3, 6, 23))
        #expect(e.end == zone.date(2026, 3, 7))
    }

    @Test func noDayLeavesTheEditAsToday() {
        let d = draft(zone.date(2026, 3, 4, 10), zone.date(2026, 3, 4, 11))
        #expect(d.day == nil)
        let e = d.edit(dayStart: march4, calendar: cal)
        #expect(e.start == zone.date(2026, 3, 4, 10))
        #expect(e.end == zone.date(2026, 3, 4, 11))
    }

    @Test func theSameDayLeavesTheEditAsToday() {
        let plain = draft(zone.date(2026, 3, 4, 10, 0), zone.date(2026, 3, 4, 11))
        var same = plain
        same.day = key(3, 4)
        #expect(same.edit(dayStart: march4, calendar: cal) == plain.edit(dayStart: march4, calendar: cal))
    }

    @Test func aMovedRowKeepsItsSeconds() {
        let start = zone.date(2026, 3, 4, 10).addingTimeInterval(40)
        let end = zone.date(2026, 3, 4, 10, 20).addingTimeInterval(10)
        var d = draft(start, end)
        d.day = key(3, 6)
        let e = d.edit(dayStart: march4, calendar: cal)
        #expect(e.start == zone.date(2026, 3, 6, 10).addingTimeInterval(40))
        #expect(e.end == zone.date(2026, 3, 6, 10, 20).addingTimeInterval(10))
    }

    @Test func anEarlyRowShowsAndPicksThePageDay() {
        var d = draft(zone.date(2026, 3, 5, 1), zone.date(2026, 3, 5, 2))
        d.day = key(3, 5)
        d.dayShift = 1
        #expect(d.pageDay(calendar: cal) == key(3, 4))
        d.pickPageDay(key(3, 9), calendar: cal)
        #expect(d.day == key(3, 10))
        let e = d.edit(dayStart: zone.date(2026, 3, 5), calendar: cal)
        #expect(e.start == zone.date(2026, 3, 10, 1))
    }
}
