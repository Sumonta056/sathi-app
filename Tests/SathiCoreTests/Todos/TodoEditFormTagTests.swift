import Foundation
import SathiCore
import SathiTestSupport
import Testing

@Suite("TodoEditForm tags")
struct TodoEditFormTagTests {
    private let z = FixedZone.berlin
    private var cal: Calendar { z.calendar }

    @Test func anEditFormTakesTheTags() {
        let form = TodoEditForm(todo: makeTodo("a"), calendar: cal, tags: ["work", "home"])
        #expect(form.tags == ["work", "home"])
        #expect(form.newTagColors.isEmpty)
    }

    @Test func anEditFormWithoutTagsHasNone() {
        #expect(TodoEditForm(todo: makeTodo("a"), calendar: cal).tags.isEmpty)
    }

    @Test func aCreateFormHasNoTags() {
        let form = TodoEditForm(listID: "inbox", due: nil, today: z.date(2026, 3, 4, 10), calendar: cal)
        #expect(form.tags.isEmpty)
        #expect(form.newTagColors.isEmpty)
    }

    @Test func anAddedTagIsAChange() {
        let start = TodoEditForm(todo: makeTodo("a"), calendar: cal, tags: ["work"])
        var f = start
        f.tags = ["work", "home"]
        #expect(f.isChanged(from: start, calendar: cal))
    }

    @Test func aRemovedTagIsAChange() {
        let start = TodoEditForm(todo: makeTodo("a"), calendar: cal, tags: ["work", "home"])
        var f = start
        f.tags = ["home"]
        #expect(f.isChanged(from: start, calendar: cal))
    }

    @Test func theSameTagsInAnotherOrderAreNoChange() {
        let start = TodoEditForm(todo: makeTodo("a"), calendar: cal, tags: ["work", "home"])
        var f = start
        f.tags = ["home", "work"]
        #expect(!f.isChanged(from: start, calendar: cal))
    }

    @Test func addingThenRemovingATagIsNoChange() {
        let start = TodoEditForm(todo: makeTodo("a"), calendar: cal, tags: ["work"])
        var f = start
        f.tags = ["work", "home"]
        f.tags = ["work"]
        #expect(!f.isChanged(from: start, calendar: cal))
    }

    @Test func aTagOnACreateFormIsAChange() {
        let start = TodoEditForm(listID: "inbox", due: nil, today: z.date(2026, 3, 4, 10), calendar: cal)
        var f = start
        f.tags = ["work"]
        #expect(f.isChanged(from: start, calendar: cal))
    }
}
