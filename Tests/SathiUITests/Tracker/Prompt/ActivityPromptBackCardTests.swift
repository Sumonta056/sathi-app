import Foundation
import SathiCore
@testable import SathiUI
import SwiftUI
import Testing
import ViewInspector

@MainActor
@Suite("Activity prompt back card")
struct ActivityPromptBackCardTests {
    private static let otherKinds: [PromptKind] = [.whatNow, .center, .stillOnIt]

    private func card(_ s: TrackerPromptState) throws -> InspectableView<ViewType.ClassifiedView> {
        try Prompt.view(s).find(viewWithAccessibilityIdentifier: "prompt.card")
    }

    private func returnBound(_ kind: PromptKind) -> TrackerPromptState {
        var s = Reasons.withKeep(kind)
        s.draft.text = ""
        return s
    }

    private func name(_ kind: PromptKind) -> String {
        switch kind {
        case .center, .stillOnIt: "Code review"
        default: "Coding"
        }
    }

    @Test func theBackTitleStaysOnOneLineSoThePromptFits() throws {
        let sut = try card(Reasons.withKeep(.welcomeBack))
        #expect(try sut.find(text: "Coding").lineLimit() == 1)
    }

    @Test(arguments: otherKinds)
    func otherTitlesStayOnOneLine(_ kind: PromptKind) throws {
        let sut = try card(Reasons.withKeep(kind))
        #expect(try sut.find(text: name(kind)).lineLimit() == 1)
    }

    @Test func theBackKeepButtonSaysContinue() throws {
        let sut = try card(Reasons.withKeep(.welcomeBack))
        #expect(try Prompt.buttonText(sut, "prompt.keep").contains("Continue"))
        #expect(!Prompt.hasText(sut, "Back to Coding"))
    }

    @Test func theBackKeepButtonShowsTheReturnBadgeWhenReturnKeeps() throws {
        let s = returnBound(.welcomeBack)
        let commands = PromptCommands(state: s, screen: ActivityPromptBuilder.screen(s), model: ActivityPromptModel(s))
        #expect(commands.entersKeep)
        #expect(try Prompt.hasText(card(s), "↵"))
    }

    @Test func theBackKeepButtonHasNoBadgeWhenReturnStarts() throws {
        #expect(try !Prompt.hasText(card(Reasons.withKeep(.welcomeBack)), "↵"))
    }

    @Test(arguments: [PromptKind.whatNow, .center, .stillOnIt, .welcomeBack])
    func everyCardShowsTheReturnBadgeWhenReturnKeeps(_ kind: PromptKind) throws {
        let s = returnBound(kind)
        let commands = PromptCommands(state: s, screen: ActivityPromptBuilder.screen(s), model: ActivityPromptModel(s))
        #expect(commands.entersKeep)
        #expect(try Prompt.buttonText(card(s), "prompt.keep").contains(Copywriter.activityPromptReturnKey))
    }

    @Test(arguments: [PromptKind.whatNow, .center, .stillOnIt, .welcomeBack])
    func noCardShowsTheReturnBadgeWhenReturnStarts(_ kind: PromptKind) throws {
        #expect(try !Prompt.hasText(card(Reasons.withKeep(kind)), Copywriter.activityPromptReturnKey))
    }

    @Test(arguments: [PromptKind.whatNow, .center, .stillOnIt, .welcomeBack])
    func noCardShowsTheReturnBadgeWhileSearchIsEditing(_ kind: PromptKind) throws {
        let s = returnBound(kind)
        let model = ActivityPromptModel(s)
        model.searchEditing = true
        let sut = try Prompt.view(s, model: model).find(viewWithAccessibilityIdentifier: "prompt.card")
        #expect(!Prompt.hasText(sut, Copywriter.activityPromptReturnKey))
    }

    @Test func theWhatNowKeepButtonSaysContinueAndIsReadWithTheName() throws {
        let sut = try card(Reasons.withKeep(.whatNow))
        #expect(try Prompt.buttonText(sut, "prompt.keep") == ["Continue"])
        let labelled = sut.findAll(where: { (try? $0.accessibilityLabel().string()) == "Continue Coding" })
        #expect(!labelled.isEmpty)
    }

    @Test func theShortcutKeepButtonSaysKeepGoingAndIsReadWithTheName() throws {
        let sut = try card(Reasons.withKeep(.center))
        #expect(try Prompt.buttonText(sut, "prompt.keep") == ["Keep going"])
        let labelled = sut.findAll(where: { (try? $0.accessibilityLabel().string()) == "Keep Code review" })
        #expect(!labelled.isEmpty)
    }

    @Test func theBackKeepButtonIsReadAsContinueAndTheName() throws {
        let sut = try card(Reasons.withKeep(.welcomeBack))
        let labelled = sut.findAll(where: { (try? $0.accessibilityLabel().string()) == "Continue Coding" })
        #expect(!labelled.isEmpty)
    }
}
