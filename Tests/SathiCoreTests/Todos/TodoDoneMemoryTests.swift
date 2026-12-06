import Foundation
@testable import SathiCore
import SathiTestSupport
import Testing

@Suite("TodoDoneMemory")
struct TodoDoneMemoryTests {
    private let wrote = day(2026, 3, 4, 10)
    private let due = TodoDue(date: day(2026, 3, 4, 9), hasTime: true)
    private var report: Todo { makeTodo("a", "Report", due: due) }
    private var other: Todo { makeTodo("b", "Other") }

    private func memory() -> TodoDoneMemory {
        var m = TodoDoneMemory()
        m.remember(report, at: wrote)
        return m
    }

    @Test func anIdenticalCopyWithinTheHoldShowsDoneAtTheWriteTime() {
        let out = memory().apply([report], now: wrote.addingTimeInterval(1))
        #expect(out.count == 1)
        #expect(out[0].id == "a")
        #expect(out[0].isDone)
        #expect(out[0].doneAt == wrote)
        #expect(out[0].title == "Report")
        #expect(out[0].due == due)
    }

    @Test func aCopyJustBeforeTheHoldEndsStillShowsDone() {
        let out = memory().apply([report], now: wrote.addingTimeInterval(Timing.todoStaleDoneSeconds - 0.01))
        #expect(out[0].isDone)
    }

    @Test func theHoldIsThreeSeconds() {
        #expect(Timing.todoStaleDoneSeconds == 3)
    }

    @Test func aChangedCopyShowsAsTheStoreGivesIt() {
        var moved = report
        moved.due = TodoDue(date: day(2026, 3, 5, 9), hasTime: true)
        let out = memory().apply([moved], now: wrote.addingTimeInterval(1))
        #expect(out == [moved])
        #expect(!out[0].isDone)
    }

    @Test(arguments: [3.0, 3.5, 60.0])
    func atOrAfterTheHoldTheCopyIsUnchanged(_ later: TimeInterval) {
        let out = memory().apply([report], now: wrote.addingTimeInterval(later))
        #expect(out == [report])
    }

    @Test func forgetEndsItAtOnce() {
        var m = memory()
        m.forget("a")
        #expect(m.apply([report], now: wrote.addingTimeInterval(1)) == [report])
    }

    @Test func unknownIdsAreUnchangedAndOrderIsKept() {
        let third = makeTodo("c", "Third")
        let out = memory().apply([other, report, third], now: wrote.addingTimeInterval(1))
        #expect(out.map(\.id) == ["b", "a", "c"])
        #expect(out[0] == other)
        #expect(out[2] == third)
        #expect(out[1].isDone)
    }

    @Test func anEmptyMemoryChangesNothing() {
        let out = TodoDoneMemory().apply([report, other], now: wrote)
        #expect(out == [report, other])
    }

    @Test func nextExpiryIsNilWhenEmpty() {
        #expect(TodoDoneMemory().nextExpiry == nil)
    }

    @Test func nextExpiryIsTheEarliestEnd() {
        var m = memory()
        m.remember(other, at: wrote.addingTimeInterval(1))
        #expect(m.nextExpiry == wrote.addingTimeInterval(Timing.todoStaleDoneSeconds))
    }

    @Test func nextExpiryIsNilAfterForget() {
        var m = memory()
        m.forget("a")
        #expect(m.nextExpiry == nil)
    }

    @Test func pruneBeforeTheEndRemovesNothing() {
        var m = memory()
        let removed = m.prune(now: wrote.addingTimeInterval(2))
        #expect(!removed)
        #expect(m.apply([report], now: wrote.addingTimeInterval(2))[0].isDone)
        #expect(m.nextExpiry == wrote.addingTimeInterval(Timing.todoStaleDoneSeconds))
    }

    @Test func pruneAtTheEndRemovesTheEntry() {
        var m = memory()
        let first = m.prune(now: wrote.addingTimeInterval(Timing.todoStaleDoneSeconds))
        #expect(first)
        #expect(m.nextExpiry == nil)
        let again = m.prune(now: wrote.addingTimeInterval(Timing.todoStaleDoneSeconds))
        #expect(!again)
    }

    @Test func pruneKeepsEntriesThatHaveNotEnded() {
        var m = memory()
        m.remember(other, at: wrote.addingTimeInterval(2))
        let removed = m.prune(now: wrote.addingTimeInterval(3))
        #expect(removed)
        #expect(m.nextExpiry == wrote.addingTimeInterval(2 + Timing.todoStaleDoneSeconds))
        #expect(m.apply([other], now: wrote.addingTimeInterval(3))[0].isDone)
    }

    @Test func rememberingAgainUsesTheNewWriteTime() {
        var m = memory()
        let later = wrote.addingTimeInterval(2)
        m.remember(report, at: later)
        let out = m.apply([report], now: wrote.addingTimeInterval(4))
        #expect(out[0].isDone)
        #expect(out[0].doneAt == later)
    }
}
