import Foundation
import SathiCore
import SathiTestSupport
import Testing

@MainActor
@Suite("Engine tracker away card")
struct EngineTrackerAwayCardTests {
    private func lockedHarness(lockAt minutes: Double, unlockAt back: Double) -> EngineHarness {
        let h = EngineHarness.tracker(at: wed(10)) { $0.prefs.tracker.askEveryMinutes = 30 }
        h.start("Write spec", minutes: 30)
        h.clock.advance(minutes: minutes)
        h.engine.presenceChanged(.locked)
        h.clock.advance(minutes: back - minutes)
        h.engine.presenceChanged(.unlocked)
        return h
    }

    @Test func welcomeBackKnowsWhenTheStoppedActivityStarted() {
        let h = lockedHarness(lockAt: 20, unlockAt: 50)
        let s = h.engine.trackerPromptState(.welcomeBack)
        #expect(s?.stoppedByAway == "Write spec")
        #expect(s?.stoppedStart == wed(10))
        #expect(s?.stoppedEnd == wed(10, 20))
    }

    @Test func welcomeBackStopsTheCardWhereTheStoredRowEnds() throws {
        let h = lockedHarness(lockAt: 40, unlockAt: 60)
        let s = try #require(h.engine.trackerPromptState(.welcomeBack))
        #expect(s.stoppedEnd == h.saved[0].end)
        #expect(s.stoppedEnd == wed(10, 30))
        let stop = Copywriter.trackerClock(wed(10, 30), calendar: s.calendar)
        #expect(ActivityPromptBuilder.screen(s).card?.detail == "30 min · stopped " + stop + ", Mac locked")
    }

    @Test func welcomeBackWithNothingStoppedHasNoStoppedStart() {
        let h = EngineHarness.tracker(at: wed(10))
        h.engine.presenceChanged(.locked)
        h.clock.advance(minutes: 10)
        h.engine.presenceChanged(.unlocked)
        #expect(h.promptKind == .welcomeBack)
        #expect(h.engine.trackerPromptState(.welcomeBack)?.stoppedStart == nil)
    }
}
