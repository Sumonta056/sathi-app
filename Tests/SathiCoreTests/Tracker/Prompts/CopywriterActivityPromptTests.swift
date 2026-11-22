import Foundation
import SathiCore
import SathiTestSupport
import Testing

@Suite("Copywriter activity prompt")
struct CopywriterActivityPromptTests {
    private typealias Fix = PromptFixture

    @Test func bodyWordsMatchTheSpec() {
        #expect(Copywriter.activityPromptField == "Type what you do, or tap a card on the left")
        #expect(Copywriter.activityPromptAddPlace == "+ Place")
        #expect(Copywriter.activityPromptReallyStarted == "It really started at")
        #expect(Copywriter.activityPromptEscSkip == "Esc: Skip")
    }

    @Test func paneAndRowWordsMatchTheSpec() {
        #expect(Copywriter.activityPromptRecentLabel == "RECENT")
        #expect(Copywriter.activityPromptSearch == "Search")
        #expect(Copywriter.activityPromptQuiet == "Quiet")
        #expect(Copywriter.activityPromptAllowCalendar == "Allow calendar access")
        #expect(Copywriter.activityPromptKey(1) == "⌘1")
        #expect(Copywriter.activityPromptKey(6) == "⌘6")
    }

    @Test func recentCardDetailNamesTheCategoryAndTheLastLength() {
        #expect(Copywriter.activityPromptRecentDetail(category: "Work", length: 2700) == "Work · last 45 min")
        #expect(Copywriter.activityPromptRecentDetail(category: "Coding Hobby", length: 3600) == "Coding Hobby · last 1 h")
        #expect(Copywriter.activityPromptRecentDetail(category: nil, length: 1800) == "No category · last 30 min")
    }

    @Test func theRecentPaneShowsTheLastTenAndSearchesThreeMonths() {
        #expect(Limits.recentMax == 10)
        #expect(Limits.recentKeys == 9)
        #expect(Limits.recentSearchMonths == 3)
        #expect(Limits.recentSearchMax == 200)
    }

    @Test func searchWordsMatchTheSpec() {
        #expect(Copywriter.activityPromptNoMatch == "No match")
        #expect(Copywriter.activityPromptNoMatchDetail == "Nothing in the last 3 months.")
        #expect(Copywriter.activityPromptMatches(1) == "1 match · last 3 months")
        #expect(Copywriter.activityPromptMatches(5) == "5 matches · last 3 months")
    }

    @Test func startedLinkSaysNowOrTheTime() {
        #expect(Copywriter.activityPromptStarted(nil, calendar: Fix.calendar) == "Started: Now · change")
        #expect(Copywriter.activityPromptStarted(Fix.at(10, 15), calendar: Fix.calendar) == "Started: " + Fix.clock(Fix.at(10, 15)) + " · change")
    }

    @Test func eventLengthIsUntilItsEnd() {
        #expect(Copywriter.activityPromptUntil(Fix.at(13), calendar: Fix.calendar) == "Until " + Fix.clock(Fix.at(13)))
    }

    @Test func shortcutTagWithNoShortcutIsYouAsked() {
        let s = Fix.screen(.center) { $0.shortcut = nil }
        #expect(s.tag == "YOU ASKED")
    }

    @Test func runningCardWordsMatchTheSpec() {
        #expect(Copywriter.activityPromptNowRunning == "NOW RUNNING")
        #expect(Copywriter.activityPromptBeforeYouLeft == "WHERE YOU LEFT OFF")
        #expect(Copywriter.activityPromptLastActivity == "LAST ACTIVITY")
        #expect(Copywriter.activityPromptOrSwitch == "or switch to something new")
        #expect(Copywriter.activityPromptWelcomeTitle == "Welcome back. Where were you?")
        #expect(Copywriter.activityPromptKeepItOrSwitch == "Keep it, or type a new one to switch.")
        #expect(Copywriter.activityPromptContinueOrStart == "Continue it, or start something new.")
    }

    @Test func runningCardLinesNameTheActivityAndTheMinutes() {
        #expect(Copywriter.activityPromptStillTitle("Code review") == "Still on Code review?")
        #expect(Copywriter.activityPromptKeepOrSwitch(minutes: 42) == "42 min so far. Keep going, or switch.")
    }

    @Test func cardDetailShowsTheLengthOrSoFarForOpen() {
        let started = "Started " + Fix.clock(Fix.at(10))
        let timed = Copywriter.activityPromptCardDetail(start: Fix.at(10), minutes: 20, length: 30, calendar: Fix.calendar)
        let open = Copywriter.activityPromptCardDetail(start: Fix.at(10), minutes: 75, length: nil, calendar: Fix.calendar)
        #expect(timed == started + " · 20 of 30 min")
        #expect(open == started + " · 75 min so far")
    }

    @Test func cardDetailSaysHowFarPastTheLength() {
        let started = "Started " + Fix.clock(Fix.at(10))
        let over = Copywriter.activityPromptCardDetail(start: Fix.at(10), minutes: 45, length: 15, calendar: Fix.calendar)
        let exact = Copywriter.activityPromptCardDetail(start: Fix.at(10), minutes: 20, length: 20, calendar: Fix.calendar)
        #expect(over == started + " · 45 min · 30 min over")
        #expect(exact == started + " · 20 of 20 min")
    }

    @Test(arguments: [
        (AwayCause.locked, "Mac locked"),
        (AwayCause.asleep, "Mac went to sleep"),
        (AwayCause.idle, "Mac idle"),
        (AwayCause.onBreak, "on a break"),
        (AwayCause.chosen, "you went away"),
    ])
    func backDetailSaysTheMinutesTheStopTimeAndTheShortCause(cause: AwayCause, short: String) {
        let line = Copywriter.activityPromptBackDetail(minutes: 42, stoppedAt: Fix.at(15, 15), cause: cause, calendar: Fix.calendar)
        #expect(line == "42 min · stopped " + Fix.clock(Fix.at(15, 15)) + ", " + short)
    }
}
