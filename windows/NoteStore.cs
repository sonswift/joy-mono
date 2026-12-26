using System.IO;
using System.Runtime.InteropServices;

namespace Joy;

// WinSQLite ships with Windows. Each call closes its connection before returning.
internal sealed class NoteStore
{
    private const string Library = "winsqlite3.dll";
    private const int Row = 100, Done = 101;
    private readonly string file;

    public NoteStore()
    {
        var folder = Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData);
        file = Path.GetFullPath(Environment.GetEnvironmentVariable("JOY_DB_PATH")
            ?? Path.Combine(folder, "Joy", "joy.db"));
        Directory.CreateDirectory(Path.GetDirectoryName(file)!);
        Query("CREATE TABLE IF NOT EXISTS notes (id INTEGER PRIMARY KEY, body TEXT NOT NULL)");
        Query("INSERT OR IGNORE INTO notes (id, body) VALUES (1, ?)", "Café, 8:30");
    }

    public string Read() => Query("SELECT body FROM notes WHERE id = 1")
        ?? throw new InvalidDataException("The reminder is missing.");

    public void Write(string body) =>
        Query("INSERT OR REPLACE INTO notes (id, body) VALUES (1, ?)", body);

    private string? Query(string sql, string? body = null)
    {
        var opened = sqlite3_open16(file, out var db);
        nint statement = 0;
        try
        {
            Check(opened);
            Check(sqlite3_prepare16_v2(db, sql, -1, out statement, 0));
            if (body != null)
                Check(sqlite3_bind_text16(statement, 1, body, body.Length * 2, -1));

            var code = sqlite3_step(statement);
            if (code == Done) return null;
            if (code != Row) throw Error();
            return Marshal.PtrToStringUni(sqlite3_column_text16(statement, 0));
        }
        finally
        {
            sqlite3_finalize(statement);
            sqlite3_close(db);
        }

        void Check(int code) { if (code != 0) throw Error(); }
        IOException Error() => new(Marshal.PtrToStringUni(sqlite3_errmsg16(db)) ?? "SQLite error.");
    }

    [DllImport(Library, CharSet = CharSet.Unicode, ExactSpelling = true, CallingConvention = CallingConvention.Cdecl)]
    private static extern int sqlite3_open16(string file, out nint db);
    [DllImport(Library, CharSet = CharSet.Unicode, ExactSpelling = true, CallingConvention = CallingConvention.Cdecl)]
    private static extern int sqlite3_prepare16_v2(nint db, string sql, int length, out nint statement, nint tail);
    [DllImport(Library, CharSet = CharSet.Unicode, ExactSpelling = true, CallingConvention = CallingConvention.Cdecl)]
    private static extern int sqlite3_bind_text16(nint statement, int index, string text, int length, nint cleanup);
    [DllImport(Library, CallingConvention = CallingConvention.Cdecl)]
    private static extern int sqlite3_step(nint statement);
    [DllImport(Library, CallingConvention = CallingConvention.Cdecl)]
    private static extern nint sqlite3_column_text16(nint statement, int index);
    [DllImport(Library, CallingConvention = CallingConvention.Cdecl)]
    private static extern nint sqlite3_errmsg16(nint db);
    [DllImport(Library, CallingConvention = CallingConvention.Cdecl)]
    private static extern int sqlite3_finalize(nint statement);
    [DllImport(Library, CallingConvention = CallingConvention.Cdecl)]
    private static extern int sqlite3_close(nint db);
}
