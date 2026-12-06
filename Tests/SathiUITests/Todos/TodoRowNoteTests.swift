import Foundation
import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

private final class SelectCount {
    var taps = 0
}

@MainActor
@Suite("Todo row note")
struct TodoRowNoteTests {
    private let reel = URL(string: "https://www.instagram.com/reel/DgPn8ONTeVT/?fqnt=abc")!

    private var reelNotes: String { "227K likes, 21K comments: \"If I were 18 again...\"\n\n\(reel.absoluteString)" }

    private func todo(notes: String, done: Bool = false) -> Todo {
        var t = makeTodo("a", "Watch later", done: done)
        t.notes = notes
        return t
    }

    private func row(
        _ h: EngineHarness,
        _ todo: Todo,
        below: Bool = false,
        count: SelectCount = SelectCount()
    ) throws -> InspectableView<ViewType.ClassifiedView> {
        try hosted(TodoRow(todo: todo, canEdit: true, metaBelow: below, onSelect: { count.taps += 1 }), h).inspect()
    }

    @Test(arguments: [false, true])
    func theRowShowsTheNoteAndTheChip(_ below: Bool) async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try row(h, todo(notes: reelNotes), below: below)
        let note = try sut.find(viewWithAccessibilityIdentifier: "todos.row.note.a")
        #expect(throws: Never.self) { try note.find(text: "227K likes, 21K comments: \"If I were 18 again...\"") }
        let chip = try sut.find(viewWithAccessibilityIdentifier: "todos.row.link.a")
        #expect(throws: Never.self) { try chip.find(text: "instagram.com") }
    }

    @Test func theNoteViewAloneShowsTheNoteAndTheChip() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try hosted(TodoRowNote(todo: todo(notes: reelNotes)), h).inspect()
        #expect(throws: Never.self) { try sut.find(viewWithAccessibilityIdentifier: "todos.row.note.a") }
        let chip = try sut.find(viewWithAccessibilityIdentifier: "todos.row.link.a")
        #expect(throws: Never.self) { try chip.find(text: "instagram.com") }
    }

    @Test func theChipIsAButton() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try row(h, todo(notes: reelNotes))
        #expect(throws: Never.self) {
            try sut.find(viewWithAccessibilityIdentifier: "todos.row.link.a").find(ViewType.Button.self)
        }
    }

    @Test(arguments: [false, true])
    func aChipTapOpensTheLinkButNotThePopup(_ below: Bool) async throws {
        let h = await EngineHarness.pageFixture()
        let count = SelectCount()
        let sut = try row(h, todo(notes: reelNotes), below: below, count: count)
        try sut.find(viewWithAccessibilityIdentifier: "todos.row.link.a").find(ViewType.Button.self).tap()
        #expect(h.links.opened == [reel])
        #expect(count.taps == 0)
        #expect(h.engine.todoPopup == nil)
        #expect(h.todos.calls.isEmpty)
    }

    @Test func theUrlFieldShowsAsTheChip() async throws {
        let h = await EngineHarness.pageFixture()
        var t = todo(notes: "")
        t.url = URL(string: "https://docs.example.com/guide")
        let sut = try row(h, t)
        let chip = try sut.find(viewWithAccessibilityIdentifier: "todos.row.link.a")
        #expect(throws: Never.self) { try chip.find(text: "docs.example.com") }
        #expect((try? sut.find(viewWithAccessibilityIdentifier: "todos.row.note.a")) == nil)
    }

    @Test func aDoneTodoShowsTheNoteButNoChip() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try row(h, todo(notes: reelNotes, done: true))
        #expect(throws: Never.self) { try sut.find(viewWithAccessibilityIdentifier: "todos.row.note.a") }
        #expect((try? sut.find(viewWithAccessibilityIdentifier: "todos.row.link.a")) == nil)
    }

    @Test(arguments: [false, true])
    func emptyNotesShowNeitherNoteNorChip(_ below: Bool) async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try row(h, todo(notes: ""), below: below)
        #expect((try? sut.find(viewWithAccessibilityIdentifier: "todos.row.note.a")) == nil)
        #expect((try? sut.find(viewWithAccessibilityIdentifier: "todos.row.link.a")) == nil)
    }

    @Test func aPlainNoteShowsNoChip() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try row(h, todo(notes: "Bring the blue folder"))
        let note = try sut.find(viewWithAccessibilityIdentifier: "todos.row.note.a")
        #expect(throws: Never.self) { try note.find(text: "Bring the blue folder") }
        #expect((try? sut.find(viewWithAccessibilityIdentifier: "todos.row.link.a")) == nil)
    }

    @Test func theChipNamesTheLinkForVoiceOver() async throws {
        let h = await EngineHarness.pageFixture()
        let sut = try row(h, todo(notes: reelNotes))
        let chip = try sut.find(viewWithAccessibilityIdentifier: "todos.row.link.a")
        #expect(try chip.accessibilityLabel().string() == Copywriter.todoOpenLink(host: "instagram.com"))
    }
}
