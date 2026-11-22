import Foundation
import SathiCore
import SathiTestSupport
import Testing

@Suite("Activity prompt back detail")
struct ActivityPromptBackDetailTests {
    private typealias Fix = PromptFixture

    @Test func theDetailUsesTheStoredRowEnd() {
        let s = Fix.screen(.welcomeBack) {
            $0.lastActivity = ActivityDraft(text: "Code review", category: "Coding")
            $0.stoppedByAway = "Code review"
            $0.stoppedStart = Fix.at(9, 13)
            $0.stoppedEnd = Fix.at(9, 40)
            $0.away?.cause = .locked
        }
        #expect(s.card?.detail == "27 min · stopped " + Fix.clock(Fix.at(9, 40)) + ", Mac locked")
    }

    @Test func theDetailIsEmptyWhenTheAwayStoppedAnotherActivity() {
        let s = Fix.screen(.welcomeBack) {
            $0.lastActivity = ActivityDraft(text: "Code review", category: "Coding")
            $0.stoppedByAway = "Reading"
            $0.stoppedStart = Fix.at(9, 13)
            $0.stoppedEnd = Fix.at(9, 55)
        }
        #expect(s.card?.text == "Code review")
        #expect(s.card?.detail == "")
    }

    @Test func theDetailIsEmptyWithoutTheStoppedEnd() {
        let s = Fix.screen(.welcomeBack) {
            $0.lastActivity = ActivityDraft(text: "Code review", category: "Coding")
            $0.stoppedByAway = "Code review"
            $0.stoppedStart = Fix.at(9, 13)
        }
        #expect(s.card?.detail == "")
    }

    @Test func backCardDetailCountsWholeMinutesFromTheStartToTheAway() {
        let s = Fix.screen(.welcomeBack) {
            $0.stoppedByAway = "Code review"
            $0.stoppedStart = Fix.at(9, 13).addingTimeInterval(-30)
            $0.stoppedEnd = Fix.at(9, 55)
            $0.away?.cause = .locked
        }
        #expect(s.card?.detail == "42 min · stopped " + Fix.clock(Fix.at(9, 55)) + ", Mac locked")
    }

    @Test func backCardDetailNeverRepeatsTheName() {
        let s = Fix.screen(.welcomeBack) {
            $0.stoppedByAway = "Code review"
            $0.stoppedStart = Fix.at(9, 13)
            $0.stoppedEnd = Fix.at(9, 55)
        }
        #expect(s.card?.detail.contains("Code review") == false)
    }

    @Test func backCardDetailIsEmptyWithoutTheStoppedStart() {
        let s = Fix.screen(.welcomeBack) { $0.stoppedByAway = "Code review" }
        #expect(s.card?.detail == "")
        #expect(s.card?.tag == "WHERE YOU LEFT OFF")
        #expect(s.message == "You were away 35 min.")
    }

    @Test func backCardDetailIsEmptyWithoutAStoppedActivity() {
        let s = Fix.screen(.welcomeBack) { $0.stoppedStart = Fix.at(9, 13); $0.stoppedEnd = Fix.at(9, 55) }
        #expect(s.card?.detail == "")
    }

    @Test func backCardDetailIsEmptyWithoutAnAway() {
        let s = Fix.screen(.welcomeBack) {
            $0.stoppedByAway = "Code review"
            $0.stoppedStart = Fix.at(9, 13)
            $0.stoppedEnd = Fix.at(9, 55)
            $0.away = nil
        }
        #expect(s.card?.detail == "")
    }
}
