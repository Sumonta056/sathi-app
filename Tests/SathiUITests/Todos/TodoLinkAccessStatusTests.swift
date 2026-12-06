import SathiCore
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite("Todo link access status")
struct TodoLinkAccessStatusTests {
    private let allFilesURL = "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles"

    private func status(readable: Bool) async -> (EngineHarness, InspectableView<ViewType.ClassifiedView>)? {
        let h = await EngineHarness.todosReady(access: .allowed)
        h.todos.linkAttachmentsReadable = readable
        await h.engine.recheckTodoLinksNow()
        guard let sut = try? hosted(TodoLinkAccessStatus(), h).inspect() else { return nil }
        return (h, sut)
    }

    private func page(_ h: EngineHarness) throws -> InspectableView<ViewType.ClassifiedView> {
        try hosted(TodosSettingsPage(), h).inspect()
    }

    @Test func readableShowsShownWithoutAButton() async throws {
        let (_, sut) = try #require(await status(readable: true))
        #expect(throws: Never.self) { try sut.find(viewWithAccessibilityIdentifier: "settings.todos.links.shown") }
        #expect(throws: Never.self) { try sut.find(text: "Shown") }
        #expect((try? sut.find(viewWithAccessibilityIdentifier: "settings.todos.links.open")) == nil)
        #expect(Find.lacks(sut, text: "Needs Full Disk Access"))
    }

    @Test func notReadableShowsNeedsFullDiskAccess() async throws {
        let (_, sut) = try #require(await status(readable: false))
        #expect(throws: Never.self) { try sut.find(text: "Needs Full Disk Access") }
        #expect(throws: Never.self) { try sut.find(text: "Open System Settings") }
        #expect((try? sut.find(viewWithAccessibilityIdentifier: "settings.todos.links.shown")) == nil)
    }

    @Test func tappingOpenOpensTheFullDiskAccessPane() async throws {
        let (h, sut) = try #require(await status(readable: false))
        try sut.find(viewWithAccessibilityIdentifier: "settings.todos.links.open").button().tap()
        #expect(h.links.opened.map(\.absoluteString) == [allFilesURL])
    }

    @Test func settingsPageWithAccessAllowedShowsTheLinksRow() async throws {
        let h = await EngineHarness.todosReady(access: .allowed)
        h.todos.linkAttachmentsReadable = true
        await h.engine.recheckTodoLinksNow()
        let sut = try page(h)
        #expect(throws: Never.self) { try sut.find(text: "Share-menu links") }
        #expect(throws: Never.self) { try sut.find(viewWithAccessibilityIdentifier: "settings.todos.links.shown") }
    }

    @Test func settingsPageWithAccessAllowedButUnreadableOffersSettings() async throws {
        let h = await EngineHarness.todosReady(access: .allowed)
        h.todos.linkAttachmentsReadable = false
        await h.engine.recheckTodoLinksNow()
        let sut = try page(h)
        #expect(throws: Never.self) { try sut.find(text: "Share-menu links") }
        #expect(throws: Never.self) { try sut.find(viewWithAccessibilityIdentifier: "settings.todos.links.open") }
    }

    @Test(arguments: [TodoAccess.denied, .notAsked])
    func settingsPageWithoutAccessHasNoLinksRow(_ access: TodoAccess) async throws {
        let h = await EngineHarness.todosReady(access: access)
        let sut = try page(h)
        #expect(Find.lacks(sut, text: "Share-menu links"))
        #expect((try? sut.find(viewWithAccessibilityIdentifier: "settings.todos.links.shown")) == nil)
        #expect((try? sut.find(viewWithAccessibilityIdentifier: "settings.todos.links.open")) == nil)
    }
}
