import Foundation
import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite("Todo popup link")
struct TodoPopupLinkTests {
    private let edit = TodoPopup.edit(id: "a", fromCalendar: false)
    private let reel = URL(string: "https://www.instagram.com/reel/x")!

    private func todo(_ url: URL?) -> Todo {
        var t = makeTodo("a", "Alpha", list: "inbox")
        t.url = url
        return t
    }

    @Test func theEditPopupShowsTheLinkHostAndTheHint() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try PopupFind.card(h, edit, todo: todo(reel))
        let row = try sut.find(viewWithAccessibilityIdentifier: "todos.popup.link")
        #expect(throws: Never.self) { try row.find(text: "instagram.com") }
        #expect(throws: Never.self) { try row.find(text: "From Apple Reminders · edit it there") }
        #expect(throws: Never.self) { try sut.find(text: "Link") }
    }

    @Test func tappingTheChipOpensTheLink() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try PopupFind.card(h, edit, todo: todo(reel))
        try PopupFind.button(sut, "todos.popup.link.open").tap()
        #expect(h.links.opened == [reel])
        #expect(h.todos.calls.isEmpty)
    }

    @Test func theEditPopupWithoutAUrlShowsNoLink() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try PopupFind.card(h, edit, todo: todo(nil))
        #expect(!PopupFind.has(sut, "todos.popup.link"))
        #expect(!PopupFind.has(sut, "todos.popup.link.open"))
    }

    @Test(arguments: ["mailto:someone@example.com", "file:///tmp/x", "https:///path"])
    func aUrlThatIsNotAWebLinkWithAHostShowsNoLink(_ raw: String) async throws {
        let h = await EngineHarness.pageFixture()
        let url = try #require(URL(string: raw))
        let sut = try PopupFind.card(h, edit, todo: todo(url))
        #expect(!PopupFind.has(sut, "todos.popup.link"))
    }

    @Test func theCreatePopupNeverShowsTheLink() async throws {
        let h = await EngineHarness.pageFixture()
        let create = TodoPopup.create(listID: "inbox", due: TodoDue(date: day(2026, 3, 4), hasTime: false))
        let sut = try PopupFind.card(h, create, todo: todo(reel))
        #expect(!PopupFind.has(sut, "todos.popup.link"))
        #expect(!PopupFind.has(sut, "todos.popup.link.open"))
    }

    @Test func theLinkViewAloneShowsTheHostWithoutWww() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try hosted(TodoPopupLink(url: reel), h).inspect()
        #expect(throws: Never.self) { try sut.find(text: "instagram.com") }
        try PopupFind.button(sut, "todos.popup.link.open").tap()
        #expect(h.links.opened == [reel])
    }

    @Test func theCopyMatchesTheRequirement() {
        #expect(Copywriter.todoLinkLabel == "Link")
        #expect(Copywriter.todoLinkHint == "From Apple Reminders · edit it there")
    }
}
