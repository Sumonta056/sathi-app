import Foundation
@testable import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite("Calendar Also here list and date chip")
struct CalendarHiddenListTests {
    private let review = DayFix.event("Review", DayFix.at(10, 10), DayFix.at(10, 40))
    private let notes = DayFix.activity("Notes", DayFix.at(10, 12), DayFix.at(10, 30))

    private func button(_ sut: InspectableView<some BaseViewType>, id: String) throws -> InspectableView<ViewType.Button> {
        try sut.find(ViewType.Button.self, where: { (try? $0.accessibilityIdentifier()) == id })
    }

    @Test func theListShowsItsTitleAndOneRowPerBlock() throws {
        let h = EngineHarness(at: day(2026, 3, 4, 12))
        let sut = try hosted(CalendarHiddenList(blocks: [review, notes], pick: { _ in }), h).inspect()
        #expect(throws: Never.self) { try sut.find(text: "Also here") }
        for laid in [review, notes] {
            let row = try button(sut, id: "calendar.hidden.row." + laid.id)
            #expect(throws: Never.self) { try row.find(text: laid.block.title) }
        }
    }

    @Test func aRowTapPicksThatBlock() throws {
        let h = EngineHarness(at: day(2026, 3, 4, 12))
        var picked: [String] = []
        let sut = try hosted(CalendarHiddenList(blocks: [review, notes]) { picked.append($0.id) }, h).inspect()
        try button(sut, id: "calendar.hidden.row." + notes.id).tap()
        #expect(picked == [notes.id])
    }

    @Test func thePlusBadgeIsAButtonThatOpensTheList() throws {
        var top = DayFix.event("Scrum", DayFix.at(10, 0), DayFix.at(11, 0))
        top.hidden = [review]
        var opened = 0
        let sut = try CalendarBlockBadges(laid: top) { opened += 1 }.inspect()
        let badge = try button(sut, id: "calendar.block.hidden." + top.id)
        #expect(throws: Never.self) { try badge.find(text: "+1") }
        try badge.tap()
        #expect(opened == 1)
    }

    @Test func noHiddenItemsMeansNoBadgeButton() throws {
        let top = DayFix.event("Scrum", DayFix.at(10, 0), DayFix.at(11, 0))
        let sut = try CalendarBlockBadges(laid: top) {}.inspect()
        #expect((try? button(sut, id: "calendar.block.hidden." + top.id)) == nil)
    }

    @Test func theDateChipIsAButtonWithTheDate() throws {
        let h = EngineHarness(at: day(2026, 3, 4, 12))
        let key = DayKey(day(2026, 3, 4, 12), calendar: h.engine.calendar)
        let sut = try hosted(CalendarDateChip(day: .constant(key), accent: Night.tracker), h).inspect()
        let chip = try button(sut, id: "calendar.date.chip")
        #expect(throws: Never.self) { try chip.find(text: Copywriter.calendarEventDate(key, calendar: h.engine.calendar)) }
        #expect(throws: Never.self) { try chip.find(text: "Wed 4 Mar") }
    }
}
