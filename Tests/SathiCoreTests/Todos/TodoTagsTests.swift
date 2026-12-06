import Foundation
import SathiCore
import Testing

@Suite("TodoTags")
struct TodoTagsTests {
    @Test(arguments: [
        ("work", "work"),
        ("  work  ", "work"),
        ("#work", "work"),
        ("###work", "work"),
        ("  #deep work ", "deep-work"),
        ("a  b\t c", "a-b-c"),
        ("Home Office", "Home-Office")
    ])
    func cleanShapesTheName(_ raw: String, _ expected: String) {
        #expect(TodoTags.clean(raw) == expected)
    }

    @Test(arguments: ["", "   ", "#", "## ", "\t\n"])
    func cleanOfAnEmptyNameIsNil(_ raw: String) {
        #expect(TodoTags.clean(raw) == nil)
    }

    @Test func cleanCutsTheNameToTheMax() {
        let long = String(repeating: "x", count: 40)
        #expect(TodoTags.clean(long) == String(repeating: "x", count: 24))
        #expect(Limits.todoTagNameMax == 24)
    }

    @Test func cleanKeepsANameOfExactlyTheMax() {
        let name = String(repeating: "y", count: 24)
        #expect(TodoTags.clean(name) == name)
    }

    @Test func keyIsLowerCase() {
        #expect(TodoTags.key("Deep-Work") == "deep-work")
        #expect(TodoTags.key("home") == "home")
    }

    @Test func addingAppendsACleanName() {
        #expect(TodoTags.adding(" #deep work", to: ["home"]) == ["home", "deep-work"])
    }

    @Test func addingANameThatExistsInAnotherCaseKeepsTheFirstSpelling() {
        #expect(TodoTags.adding("WORK", to: ["Work", "home"]) == ["Work", "home"])
    }

    @Test func addingAnEmptyNameChangesNothing() {
        #expect(TodoTags.adding("  # ", to: ["home"]) == ["home"])
    }

    @Test func addingToAnEmptyList() {
        #expect(TodoTags.adding("home", to: []) == ["home"])
    }

    @Test func allIsUniqueWithoutRegardToCase() {
        let all = TodoTags.all(in: ["a": ["work", "home"], "b": ["Work"], "c": ["HOME", "zed"]])
        #expect(all.count == 3)
        #expect(Set(all.map(TodoTags.key)) == ["work", "home", "zed"])
    }

    @Test func allIsAToZWithoutRegardToCase() {
        let all = TodoTags.all(in: ["a": ["zed", "Beta"], "b": ["alpha", "Gamma"]])
        #expect(all == ["alpha", "Beta", "Gamma", "zed"])
    }

    @Test func allOfNoTagsIsEmpty() {
        #expect(TodoTags.all(in: [:]).isEmpty)
        #expect(TodoTags.all(in: ["a": []]).isEmpty)
    }

    @Test func splitShowsUpToTheMaxAndCountsTheRest() {
        let r = TodoTags.split(["a", "b", "c", "d", "e"], max: 3)
        #expect(r.shown == ["a", "b", "c"])
        #expect(r.more == 2)
    }

    @Test func splitOfFewTagsHasNoMore() {
        let r = TodoTags.split(["a", "b"], max: 3)
        #expect(r.shown == ["a", "b"])
        #expect(r.more == 0)
    }

    @Test func splitForTheNarrowRow() {
        let r = TodoTags.split(["a", "b", "c"], max: Limits.todoTagsShownNarrow)
        #expect(r.shown == ["a"])
        #expect(r.more == 2)
    }

    @Test func shownLimits() {
        #expect(Limits.todoTagsShown == 3)
        #expect(Limits.todoTagsShownNarrow == 1)
        #expect(Limits.todoTagsShownBoard == 1)
    }

    @Test func colorIsTheSavedPaletteColor() {
        #expect(TodoTags.color(of: "Work", in: ["work": "#34C759"]) == "#34C759")
    }

    @Test func aColorNotInThePaletteIsGrey() {
        #expect(TodoTags.color(of: "work", in: ["work": "#123456"]) == "#8E8E93")
    }

    @Test func aTagWithNoColorIsTheLastPaletteColor() {
        #expect(TodoTags.color(of: "work", in: [:]) == Limits.todoListColors.last)
    }
}
