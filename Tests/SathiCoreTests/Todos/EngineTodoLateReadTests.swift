import Foundation
@testable import SathiCore
import SathiTestSupport
import Testing

@MainActor
@Suite("EngineTodoLateRead")
struct EngineTodoLateReadTests {
    private let start = day(2026, 3, 4, 10)
    private let due = TodoDue(date: day(2026, 3, 4, 9), hasTime: true)

    private func ready() async -> EngineHarness {
        await EngineHarness.todosReady(
            items: [makeTodo("a", "Alpha", due: due), makeTodo("b", "Bravo")]
        )
    }

    private func reread(_ h: EngineHarness) async {
        h.todos.revision += 1
        await h.engine.refreshTodosNow()
    }

    private func isOpen(_ h: EngineHarness, _ id: String) -> Bool {
        h.engine.todoSnapshot.open.contains { $0.id == id }
    }

    private func moveTo(_ h: EngineHarness, seconds: TimeInterval) {
        h.clock.now = start.addingTimeInterval(seconds)
        h.engine.tick()
    }

    @Test func aSavedDoneWriteHidesTheLateRead() async throws {
        let h = await ready()
        #expect(await h.engine.setTodoDone("a", true) == .done(id: "new"))
        #expect(!isOpen(h, "a"))
        let done = try #require(h.engine.todoSnapshot.recentCompleted.first { $0.id == "a" })
        #expect(done.isDone)
        #expect(done.doneAt == start)
        #expect(isOpen(h, "b"))
    }

    @Test func anotherReadWithinTheHoldStillShowsItDone() async {
        let h = await ready()
        await h.engine.setTodoDone("a", true)
        moveTo(h, seconds: 2)
        let reads = h.todos.readRequests.count
        await reread(h)
        #expect(h.todos.readRequests.count == reads + 1)
        #expect(!isOpen(h, "a"))
        #expect(h.engine.todoSnapshot.recentCompleted.map(\.id) == ["a"])
    }

    @Test func whenTheHoldEndsTheTickReadsAgainAndShowsTheStoreCopy() async {
        let h = await ready()
        await h.engine.setTodoDone("a", true)
        let reads = h.todos.readRequests.count
        moveTo(h, seconds: Timing.todoStaleDoneSeconds)
        await waitUntil { h.todos.readRequests.count > reads }
        await waitUntil { isOpen(h, "a") }
        #expect(h.todos.readRequests.count > reads)
        #expect(isOpen(h, "a"))
        #expect(h.engine.todoSnapshot.recentCompleted.isEmpty)
    }

    @Test func theHoldEndIsATickDeadline() async {
        let h = await ready()
        await h.engine.setTodoDone("a", true)
        moveTo(h, seconds: 1)
        #expect(h.engine.nextTickDelay() <= Timing.todoStaleDoneSeconds - 1)
    }

    @Test func aChangedStoreCopyShowsAsTheStoreGivesIt() async throws {
        let h = await ready()
        await h.engine.setTodoDone("a", true)
        let next = TodoDue(date: day(2026, 3, 5, 9), hasTime: true)
        h.todos.todosValue[0] = makeTodo("a", "Alpha", due: next)
        await reread(h)
        let a = try #require(h.engine.todoSnapshot.open.first { $0.id == "a" })
        #expect(a.due == next)
        #expect(!a.isDone)
    }

    @Test func aFailedWriteRemembersNothing() async {
        let h = await ready()
        h.todos.nextResult = .failed
        #expect(await h.engine.setTodoDone("a", true) == .failed)
        await reread(h)
        #expect(isOpen(h, "a"))
        #expect(h.engine.todoSnapshot.recentCompleted.isEmpty)
    }

    @Test func aNotDoneWriteEndsTheHoldAtOnce() async {
        let h = await ready()
        await h.engine.setTodoDone("a", true)
        #expect(!isOpen(h, "a"))
        await h.engine.setTodoDone("a", false)
        await reread(h)
        #expect(isOpen(h, "a"))
        #expect(h.engine.todoSnapshot.recentCompleted.isEmpty)
    }

    @Test func doneTodoNowAlsoHidesTheLateRead() async {
        let h = await ready()
        #expect(await h.engine.doneTodoNow("a"))
        #expect(!isOpen(h, "a"))
        await reread(h)
        #expect(!isOpen(h, "a"))
        #expect(h.engine.todoSnapshot.recentCompleted.map(\.id) == ["a"])
    }
}
