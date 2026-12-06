import Foundation
@testable import SathiCore
import SathiTestSupport
import Testing

@MainActor
@Suite("EngineTodoPopup")
struct EngineTodoPopupTests {
    private let today = TodoDue(date: day(2026, 3, 4), hasTime: false)

    private func workFirst() async -> EngineHarness {
        await EngineHarness.todosReady(
            lists: [makeTodoList("inbox", "Inbox"), makeTodoList("work", "Work"), makeReadOnlyTodoList("ro")],
            items: EngineHarness.pageItems
        ) { $0.prefs.todos.listOrder = ["work"] }
    }

    @Test(arguments: [TodoSmartList.today, .scheduled])
    func todayAndScheduledStartWithADueOfToday(_ smart: TodoSmartList) async {
        let h = await EngineHarness.pageFixture()
        #expect(h.engine.newTodoPopup(.smart(smart), chosen: nil) == .create(listID: "inbox", due: today))
    }

    @Test func allStartsWithNoDue() async {
        let h = await EngineHarness.pageFixture()
        #expect(h.engine.newTodoPopup(.smart(.all), chosen: nil) == .create(listID: "inbox", due: nil))
    }

    @Test func theFirstWritableListFollowsTheSavedListOrder() async {
        let h = await workFirst()
        #expect(h.engine.newTodoPopup(.smart(.all), chosen: nil) == .create(listID: "work", due: nil))
        #expect(h.engine.newTodoPopup(.smart(.today), chosen: nil) == .create(listID: "work", due: today))
    }

    @Test func aListPageStartsInThatList() async {
        let h = await EngineHarness.pageFixture()
        #expect(h.engine.newTodoPopup(.list("work"), chosen: nil) == .create(listID: "work", due: nil))
        #expect(h.engine.newTodoPopup(.list("inbox"), chosen: nil) == .create(listID: "inbox", due: nil))
    }

    @Test func aReadOnlyListPageStartsInTheFirstWritableList() async {
        let h = await workFirst()
        #expect(h.engine.newTodoPopup(.list("ro"), chosen: nil) == .create(listID: "work", due: nil))
    }

    @Test func completedStartsInTheFirstWritableList() async {
        let h = await workFirst()
        #expect(h.engine.newTodoPopup(.smart(.completed), chosen: nil) == .create(listID: "work", due: nil))
    }

    @Test func aChosenWritableBoardListIsTheStartList() async {
        let h = await EngineHarness.pageFixture(allView: .board)
        #expect(h.engine.newTodoPopup(.smart(.all), chosen: "work") == .create(listID: "work", due: nil))
    }

    @Test(arguments: ["gone", "ro"])
    func aChosenListThatIsGoneOrReadOnlyFallsBack(_ chosen: String) async {
        let h = await EngineHarness.pageFixture(allView: .board)
        #expect(h.engine.newTodoPopup(.smart(.all), chosen: chosen) == .create(listID: "inbox", due: nil))
    }

    @Test func noWritableListGivesNoPopup() async {
        let h = await EngineHarness.todosReady(lists: [makeReadOnlyTodoList("ro")], items: [makeTodo("e", "Echo", list: "ro")])
        #expect(h.engine.newTodoPopup(.smart(.all), chosen: nil) == nil)
        #expect(h.engine.newTodoPopup(.smart(.today), chosen: nil) == nil)
        #expect(h.engine.newTodoPopup(.list("ro"), chosen: nil) == nil)
        h.todos.listsValue.append(makeTodoList("work", "Work"))
        h.todos.revision += 1
        await h.engine.refreshTodosNow()
        #expect(h.engine.newTodoPopup(.list("ro"), chosen: nil) == .create(listID: "work", due: nil))
    }

    @Test func todosOffGivesNoPopup() async {
        let h = await EngineHarness.todosReady(on: false)
        #expect(h.engine.newTodoPopup(.smart(.all), chosen: nil) == nil)
        await h.engine.setTodosOn(true)
        #expect(h.engine.newTodoPopup(.smart(.all), chosen: nil) == .create(listID: "inbox", due: nil))
    }

    @Test func aChosenListIsTheAddTargetOnlyInBoard() async {
        let h = await EngineHarness.pageFixture(allView: .board)
        let page = h.engine.todoPage(.smart(.all))
        let fallback = page.targetListID
        #expect(page.addTarget(chosen: "work", board: true) == "work")
        #expect(page.addTarget(chosen: "work", board: false) == fallback)
        #expect(page.addTarget(chosen: nil, board: true) == fallback)
        #expect(page.addTarget(chosen: "gone", board: true) == fallback)
        #expect(page.addTarget(chosen: "ro", board: true) == fallback)
    }

    @Test func aPageWithNoTargetHasNoAddTarget() async {
        let h = await EngineHarness.pageFixture(allView: .board)
        let page = h.engine.todoPage(.smart(.completed))
        #expect(page.addTarget(chosen: "work", board: true) == nil)
        #expect(h.engine.todoPage(.list("work")).addTarget(chosen: nil, board: false) == "work")
    }
}
