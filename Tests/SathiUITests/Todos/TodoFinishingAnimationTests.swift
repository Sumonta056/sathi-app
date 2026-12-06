import Foundation
import SathiTestSupport
@testable import SathiUI
import SwiftUI
import Testing

@MainActor
final class TodoAnimateSpy {
    struct Call {
        let animation: Animation
        let before: TodoFinishPhase?
        let after: TodoFinishPhase?
    }

    weak var sut: TodoFinishing?
    let id: String
    private(set) var calls: [Call] = []

    init(id: String) {
        self.id = id
    }

    func run(_ animation: Animation, _ body: () -> Void) {
        let before = sut?.phase(id)
        body()
        calls.append(Call(animation: animation, before: before, after: sut?.phase(id)))
    }
}

extension TodoFinishingGate {
    func animatedFinishing(_ spy: TodoAnimateSpy) -> TodoFinishing {
        let sut = TodoFinishing(
            wait: { [self] in await wait($0) },
            animate: { [spy] in spy.run($0, $1) },
            write: { [self] in record($0) }
        )
        spy.sut = sut
        return sut
    }
}

@MainActor
@Suite("Todo finishing animation")
struct TodoFinishingAnimationTests {
    @Test func theLeaveAnimationIsAnEaseInOverTheFoldTime() {
        #expect(TodoFinishing.leaveAnimation == .easeIn(duration: UIMetrics.todoFoldSeconds))
    }

    @Test func whenTheHoldEndsTheRowStartsLeavingInsideTheLeaveAnimation() async throws {
        let gate = TodoFinishingGate()
        let spy = TodoAnimateSpy(id: "a")
        let sut = gate.animatedFinishing(spy)
        sut.tick("a")
        await waitUntil { gate.waiting == 1 }
        #expect(spy.calls.isEmpty)
        gate.release()
        await waitUntil { sut.phase("a") == .leaving && gate.waiting == 1 }
        #expect(spy.calls.count == 1)
        let call = try #require(spy.calls.first)
        #expect(call.before == .checked)
        #expect(call.after == .leaving)
        #expect(call.animation == TodoFinishing.leaveAnimation)
        #expect(gate.writes.isEmpty)
    }

    @Test func anUndoDuringTheHoldIsNotAnimated() async {
        let gate = TodoFinishingGate()
        let spy = TodoAnimateSpy(id: "a")
        let sut = gate.animatedFinishing(spy)
        sut.tick("a")
        await waitUntil { gate.waiting == 1 }
        sut.tick("a")
        gate.release()
        await gate.settle()
        gate.release()
        await gate.settle()
        #expect(sut.phase("a") == nil)
        #expect(spy.calls.isEmpty)
        #expect(gate.writes.isEmpty)
    }

    @Test func flushDuringTheHoldStartsLeavingInsideTheLeaveAnimationAndWritesOnce() async throws {
        let gate = TodoFinishingGate()
        let spy = TodoAnimateSpy(id: "a")
        let sut = gate.animatedFinishing(spy)
        sut.tick("a")
        await waitUntil { gate.waiting == 1 }
        sut.flush()
        let call = try #require(spy.calls.first)
        #expect(call.before == .checked)
        #expect(call.after == .leaving)
        #expect(call.animation == TodoFinishing.leaveAnimation)
        #expect(gate.writes == ["a"])
        gate.release()
        await gate.settle()
        gate.release()
        await gate.settle()
        #expect(gate.writes == ["a"])
        #expect(sut.phase("a") == .leaving)
    }

    @Test func theWriteAfterTheFoldDoesNotAnimateAgain() async {
        let gate = TodoFinishingGate()
        let spy = TodoAnimateSpy(id: "a")
        let sut = gate.animatedFinishing(spy)
        sut.tick("a")
        await waitUntil { gate.waiting == 1 }
        gate.release()
        await waitUntil { sut.phase("a") == .leaving && gate.waiting == 1 }
        gate.release()
        await waitUntil { !gate.writes.isEmpty }
        await gate.settle()
        #expect(gate.writes == ["a"])
        #expect(spy.calls.count == 1)
    }

    @Test func aFailedWriteUnfoldsTheRowInsideTheLeaveAnimation() async throws {
        let gate = TodoFinishingGate()
        let spy = TodoAnimateSpy(id: "a")
        let sut = gate.animatedFinishing(spy)
        sut.tick("a")
        await waitUntil { gate.waiting == 1 }
        sut.flush()
        sut.resolve("a", failed: true, open: [])
        #expect(spy.calls.count == 2)
        let call = try #require(spy.calls.last)
        #expect(call.before == .leaving)
        #expect(call.after == nil)
        #expect(call.animation == TodoFinishing.leaveAnimation)
    }
}
