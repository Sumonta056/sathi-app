import Foundation
import SQLite3

struct FixtureObject {
    var pk: Int
    var reminder: Int
    var column = "ZREMINDER2"
    var uti = "public.url"
    var url: String?
    var deletion: Int? = 0
}

enum RemindersFixture {
    static let columns = ["ZREMINDER", "ZREMINDER1", "ZREMINDER2", "ZREMINDER3"]

    static func make(
        _ file: URL,
        reminders: [(Int, String)],
        objects: [FixtureObject],
        objectTable: Bool = true
    ) {
        var db: OpaquePointer?
        guard sqlite3_open(file.path, &db) == SQLITE_OK else { return }
        defer { sqlite3_close(db) }
        var sql = ["CREATE TABLE ZREMCDREMINDER (Z_PK INTEGER PRIMARY KEY, ZCKIDENTIFIER VARCHAR);"]
        sql += reminders.map { "INSERT INTO ZREMCDREMINDER (Z_PK, ZCKIDENTIFIER) VALUES (\($0.0), '\($0.1)');" }
        if objectTable {
            let fks = columns.map { "\($0) INTEGER" }.joined(separator: ", ")
            sql.append("CREATE TABLE ZREMCDOBJECT (Z_PK INTEGER PRIMARY KEY, ZUTI VARCHAR, ZURL VARCHAR, ZMARKEDFORDELETION INTEGER, \(fks));")
            sql += objects.map(insert)
        }
        sqlite3_exec(db, sql.joined(separator: "\n"), nil, nil, nil)
    }

    private static func insert(_ o: FixtureObject) -> String {
        let url = o.url.map { "'\($0)'" } ?? "NULL"
        let deletion = o.deletion.map(String.init) ?? "NULL"
        return "INSERT INTO ZREMCDOBJECT (Z_PK, ZUTI, ZURL, ZMARKEDFORDELETION, \(o.column)) "
            + "VALUES (\(o.pk), '\(o.uti)', \(url), \(deletion), \(o.reminder));"
    }
}
