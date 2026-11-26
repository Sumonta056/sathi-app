import Foundation
import SathiCore
import SathiTestSupport
import Testing

@Suite("TodoTagPrefs")
struct TodoTagPrefsTests {
    private func prefs(_ json: String) throws -> Prefs {
        try JSONDecoder().decode(Prefs.self, from: Data(json.utf8))
    }

    @Test func defaultsAreEmpty() {
        #expect(TodoPrefs().tags.isEmpty)
        #expect(TodoPrefs().tagColors.isEmpty)
    }

    @Test func oldTodosWithoutTagsLoadEmpty() throws {
        let p = try prefs(#"{"todos":{"isOn":true,"order":{"inbox":["a"]}}}"#)
        #expect(p.todos.tags.isEmpty)
        #expect(p.todos.tagColors.isEmpty)
        #expect(p.todos.isOn)
        #expect(p.todos.order == ["inbox": ["a"]])
    }

    @Test func savedTagsAndColorsLoad() throws {
        let p = try prefs(##"{"todos":{"tags":{"a":["work","Home"]},"tagColors":{"work":"#34C759"}}}"##)
        #expect(p.todos.tags == ["a": ["work", "Home"]])
        #expect(p.todos.tagColors == ["work": "#34C759"])
    }

    @Test func badTagsGiveEmptyAndKeepTheRest() throws {
        let p = try prefs(##"{"todos":{"isOn":true,"tags":"oops","tagColors":{"work":"#34C759"},"listOrder":["x"]}}"##)
        #expect(p.todos.tags.isEmpty)
        #expect(p.todos.tagColors == ["work": "#34C759"])
        #expect(p.todos.isOn)
        #expect(p.todos.listOrder == ["x"])
    }

    @Test func badTagColorsGiveEmptyAndKeepTheRest() throws {
        let p = try prefs(#"{"todos":{"isOn":true,"tags":{"a":["work"]},"tagColors":[1,2]},"water":{"intervalMinutes":45}}"#)
        #expect(p.todos.tagColors.isEmpty)
        #expect(p.todos.tags == ["a": ["work"]])
        #expect(p.todos.isOn)
        #expect(p.water.intervalMinutes == 45)
    }

    @Test func tagsRoundTrip() throws {
        var p = Prefs()
        p.todos.tags = ["a": ["work", "home"], "b": ["home"]]
        p.todos.tagColors = ["work": "#007AFF", "home": "#FF9500"]
        let back = try JSONDecoder().decode(Prefs.self, from: JSONEncoder().encode(p))
        #expect(back.todos.tags == p.todos.tags)
        #expect(back.todos.tagColors == p.todos.tagColors)
    }
}

@Suite("TodoTagPrefs file")
struct TodoTagPrefsFileTests {
    private let base = makeTempFolder()

    @Test func tagsSurviveSaveAndReload() {
        var p = Prefs()
        p.todos.tags = ["a": ["work"]]
        p.todos.tagColors = ["work": "#34C759"]
        let store = FileStateStore(base: base, delay: 3600)
        store.savePrefs(p)
        store.flush()
        let loaded = FileStateStore(base: base).loadPrefs()
        #expect(loaded.todos.tags == ["a": ["work"]])
        #expect(loaded.todos.tagColors == ["work": "#34C759"])
    }
}
