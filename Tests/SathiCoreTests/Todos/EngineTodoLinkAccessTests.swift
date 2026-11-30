import Foundation
@testable import SathiCore
import SathiTestSupport
import Testing

@MainActor
@Suite("EngineTodoLinkAccess")
struct EngineTodoLinkAccessTests {
    private let allFilesURL = "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles"

    private func ready(readable: Bool) async -> EngineHarness {
        let h = EngineHarness { $0.prefs.todos.isOn = true }
        h.todos.linkAttachmentsReadable = readable
        h.engine.todoRuntime.stale = true
        await h.engine.refreshTodosNow()
        return h
    }

    @Test func linksAreNotReadableWhenTheStoreCannotReadThem() async {
        let h = await ready(readable: false)
        #expect(!h.engine.todoLinksReadable)
    }

    @Test func linksAreReadableAfterAReadWhenTheStoreCanReadThem() async {
        let h = await ready(readable: true)
        #expect(h.engine.todoLinksReadable)
    }

    @Test func readableChangesOnlyAfterTheNextRead() async {
        let h = await ready(readable: false)
        h.todos.linkAttachmentsReadable = true
        #expect(!h.engine.todoLinksReadable)
        h.engine.todoRuntime.stale = true
        await h.engine.refreshTodosNow()
        #expect(h.engine.todoLinksReadable)
    }

    @Test func openingTodoSettingsReadsAgainWithoutAStoreChange() async {
        let h = await ready(readable: false)
        let reads = h.todos.readRequests.count
        h.todos.linkAttachmentsReadable = true
        await h.engine.recheckTodoLinksNow()
        #expect(h.todos.readRequests.count == reads + 1)
        #expect(h.engine.todoLinksReadable)
    }

    @Test func openFullDiskSettingsOpensTheFullDiskAccessPane() {
        let h = EngineHarness()
        h.engine.openFullDiskSettings()
        #expect(h.links.opened.map(\.absoluteString) == [allFilesURL])
    }

    @Test func theFullDiskPrivacyUrlIsTheAllFilesPane() {
        #expect(Engine.fullDiskPrivacyURL.absoluteString == allFilesURL)
    }

    @Test func noTodoStoreCannotReadLinks() {
        #expect(!NoTodoStore().linkAttachmentsReadable)
    }

    @Test func linkAccessTexts() {
        #expect(Copywriter.todosSettingsLinks == "Share-menu links")
        #expect(Copywriter.todosSettingsLinksShown == "Shown")
        #expect(Copywriter.todosSettingsLinksNeedAccess == "Needs Full Disk Access")
    }
}
