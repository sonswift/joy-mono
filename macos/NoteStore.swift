import Foundation
import SQLite3

/// The database contains the last explicit save. The UI owns the draft.
final class NoteStore {
    let url: URL
    private let db: OpaquePointer

    init() throws {
        if let path = ProcessInfo.processInfo.environment["JOY_DB_PATH"] {
            url = URL(fileURLWithPath: path)
        } else {
            url = try FileManager.default.url(for: .applicationSupportDirectory,
                                              in: .userDomainMask, appropriateFor: nil, create: true)
                .appendingPathComponent("Joy/joy.db")
        }
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                                withIntermediateDirectories: true)
        var handle: OpaquePointer?
        guard sqlite3_open(url.path, &handle) == SQLITE_OK, let handle else {
            let message = String(cString: sqlite3_errmsg(handle))
            sqlite3_close(handle)
            throw StoreError(message)
        }
        db = handle
        sqlite3_busy_timeout(db, 1000)
        let seed = """
            CREATE TABLE IF NOT EXISTS notes (id INTEGER PRIMARY KEY, body TEXT NOT NULL);
            INSERT OR IGNORE INTO notes (id, body) VALUES (1, 'Café, 8:30');
            """
        guard sqlite3_exec(db, seed, nil, nil, nil) == SQLITE_OK else { throw error }
    }

    deinit { sqlite3_close(db) }

    func read() throws -> String {
        let statement = try prepare("SELECT body FROM notes WHERE id = 1")
        defer { sqlite3_finalize(statement) }
        guard sqlite3_step(statement) == SQLITE_ROW,
              let bytes = sqlite3_column_text(statement, 0) else { throw error }
        let length = Int(sqlite3_column_bytes(statement, 0))
        return String(decoding: UnsafeBufferPointer(start: bytes, count: length), as: UTF8.self)
    }

    func save(_ body: String) throws {
        let statement = try prepare("UPDATE notes SET body = ? WHERE id = 1")
        defer { sqlite3_finalize(statement) }
        let copy = unsafeBitCast(-1, to: sqlite3_destructor_type.self)  // SQLITE_TRANSIENT
        guard sqlite3_bind_text(statement, 1, body, Int32(body.utf8.count), copy) == SQLITE_OK,
              sqlite3_step(statement) == SQLITE_DONE else { throw error }
        guard sqlite3_changes(db) == 1 else { throw StoreError("The reminder no longer exists.") }
    }

    private func prepare(_ sql: String) throws -> OpaquePointer {
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &statement, nil) == SQLITE_OK,
              let statement else { throw error }
        return statement
    }

    private var error: StoreError { StoreError(String(cString: sqlite3_errmsg(db))) }
}

private struct StoreError: LocalizedError {
    let errorDescription: String?
    init(_ message: String) { errorDescription = message }
}
