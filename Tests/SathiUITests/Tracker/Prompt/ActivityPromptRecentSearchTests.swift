import Foundation
import SathiCore
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite("Activity prompt recent search")
struct ActivityPromptRecentSearchTests {
    private let pool = [
        RecentActivity(text: "Task 0", category: "Coding", length: 1800),
        RecentActivity(text: "Old spec", category: "Writing", length: 2700),
        RecentActivity(text: "Mail", category: "Admin", length: 600),
        RecentActivity(text: "Spec review", category: "Coding", length: 1800),
        RecentActivity(text: "Plan week", category: "Review", length: 900)
    ]

    private func searchState(
        calls: PromptCalls = PromptCalls(),
        configure: (inout TrackerPromptState) -> Void = { _ in }
    ) -> TrackerPromptState {
        let pool = pool
        return Prompt.state(.whatNow, calls: calls) {
            $0.recents = Prompt.recents(10)
            $0.actions.recentPool = {
                calls.calls.append("pool")
                return pool
            }
            configure(&$0)
        }
    }

    private func cards(_ sut: InspectableView<some BaseViewType>) -> [String] {
        Prompt.ids(sut, prefix: "prompt.recent.")
    }

    private func names(_ sut: InspectableView<some BaseViewType>) -> [String] {
        sut.findAll(PromptRecentCard.self).compactMap { try? $0.actualView().item.text }
    }

    private func countText(_ sut: InspectableView<some BaseViewType>) throws -> String? {
        let view = try sut.find(viewWithAccessibilityIdentifier: "prompt.recentCount")
        if let text = try? view.text().string() { return text }
        return Prompt.texts(view).first
    }

    private func poolCalls(_ calls: PromptCalls) -> Int {
        calls.calls.count { $0 == "pool" }
    }

    @Test func aQueryShowsOnlyTheMatchesFromThePool() throws {
        let s = searchState()
        let model = ActivityPromptModel(s)
        model.recentQuery = "spec"
        let sut = try Prompt.view(s, model: model)
        #expect(names(sut) == ["Old spec", "Spec review"])
        #expect(cards(sut) == ["prompt.recent.0", "prompt.recent.1"])
        #expect(try countText(sut) == "2 matches · last 3 months")
        #expect(!Prompt.has(sut, "prompt.recentNoMatch"))
    }

    @Test func aQueryMatchesTheCategory() throws {
        let s = searchState()
        let model = ActivityPromptModel(s)
        model.recentQuery = "REVIEW"
        let sut = try Prompt.view(s, model: model)
        #expect(names(sut) == ["Spec review", "Plan week"])
    }

    @Test func oneMatchSaysMatch() throws {
        let s = searchState()
        let model = ActivityPromptModel(s)
        model.recentQuery = "mail"
        let sut = try Prompt.view(s, model: model)
        #expect(names(sut) == ["Mail"])
        #expect(try countText(sut) == "1 match · last 3 months")
    }

    @Test func aQueryWithNoHitShowsNoMatch() throws {
        let s = searchState()
        let model = ActivityPromptModel(s)
        model.recentQuery = "zzz"
        let sut = try Prompt.view(s, model: model)
        #expect(cards(sut).isEmpty)
        #expect(Prompt.has(sut, "prompt.recentNoMatch"))
        #expect(Prompt.hasText(sut, "No match"))
        #expect(Prompt.hasText(sut, "Nothing in the last 3 months."))
    }

    @Test func aBlankQueryShowsTheRecents() throws {
        let s = searchState()
        let model = ActivityPromptModel(s)
        model.recentQuery = "   "
        let sut = try Prompt.view(s, model: model)
        #expect(cards(sut).count == 10)
        #expect(!Prompt.has(sut, "prompt.recentNoMatch"))
    }

    @Test func thePoolIsNotReadWithoutAQuery() throws {
        let calls = PromptCalls()
        let s = searchState(calls: calls)
        let model = ActivityPromptModel(s)
        _ = try Prompt.view(s, model: model)
        _ = try Prompt.view(s, model: model)
        #expect(poolCalls(calls) == 0)
    }

    @Test func thePoolIsReadOnceForManyQueries() throws {
        let calls = PromptCalls()
        let s = searchState(calls: calls)
        let model = ActivityPromptModel(s)
        model.recentQuery = "s"
        #expect(try names(Prompt.view(s, model: model)) == ["Task 0", "Old spec", "Spec review"])
        model.recentQuery = "sp"
        #expect(try names(Prompt.view(s, model: model)) == ["Old spec", "Spec review"])
        #expect(poolCalls(calls) == 1)
    }

    @Test func aTapOnAMatchFillsTheDraftAndDoesNotStart() throws {
        let calls = PromptCalls()
        let s = searchState(calls: calls)
        let model = ActivityPromptModel(s)
        model.recentQuery = "old"
        try Prompt.tap(Prompt.view(s, model: model), "prompt.recent.0")
        #expect(model.draft.text == "Old spec")
        #expect(model.draft.category == "Writing")
        #expect(calls.started.isEmpty)
    }

    @Test func theRunningEventShowsWhenItsTitleMatches() throws {
        let s = searchState { $0.runningEvent = Prompt.event("Design sync") }
        let model = ActivityPromptModel(s)
        model.recentQuery = "design"
        let sut = try Prompt.view(s, model: model)
        #expect(names(sut) == ["Design sync"])
        try Prompt.tap(sut, "prompt.recent.0")
        #expect(model.draft.sourceEventID == "e1")
    }

    @Test func theRunningEventHidesWhenItsTitleDoesNotMatch() throws {
        let s = searchState { $0.runningEvent = Prompt.event("Design sync") }
        let model = ActivityPromptModel(s)
        model.recentQuery = "mail"
        let sut = try Prompt.view(s, model: model)
        #expect(names(sut) == ["Mail"])
    }

    @Test func theFirstMatchHasTheFirstCommandKey() throws {
        let s = searchState()
        let model = ActivityPromptModel(s)
        model.recentQuery = "spec"
        let sut = try Prompt.view(s, model: model)
        #expect(names(sut).first == "Old spec")
        let button = try sut.find(viewWithAccessibilityIdentifier: "prompt.recent.0").find(ViewType.Button.self, relation: .parent)
        let key = try #require(try button.modifier(PromptKey.self).actualView().shortcut)
        #expect(key.key == KeyEquivalent("1"))
        #expect(Prompt.hasText(sut, "⌘1"))
    }
}
