import Foundation
import SathiCore
import SathiTestSupport
import Testing

@Suite("TodoPopupForm")
struct TodoPopupFormTests {
    private static let z = FixedZone.berlin
    private var z: FixedZone { Self.z }
    private var cal: Calendar { z.calendar }
    private var today: Date { z.date(2026, 3, 4, 10) }

    enum Change: String, CaseIterable, Sendable {
        case title, whitespaceTitle, notes, list, dateAdded, timeSet

        func apply(_ f: inout TodoEditForm, _ z: FixedZone) {
            switch self {
            case .title: f.title = "Milk"
            case .whitespaceTitle: f.title = " "
            case .notes: f.notes = "2 litres"
            case .list: f.listID = "work"
            case .dateAdded:
                f.hasDate = true
                f.date = z.date(2026, 3, 6)
            case .timeSet:
                f.hasDate = true
                f.minutes = 9 * 60
            }
        }
    }

    @Test func aCreateFormStartsEmptyInTheGivenList() {
        let form = TodoEditForm(listID: "work", due: nil, today: today, calendar: cal)
        #expect(form.title == "")
        #expect(form.notes == "")
        #expect(form.listID == "work")
        #expect(!form.hasDate)
        #expect(form.minutes == nil)
        #expect(cal.startOfDay(for: form.date) == z.date(2026, 3, 4))
    }

    @Test func aCreateFormWithADateOnlyDueHasADateButNoTime() {
        let due = TodoDue(date: z.date(2026, 3, 4), hasTime: false)
        let form = TodoEditForm(listID: "inbox", due: due, today: today, calendar: cal)
        #expect(form.hasDate)
        #expect(form.minutes == nil)
        #expect(cal.startOfDay(for: form.date) == z.date(2026, 3, 4))
    }

    @Test func aCreateFormWithATimedDueHasDateAndMinutes() {
        let due = TodoDue(date: z.date(2026, 3, 7, 15, 30), hasTime: true)
        let form = TodoEditForm(listID: "inbox", due: due, today: today, calendar: cal)
        #expect(form.hasDate)
        #expect(form.minutes == 15 * 60 + 30)
        #expect(cal.startOfDay(for: form.date) == z.date(2026, 3, 7))
    }

    @Test(arguments: [
        nil,
        TodoDue(date: FixedZone.berlin.date(2026, 3, 4), hasTime: false),
        TodoDue(date: FixedZone.berlin.date(2026, 3, 7, 15, 30), hasTime: true)
    ])
    func theDraftKeepsTheStartDue(_ due: TodoDue?) {
        var form = TodoEditForm(listID: "work", due: due, today: today, calendar: cal)
        form.title = "Call"
        form.notes = "about rent"
        #expect(form.draft(calendar: cal) == TodoDraft(listID: "work", title: "Call", notes: "about rent", due: due))
    }

    @Test func theDraftBuildsTheDueFromTheEditedFields() {
        var form = TodoEditForm(listID: "inbox", due: nil, today: today, calendar: cal)
        form.title = "Call"
        form.hasDate = true
        form.date = z.date(2026, 3, 6, 3)
        form.minutes = 9 * 60 + 5
        let due = TodoDue(date: z.date(2026, 3, 6, 9, 5), hasTime: true)
        #expect(form.draft(calendar: cal) == TodoDraft(listID: "inbox", title: "Call", notes: "", due: due))
    }

    @Test func anUntouchedCreateFormIsNotChanged() {
        let start = TodoEditForm(listID: "inbox", due: nil, today: today, calendar: cal)
        #expect(!start.isChanged(from: start, calendar: cal))
        var typed = start
        typed.title = "Milk"
        #expect(typed.isChanged(from: start, calendar: cal))
    }

    @Test func anUntouchedEditFormIsNotChanged() {
        let due = TodoDue(date: z.date(2026, 3, 5, 14, 30), hasTime: true)
        let start = TodoEditForm(todo: makeTodo("a", "Call", due: due), calendar: cal)
        #expect(!start.isChanged(from: start, calendar: cal))
        var moved = start
        moved.listID = "work"
        #expect(moved.isChanged(from: start, calendar: cal))
    }

    @Test(arguments: Change.allCases)
    func eachFieldChangeCounts(_ change: Change) {
        let start = TodoEditForm(listID: "inbox", due: nil, today: today, calendar: cal)
        var form = start
        change.apply(&form, z)
        #expect(form.isChanged(from: start, calendar: cal))
    }

    @Test func aDateAddedThenRemovedIsNotChanged() {
        let start = TodoEditForm(listID: "inbox", due: nil, today: today, calendar: cal)
        var form = start
        form.hasDate = true
        form.date = z.date(2026, 3, 9)
        form.minutes = 8 * 60
        #expect(form.isChanged(from: start, calendar: cal))
        form.hasDate = false
        #expect(!form.isChanged(from: start, calendar: cal))
    }

    @Test func minutesWithoutADateAreNotAChange() {
        let start = TodoEditForm(listID: "inbox", due: nil, today: today, calendar: cal)
        var form = start
        form.minutes = 10 * 60
        #expect(!form.isChanged(from: start, calendar: cal))
        form.hasDate = true
        #expect(form.isChanged(from: start, calendar: cal))
    }

    @Test func clearingTheTimeOfATimedDueIsAChange() {
        let due = TodoDue(date: z.date(2026, 3, 5, 14, 30), hasTime: true)
        let start = TodoEditForm(todo: makeTodo("a", "Call", due: due), calendar: cal)
        var form = start
        form.minutes = nil
        #expect(form.isChanged(from: start, calendar: cal))
    }

    @Test func aPopupKnowsItsTodo() {
        #expect(TodoPopup.edit(id: "a", fromCalendar: true).todoID == "a")
        #expect(TodoPopup.edit(id: "b", fromCalendar: false).todoID == "b")
        #expect(TodoPopup.create(listID: "inbox", due: nil).todoID == nil)
    }
}
