import Foundation
@testable import SathiCore
import SathiTestSupport
import Testing

@Suite("Calendar block popup info")
struct CalendarBlockInfoTests {
    private let berlin = FixedZone.berlin.calendar
    private let pageDate = 18

    static func laid(_ b: CalendarBlock) -> CalendarLaidBlock {
        var half = CalendarHalf.plan
        if case .activity = b.source { half = .actual }
        return CalendarLaidBlock(block: b, span: b.interval, half: half, rounded: CalendarRounding.rounded(b.interval))
    }

    private func info(_ b: CalendarBlock, now: Int? = nil, trackerOn: Bool = true) -> CalendarBlockInfo {
        CalendarBlockInfo.make(Self.laid(b), among: [], now: now.map(Lay.at), trackerOn: trackerOn, calendar: berlin)
    }

    private func info(_ laid: CalendarLaidBlock, among: [CalendarLaidBlock] = []) -> CalendarBlockInfo {
        CalendarBlockInfo.make(laid, among: among, now: nil, trackerOn: false, calendar: Split.calendar)
    }

    private var todo: CalendarBlock {
        CalendarBlock(
            id: "t-t1", title: "Buy milk", interval: DateInterval(start: Lay.at(30), end: Lay.at(30)),
            style: .todo(colorHex: 0), source: .todo("t1"), isAllDay: false, activityIDs: []
        )
    }

    private var away: CalendarBlock {
        let a = Activity(kind: .away, text: "", start: Lay.at(0), end: Lay.at(60), awayPlace: .lunch)
        return CalendarBlock(
            id: "w", title: a.awayText, interval: a.interval, style: .away,
            source: .activity(a, running: false), isAllDay: false, activityIDs: [a.id]
        )
    }

    @Test func eachBlockGetsItsKindIdAndTitle() {
        let e = info(Lay.event("e1", 0, 90))
        #expect(e.kind == .event)
        #expect(e.id == "e1")
        #expect(e.title == "e1")
        #expect(info(Lay.activity("Spec", 0, 45)).kind == .activity)
        #expect(info(todo).kind == .todo)
        #expect(info(away).kind == .away)
    }

    @Test func lengthUsesTheShortForm() {
        #expect(info(Lay.event("e1", 0, 90)).length == "1h 30m")
    }

    @Test func aTodoShowsOnlyItsDueClock() {
        let i = info(todo)
        #expect(i.title == "Buy milk")
        #expect(i.time == Copywriter.trackerClock(Lay.at(30), calendar: berlin))
        #expect(i.length == nil)
    }

    @Test func timeAndLengthAreRoundedOnce() throws {
        let b = Split.activity("Review", "14:35:54", "15:01:32", on: pageDate)
        let laid = try #require(Split.laid(Split.layout([b], days: [Split.key(pageDate)]), "Review", on: Split.key(pageDate)))
        let i = info(laid)
        #expect(i.time == "2:36 – 3:02 PM")
        #expect(i.length == "26m")
    }

    @Test(arguments: [0, -5, 30])
    func startShowsFromFiveMinutesBeforeTheStart(_ now: Int) {
        #expect(info(Lay.event("e", 0, 60), now: now).canStart)
    }

    @Test(arguments: [-6, 60])
    func startIsHiddenSixMinutesBeforeOrAtTheEnd(_ now: Int) {
        #expect(!info(Lay.event("e", 0, 60), now: now).canStart)
    }

    @Test func startNeedsTheTrackerOn() {
        #expect(!info(Lay.event("e", 0, 60), now: 0, trackerOn: false).canStart)
    }

    @Test func startNeedsAClock() {
        #expect(!info(Lay.event("e", 0, 60), now: nil).canStart)
    }

    @Test func onlyAnEventCanStart() {
        #expect(!info(Lay.activity("Spec", 0, 45), now: 10).canStart)
        #expect(!info(todo, now: 30).canStart)
        #expect(!info(away, now: 10).canStart)
    }

    @Test func anEventListsItsDoneDuringActivitiesWithTimeAndLength() throws {
        let key = Split.key(pageDate)
        let scrum = Split.event("Morning Scrum", "10:30", "11:00", on: pageDate)
        let notes = Split.activity("Scrum notes", "10:31:20", "10:58:40", on: pageDate)
        let other = Split.activity("Code review", "12:00", "12:30", on: pageDate)
        let grid = Split.layout([scrum, notes, other], days: [key])
        let day = try #require(grid.days[key])
        let event = try #require(Split.laid(grid, "Morning Scrum", on: key))
        #expect(info(event, among: day).doneDuring == [
            CalendarInfoRow(id: "Scrum notes", title: "Scrum notes", time: "10:31 – 10:59 AM", length: "28m")
        ])
    }

    @Test func aHiddenDoneDuringActivityIsListedToo() {
        let event = Self.laid(Split.event("Brief", "10:00", "11:00", on: pageDate))
        var holder = Self.laid(Split.activity("Mail", "10:00", "10:30", on: pageDate))
        var hidden = Self.laid(Split.activity("Notes", "10:05", "10:50", on: pageDate))
        hidden.doneDuring = "Brief"
        holder.hidden = [hidden]
        #expect(info(event, among: [event, holder]).doneDuring.map(\.title) == ["Notes"])
    }

    @Test func anActivityListsNoDoneDuringRows() throws {
        let key = Split.key(pageDate)
        let grid = Split.layout(
            [Split.event("Morning Scrum", "10:30", "11:00", on: pageDate), Split.activity("Notes", "10:31", "10:58", on: pageDate)],
            days: [key]
        )
        let activity = try #require(Split.laid(grid, "Notes", on: key))
        #expect(info(activity, among: grid.days[key] ?? []).doneDuring.isEmpty)
    }

    @Test func alsoHereListsTheHiddenItemsWithRoundedTimesAndLengths() {
        var top = Self.laid(Split.event("Brief", "10:00", "11:00", on: pageDate))
        top.hidden = [
            Self.laid(Split.event("Review", "10:10:40", "10:40", on: pageDate)),
            Self.laid(Split.event("Sync", "10:12", "10:30", on: pageDate))
        ]
        #expect(info(top).alsoHere == [
            CalendarInfoRow(id: "Review", title: "Review", time: "10:11 – 10:40 AM", length: "29m"),
            CalendarInfoRow(id: "Sync", title: "Sync", time: "10:12 – 10:30 AM", length: "18m")
        ])
    }

    @Test func aBlockWithNothingLinkedHasEmptyLists() {
        let i = info(Lay.event("e1", 0, 60))
        #expect(i.doneDuring.isEmpty)
        #expect(i.alsoHere.isEmpty)
    }
}
