// The database outlives the window. Draft changes never reach it until Save.
class NoteStore : Object {
    private Sqlite.Database db;

    public NoteStore () throws IOError {
        string? path = Environment.get_variable ("JOY_DB_PATH");
        if (path == null) {
            string dir = Path.build_filename (Environment.get_user_data_dir (), "joy");
            if (DirUtils.create_with_parents (dir, 0700) != 0)
                throw new IOError.FAILED ("Cannot create Joy’s data folder");
            path = Path.build_filename (dir, "joy.db");
        }
        if (Sqlite.Database.open (path, out db) != Sqlite.OK)
            throw new IOError.FAILED ("Cannot open joy.db");
        db.busy_timeout (1500);
        check (db.exec ("CREATE TABLE IF NOT EXISTS notes (" +
                        "id INTEGER PRIMARY KEY, body TEXT NOT NULL);" +
                        "INSERT INTO notes VALUES (1, 'Café, 8:30') " +
                        "ON CONFLICT(id) DO NOTHING;"));
    }

    private void check (int result, int expected = Sqlite.OK) throws IOError {
        if (result != expected)
            throw new IOError.FAILED ("%s", db.errmsg ());
    }

    public string read () throws IOError {
        Sqlite.Statement query;
        check (db.prepare_v2 ("SELECT body FROM notes WHERE id = 1", -1, out query));
        check (query.step (), Sqlite.ROW);
        return query.column_text (0);
    }

    public void write (string body) throws IOError {
        Sqlite.Statement update;
        check (db.prepare_v2 ("UPDATE notes SET body = ? WHERE id = 1", -1, out update));
        check (update.bind_text (1, body));
        check (update.step (), Sqlite.DONE);
        if (db.changes () != 1)
            throw new IOError.FAILED ("The reminder no longer exists");
    }
}
