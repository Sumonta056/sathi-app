import Foundation
import SathiTestSupport
@testable import SathiUI
import SQLite3
import Testing

@Suite("Reminders link reader")
struct RemindersLinkReaderTests {
    private let folder = makeTempFolder()
    private let reel = URL(string: "https://www.instagram.com/reel/x")!
    private let kept = URL(string: "https://example.com/kept")!
    private let other = URL(string: "https://example.com/a")!
    private let http = URL(string: "http://example.com/a")!
    private let early = URL(string: "https://example.com/early")!
    private var good: FixtureObject { FixtureObject(pk: 20, reminder: 2, url: kept.absoluteString) }

    private func file(_ name: String) -> URL {
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appendingPathComponent(name)
    }

    private func store(_ objects: [FixtureObject], in name: String = "Data-A.sqlite") {
        RemindersFixture.make(file(name), reminders: [(1, "todo-1"), (2, "todo-2")], objects: objects)
    }

    private var links: [String: URL] { RemindersLinkReader(folder: folder).links() }

    @Test func aLinkThroughReminder2IsFound() {
        store([FixtureObject(pk: 10, reminder: 1, url: reel.absoluteString)])
        #expect(links == ["todo-1": reel])
    }

    @Test(arguments: RemindersFixture.columns)
    func aLinkThroughAnyReminderColumnIsFound(_ column: String) {
        store([FixtureObject(pk: 10, reminder: 2, column: column, url: reel.absoluteString)])
        #expect(links == ["todo-2": reel])
    }

    @Test func twoStoresAreBothReadAndMerged() {
        store([FixtureObject(pk: 10, reminder: 1, url: reel.absoluteString)], in: "Data-A.sqlite")
        RemindersFixture.make(
            file("Data-B.sqlite"),
            reminders: [(7, "todo-9")],
            objects: [FixtureObject(pk: 4, reminder: 7, url: other.absoluteString)]
        )
        #expect(links == ["todo-1": reel, "todo-9": other])
    }

    @Test func aRowMarkedForDeletionIsSkipped() {
        store([FixtureObject(pk: 10, reminder: 1, url: reel.absoluteString, deletion: 1), good])
        #expect(links == ["todo-2": kept])
    }

    @Test func aRowWithoutADeletionMarkIsKept() {
        store([FixtureObject(pk: 10, reminder: 1, url: reel.absoluteString, deletion: nil)])
        #expect(links == ["todo-1": reel])
    }

    @Test func aRowThatIsNotAUrlAttachmentIsSkipped() {
        store([FixtureObject(pk: 10, reminder: 1, uti: "public.jpeg", url: reel.absoluteString), good])
        #expect(links == ["todo-2": kept])
    }

    @Test(arguments: ["mailto:someone@example.com", "file:///tmp/x", "https://", "https:///path", "not a url", ""])
    func aUrlThatIsNotAWebLinkWithAHostIsSkipped(_ raw: String) {
        store([FixtureObject(pk: 10, reminder: 1, url: raw), good])
        #expect(links == ["todo-2": kept])
    }

    @Test func aRowWithoutAUrlIsSkipped() {
        store([FixtureObject(pk: 10, reminder: 1, url: nil), good])
        #expect(links == ["todo-2": kept])
    }

    @Test func plainHttpIsKept() {
        store([FixtureObject(pk: 10, reminder: 1, url: http.absoluteString)])
        #expect(links == ["todo-1": http])
    }

    @Test func severalLinksKeepTheOneWithTheLowestPrimaryKey() {
        store([
            FixtureObject(pk: 9, reminder: 1, url: "https://example.com/late"),
            FixtureObject(pk: 3, reminder: 1, column: "ZREMINDER", url: early.absoluteString),
            FixtureObject(pk: 5, reminder: 1, url: "https://example.com/middle")
        ])
        #expect(links == ["todo-1": early])
    }

    @Test func aMissingFolderGivesNoLinks() {
        let missing = folder.appendingPathComponent("nope", isDirectory: true)
        #expect(RemindersLinkReader(folder: missing).links().isEmpty)
    }

    @Test func aJunkStoreDoesNotStopTheGoodOne() throws {
        try Data("not a database".utf8).write(to: file("Data-0.sqlite"))
        store([FixtureObject(pk: 10, reminder: 1, url: reel.absoluteString)], in: "Data-A.sqlite")
        #expect(links == ["todo-1": reel])
    }

    @Test func aStoreWithoutTheObjectTableGivesNoLinks() {
        RemindersFixture.make(file("Data-A.sqlite"), reminders: [(1, "todo-1")], objects: [], objectTable: false)
        #expect(links.isEmpty)
    }

    @Test func aStoreWithoutTheObjectTableDoesNotStopAnother() {
        RemindersFixture.make(file("Data-A.sqlite"), reminders: [(1, "todo-1")], objects: [], objectTable: false)
        store([FixtureObject(pk: 10, reminder: 2, url: reel.absoluteString)], in: "Data-B.sqlite")
        #expect(links == ["todo-2": reel])
    }

    @Test(arguments: ["Data-A.sqlite-wal", "Data-A.sqlite-shm", "Data-A.db", "Data-A.sqlite.bak", "notes.txt"])
    func otherFilesAreIgnored(_ name: String) {
        store([FixtureObject(pk: 10, reminder: 1, url: reel.absoluteString)], in: name)
        store([good], in: "Data-B.sqlite")
        #expect(links == ["todo-2": kept])
    }

    @Test func theReaderNeverChangesTheStore() throws {
        store([FixtureObject(pk: 10, reminder: 1, url: reel.absoluteString)])
        let before = try Data(contentsOf: file("Data-A.sqlite"))
        _ = links
        #expect(try Data(contentsOf: file("Data-A.sqlite")) == before)
        #expect(!FileManager.default.fileExists(atPath: file("Data-A.sqlite-wal").path))
    }

    @Test func theStandardFolderIsTheRemindersGroupContainerStores() {
        #expect(RemindersLinkReader.standard.folder.path.hasSuffix("group.com.apple.reminders/Container_v1/Stores"))
    }

    @Test func canReadAnExistingFolder() throws {
        try makeFolder(folder)
        #expect(RemindersLinkReader(folder: folder).canRead())
    }

    @Test func aMissingFolderIsNotAPermissionProblem() {
        let missing = folder.appendingPathComponent("nope", isDirectory: true)
        #expect(RemindersLinkReader(folder: missing).canRead())
    }

    @Test func aCleanReadIsCompleteAndReadable() {
        store([FixtureObject(pk: 10, reminder: 1, url: reel.absoluteString)])
        let read = RemindersLinkReader(folder: folder).read()
        #expect(read.readable)
        #expect(read.complete)
        #expect(read.links == ["todo-1": reel])
    }

    @Test func aLockedStoreMakesTheReadIncompleteAndKeepsTheOthers() throws {
        let second = try #require(URL(string: "https://b.example.com/x"))
        store([FixtureObject(pk: 10, reminder: 1, url: reel.absoluteString)], in: "Data-A.sqlite")
        store([FixtureObject(pk: 11, reminder: 2, url: "https://b.example.com/x")], in: "Data-B.sqlite")
        var db: OpaquePointer?
        defer { sqlite3_close(db) }
        try #require(sqlite3_open(file("Data-A.sqlite").path, &db) == SQLITE_OK)
        try #require(sqlite3_exec(db, "BEGIN EXCLUSIVE", nil, nil, nil) == SQLITE_OK)
        let read = RemindersLinkReader(folder: folder).read()
        sqlite3_exec(db, "ROLLBACK", nil, nil, nil)
        #expect(!read.complete)
        #expect(read.readable)
        #expect(read.links == ["todo-2": second])
    }

    @Test func cannotReadAFolderWithoutPermission() throws {
        try makeFolder(folder)
        defer { try? setPermissions(0o700, folder) }
        try setPermissions(0, folder)
        #expect(!RemindersLinkReader(folder: folder).canRead())
    }
}
