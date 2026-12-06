import Foundation
@testable import SathiCore
import SathiTestSupport
import Testing

@MainActor
@Suite("EngineTodoWriteRead")
struct EngineTodoWriteReadTests {
    private func ready() async -> EngineHarness {
        await EngineHarness.todosReady(items: [makeTodo("a", "Alpha"), makeTodo("b", "Bravo")])
    }

    private func title(_ h: EngineHarness, _ id: String) -> String? {
        h.engine.todoSnapshot.todos.first { $0.id == id }?.title
    }

    @Test func aDoneWriteReturnsAfterTheNewestReadWhenAStoreChangeReadsAgain() async {
        let h = await ready()
        h.todos.holdsReads = true
        let write = Task { await h.engine.setTodoDone("a", true) }
        await waitUntil { h.todos.suspendedReads == 1 }
        h.todos.todosValue = [makeTodo("a", "Alpha"), makeTodo("b", "Bravo 2")]
        h.engine.todosStoreChanged()
        await waitUntil { h.todos.suspendedReads == 2 }
        var returned = false
        let watch = Task {
            _ = await write.value
            returned = true
        }
        h.todos.releaseFirstRead()
        for _ in 0 ..< 200 {
            await Task.yield()
        }
        #expect(!returned || title(h, "b") == "Bravo 2")
        h.todos.holdsReads = false
        h.todos.releaseReads()
        await watch.value
        #expect(title(h, "b") == "Bravo 2")
        #expect(!h.engine.todoSnapshot.open.contains { $0.id == "a" })
    }

    @Test func aDoneWriteWithNoOtherReadReturnsAfterItsOwnRead() async {
        let h = await ready()
        h.todos.todosValue = [makeTodo("a", "Alpha"), makeTodo("b", "Bravo 2")]
        _ = await h.engine.setTodoDone("a", true)
        #expect(title(h, "b") == "Bravo 2")
    }
}
