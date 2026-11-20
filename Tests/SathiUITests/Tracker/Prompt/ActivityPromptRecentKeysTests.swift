import AppKit
import Foundation
import SathiCore
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite("Activity prompt recent search keys")
struct ActivityPromptRecentKeysTests {
    private let pool = [
        RecentActivity(text: "Old spec", category: "Writing", length: 2700),
        RecentActivity(text: "Mail", category: "Admin", length: 600)
    ]

    private func state(_ calls: PromptCalls = PromptCalls()) -> TrackerPromptState {
        let pool = pool
        return Prompt.state(.whatNow, calls: calls) {
            $0.recents = Prompt.recents(10)
            $0.actions.recentPool = {
                calls.calls.append("pool")
                return pool
            }
        }
    }

    private func shortcut(_ sut: InspectableView<some BaseViewType>, _ id: String) throws -> KeyboardShortcut? {
        let button = try sut.find(viewWithAccessibilityIdentifier: id).find(ViewType.Button.self, relation: .parent)
        guard let key = try? button.modifier(PromptKey.self) else { return nil }
        return try key.actualView().shortcut
    }

    @Test func returnAndEscStartAndSkipWhenTheSearchIsNotFocused() throws {
        let s = state()
        let sut = try Prompt.view(s, model: ActivityPromptModel(s))
        #expect(try shortcut(sut, "tracker.start") == .defaultAction)
        #expect(try shortcut(sut, "tracker.skip") == .cancelAction)
    }

    @Test func returnAndEscStayInTheSearchWhileItHasFocus() throws {
        let s = state()
        let model = ActivityPromptModel(s)
        model.searchEditing = true
        let sut = try Prompt.view(s, model: model)
        #expect(try shortcut(sut, "tracker.start") == nil)
        #expect(try shortcut(sut, "tracker.skip") == nil)
    }

    @Test func aNewReasonKeepsTheQueryAndReadsThePoolOnce() {
        let calls = PromptCalls()
        let s = state(calls)
        let old = ActivityPromptModel(s)
        old.recentQuery = "spec"
        let new = ActivityPromptModel(s)
        new.carry(from: old)
        #expect(new.recentQuery == "spec")
        #expect(new.recentMatches.map(\.text) == ["Old spec"])
        #expect(calls.calls.count { $0 == "pool" } == 1)
    }

    @Test func theRecentListHidesItsScrollBar() throws {
        let s = state()
        let window = BackFit.window(ActivityPromptView(state: s, model: nil))
        let scroll = try #require(window.contentView.flatMap(BackFit.recentListScroll))
        #expect(BackFit.scrollBarHidden(scroll))
        #expect(scroll.verticalScroller.map { $0.isHidden || $0.frame.width == 0 } ?? true)
    }
}
