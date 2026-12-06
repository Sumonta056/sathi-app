import Foundation
import SathiCore
import SathiTestSupport
import Testing

@MainActor
@Suite("Engine recent search pool")
struct EngineRecentSearchPoolTests {
    private func work(_ text: String, _ at: Date, category: String = "Coding") -> Activity {
        Activity(text: text, category: category, start: at, end: at.addingTimeInterval(1800))
    }

    private var spread: [Activity] {
        [
            work("This month", day(2026, 3, 2, 9)),
            work("Last month", day(2026, 2, 15, 9)),
            work("Two back", day(2026, 1, 15, 9)),
            work("Three back", day(2025, 12, 15, 9))
        ]
    }

    @Test func thePoolCoversThisMonthAndTheTwoBefore() {
        let h = EngineHarness.tracker(at: wed(10), activities: spread)
        #expect(h.engine.recentSearchPool.map(\.text) == ["This month", "Last month", "Two back"])
    }

    @Test func thePromptPoolActionReturnsTheSearchPool() throws {
        let h = EngineHarness.tracker(at: wed(10), activities: spread)
        let state = try #require(h.engine.trackerPromptState(.whatNow))
        #expect(state.actions.recentPool().map(\.text) == ["This month", "Last month", "Two back"])
    }

    @Test func theRecentsStillCoverOnlyThisMonthAndTheLast() throws {
        let h = EngineHarness.tracker(at: wed(10), activities: spread)
        let state = try #require(h.engine.trackerPromptState(.whatNow))
        #expect(state.recents.map(\.text) == ["This month", "Last month"])
    }

    @Test func thePoolNamesTheSameTextAndCategoryOnce() {
        let items = [
            work("Spec", day(2026, 3, 2, 9)),
            work("Spec", day(2026, 1, 10, 9)),
            work("Spec", day(2026, 1, 11, 9), category: "Review")
        ]
        let h = EngineHarness.tracker(at: wed(10), activities: items)
        #expect(h.engine.recentSearchPool.count == 2)
    }

    @Test func thePoolHoldsMoreThanTheTenRecents() throws {
        let items = (0 ..< 30).map { work("T\($0)", day(2026, 1, 1, 8).addingTimeInterval(TimeInterval($0) * 3600)) }
        let h = EngineHarness.tracker(at: wed(10), activities: items)
        let state = try #require(h.engine.trackerPromptState(.whatNow))
        #expect(state.actions.recentPool().count == 30)
        #expect(state.recents.isEmpty)
    }

    @Test func thePoolStopsAtTheSearchMax() {
        let items = (0 ..< 210).map { work("T\($0)", day(2026, 2, 1, 0).addingTimeInterval(TimeInterval($0) * 3600)) }
        let h = EngineHarness.tracker(at: wed(10), activities: items)
        #expect(h.engine.recentSearchPool.count == 200)
        #expect(h.engine.recentSearchPool.first?.text == "T209")
    }
}
