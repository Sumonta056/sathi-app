import Foundation
import SathiCore
import SQLite3

struct RemindersLinkRead: Equatable, Sendable {
    let readable: Bool
    let complete: Bool
    let links: [String: URL]
}

struct RemindersLinkReader: Sendable {
    let folder: URL

    static var standard: RemindersLinkReader {
        let home = FileManager.default.homeDirectoryForCurrentUser
        return RemindersLinkReader(folder: home.appendingPathComponent("Library/Group Containers/group.com.apple.reminders/Container_v1/Stores"))
    }

    func canRead() -> Bool { read().readable }

    func links() -> [String: URL] { read().links }

    func read() -> RemindersLinkRead {
        let files: [URL]
        do {
            files = try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
        } catch {
            return RemindersLinkRead(readable: !Self.isPermission(error), complete: true, links: [:])
        }
        let stores = files.filter { $0.pathExtension == "sqlite" }.sorted { $0.lastPathComponent < $1.lastPathComponent }
        var links: [String: URL] = [:]
        var complete = true
        for file in stores {
            let store = Self.read(file)
            complete = complete && store.complete
            for (id, url) in store.links where links[id] == nil {
                links[id] = url
            }
        }
        return RemindersLinkRead(readable: true, complete: complete, links: links)
    }

    private static func isPermission(_ error: Error) -> Bool {
        let ns = error as NSError
        guard let posix = ns.userInfo[NSUnderlyingErrorKey] as? NSError, posix.domain == NSPOSIXErrorDomain else { return false }
        return posix.code == Int(EPERM) || posix.code == Int(EACCES)
    }

    private static func read(_ file: URL) -> (complete: Bool, links: [String: URL]) {
        var db: OpaquePointer?
        defer { sqlite3_close(db) }
        guard sqlite3_open_v2(file.path, &db, SQLITE_OPEN_READONLY, nil) == SQLITE_OK, let db else { return (true, [:]) }
        sqlite3_busy_timeout(db, Timing.remindersBusyWaitMilliseconds)
        guard let info = rows(db, "PRAGMA table_info(ZREMCDOBJECT)") else { return (false, [:]) }
        let columns = info.map(\.1).filter(isReminderColumn)
        guard !columns.isEmpty else { return (true, [:]) }
        let joins = columns.map { "o.\($0) = r.Z_PK" }.joined(separator: " OR ")
        let sql = """
        SELECT r.ZCKIDENTIFIER, o.ZURL FROM ZREMCDOBJECT o JOIN ZREMCDREMINDER r ON (\(joins)) \
        WHERE o.ZUTI = 'public.url' AND IFNULL(o.ZMARKEDFORDELETION, 0) = 0 ORDER BY o.Z_PK
        """
        guard let found = rows(db, sql) else { return (false, [:]) }
        var out: [String: URL] = [:]
        for (id, text) in found where !id.isEmpty && out[id] == nil {
            if let url = TodoPreview.webLink(URL(string: text)) { out[id] = url }
        }
        return (true, out)
    }

    private static func isReminderColumn(_ name: String) -> Bool {
        guard name.hasPrefix("ZREMINDER") else { return false }
        return name.dropFirst("ZREMINDER".count).allSatisfy { $0.isASCII && $0.isNumber }
    }

    private static func rows(_ db: OpaquePointer, _ sql: String) -> [(String, String)]? {
        var stmt: OpaquePointer?
        defer { sqlite3_finalize(stmt) }
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK, let stmt else { return nil }
        var out: [(String, String)] = []
        while true {
            let rc = sqlite3_step(stmt)
            if rc == SQLITE_DONE { return out }
            guard rc == SQLITE_ROW else { return nil }
            out.append((text(stmt, 0), text(stmt, 1)))
        }
    }

    private static func text(_ stmt: OpaquePointer, _ column: Int32) -> String {
        sqlite3_column_text(stmt, column).map { String(cString: $0) } ?? ""
    }
}
