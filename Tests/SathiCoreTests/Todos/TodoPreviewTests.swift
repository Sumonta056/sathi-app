import Foundation
import SathiCore
import SathiTestSupport
import Testing

private func url(_ s: String) -> URL { URL(string: s)! }

private func todo(_ title: String = "Task", notes: String = "", link: URL? = nil, done: Bool = false) -> Todo {
    var t = makeTodo("a", title, done: done)
    t.notes = notes
    t.url = link
    return t
}

@Suite("TodoPreview")
struct TodoPreviewTests {
    @Test func theReelNoteShowsTheTextAndTheInstagramChip() {
        let notes = "227K likes, 21K comments: \"If I were 18 again...\"\n\nhttps://www.instagram.com/reel/DgPn8ONTeVT/?fqnt=abc"
        let p = TodoPreview.of(todo(notes: notes))
        #expect(p.note == "227K likes, 21K comments: \"If I were 18 again...\"")
        #expect(p.link == url("https://www.instagram.com/reel/DgPn8ONTeVT/?fqnt=abc"))
        #expect(p.linkLabel == "instagram.com")
    }

    @Test func theUrlFieldWinsOverALinkInTheNotes() {
        let p = TodoPreview.of(todo(notes: "Also https://b.com/2", link: url("https://a.com/1")))
        #expect(p.link == url("https://a.com/1"))
        #expect(p.linkLabel == "a.com")
        #expect(p.note == "Also")
    }

    @Test func aNonWebUrlFieldFallsBackToTheNotesLink() {
        let p = TodoPreview.of(todo(notes: "Docs www.example.com/y", link: url("mailto:a@b.com")))
        #expect(p.link == url("https://www.example.com/y"))
        #expect(p.linkLabel == "example.com")
        #expect(p.note == "Docs")
    }

    @Test func aNonWebUrlFieldWithoutANotesLinkGivesNoChip() {
        let p = TodoPreview.of(todo(notes: "Call Sam", link: url("file:///tmp/x")))
        #expect(p.link == nil)
        #expect(p.linkLabel == nil)
        #expect(p.note == "Call Sam")
    }

    @Test(arguments: [
        ("https://www.instagram.com/reel/abc/?x=1", "instagram.com"),
        ("http://blog.example.org/p", "blog.example.org"),
        ("https://wwwx.com/a", "wwwx.com")
    ])
    func theLabelIsTheHostWithoutWww(_ link: String, _ expected: String) {
        #expect(TodoPreview.of(todo(link: url(link))).linkLabel == expected)
    }

    @Test(arguments: ["", "   ", "\n\n\t "])
    func emptyNotesGiveNeitherNoteNorChip(_ notes: String) {
        let p = TodoPreview.of(todo(notes: notes))
        #expect(p.note == nil)
        #expect(p.link == nil)
        #expect(p.linkLabel == nil)
    }

    @Test func notesThatAreOnlyALinkGiveNoNoteButAChip() {
        let p = TodoPreview.of(todo(notes: "  https://example.com/watch?v=1 \n"))
        #expect(p.note == nil)
        #expect(p.link == url("https://example.com/watch?v=1"))
        #expect(p.linkLabel == "example.com")
    }

    @Test(arguments: [
        ("  Buy\n\n milk\t now  ", "Buy milk now"),
        ("One\r\nTwo", "One Two"),
        ("Plain note", "Plain note")
    ])
    func whitespaceRunsCollapseToOneSpace(_ notes: String, _ expected: String) {
        #expect(TodoPreview.of(todo(notes: notes)).note == expected)
    }

    @Test func everyWebLinkIsRemovedAndTheFirstIsTheChip() {
        let p = TodoPreview.of(todo(notes: "See https://a.com/1 and www.b.com/2 ok"))
        #expect(p.note == "See and ok")
        #expect(p.link == url("https://a.com/1"))
        #expect(p.linkLabel == "a.com")
    }

    @Test(arguments: ["Write to mailto:a@b.com today", "Open file:///tmp/x now", "see example.com/x"])
    func linksThatAreNotWebStayInTheNoteAndGiveNoChip(_ notes: String) {
        let p = TodoPreview.of(todo(notes: notes))
        #expect(p.note == notes)
        #expect(p.link == nil)
        #expect(p.linkLabel == nil)
    }

    @Test func theScanLimitIs500() {
        #expect(Limits.todoNoteScanMax == 500)
    }

    @Test func aLinkAfterTheScanLimitIsNotFound() {
        let head = String(repeating: "a", count: Limits.todoNoteScanMax)
        let p = TodoPreview.of(todo(notes: head + " https://late.com/x"))
        #expect(p.link == nil)
        #expect(p.linkLabel == nil)
        #expect(p.note == head)
    }

    @Test func aLinkInsideTheScanLimitIsFound() {
        let head = String(repeating: "a", count: 400)
        let p = TodoPreview.of(todo(notes: head + " https://early.com/x"))
        #expect(p.link == url("https://early.com/x"))
        #expect(p.note == head)
    }

    @Test func theNoteUsesOnlyTheFirst500Characters() {
        let notes = String(repeating: "x", count: 700)
        #expect(TodoPreview.of(todo(notes: notes)).note == String(repeating: "x", count: Limits.todoNoteScanMax))
    }

    @Test func aNotesLinkAlreadyInTheTitleGivesNoChip() {
        let link = "https://www.instagram.com/reel/abc/"
        let p = TodoPreview.of(todo("Watch \(link)", notes: "Saved \(link)"))
        #expect(p.link == nil)
        #expect(p.linkLabel == nil)
        #expect(p.note == "Saved")
    }

    @Test func aUrlFieldAlreadyInTheTitleGivesNoChip() {
        let p = TodoPreview.of(todo("Read https://a.com/1", notes: "Before lunch", link: url("https://a.com/1")))
        #expect(p.note == "Before lunch")
        #expect(p.link == nil)
        #expect(p.linkLabel == nil)
    }

    @Test func aDifferentLinkInTheTitleKeepsTheChip() {
        let p = TodoPreview.of(todo("Read https://a.com/1", notes: "https://b.com/2"))
        #expect(p.link == url("https://b.com/2"))
        #expect(p.linkLabel == "b.com")
    }

    @Test func aDoneTodoKeepsTheNoteButHasNoChip() {
        let p = TodoPreview.of(todo(notes: "Read this https://a.com/x", link: url("https://c.com"), done: true))
        #expect(p.note == "Read this")
        #expect(p.link == nil)
        #expect(p.linkLabel == nil)
    }

    @Test func aLinkCutByTheScanLimitIsDropped() {
        let head = String(repeating: "a", count: 489)
        let p = TodoPreview.of(todo(notes: head + " https://www.video.example.com/watch?v=abc"))
        #expect(p.link == nil)
        #expect(p.linkLabel == nil)
        #expect(p.note == head)
    }

    @Test func aLinkThatEndsAtTheScanLimitIsKept() {
        let link = "https://a.com/x"
        let head = String(repeating: "a", count: 500 - link.count - 1)
        let p = TodoPreview.of(todo(notes: head + " " + link))
        #expect(p.link == url(link))
        #expect(p.note == head)
    }

    @Test func aWebUrlWithNoHostGivesNoChip() {
        let p = TodoPreview.of(todo(notes: "Plain", link: url("https:///path")))
        #expect(p.link == nil)
        #expect(p.linkLabel == nil)
        #expect(p.note == "Plain")
    }

    @Test func theOpenLinkTextNamesTheHost() {
        #expect(Copywriter.todoOpenLink(host: "instagram.com") == "Open link instagram.com")
    }
}
