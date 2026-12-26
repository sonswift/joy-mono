# What Save means

Joy edits a single line of local text. The initial value is **Café, 8:30**. Change just the time, so the field reads **Café, 9:00**. The accented character must survive every step.

## Contract

1. A new database contains row 1 from [the fixture](../fixtures/note.sql). Reopening never reseeds an existing row.
2. Typing changes the draft in memory. The row stays unchanged until the user saves.
3. Save persists the current text, including the last keystroke, even when the editor has focus.
4. Closing without Save discards all edits since the last save.
5. After a fresh launch on the same database, the editor and SQLite must agree.

## Manual regression test

Use a fresh directory and a fresh `JOY_DB_PATH` for **each** row. Use the same path again for the relaunch. On macOS use ⌘S. On Windows and Ubuntu use Ctrl+S. Type into the real editor. Change 8:30 to 9:00 without clicking elsewhere.

| Action after typing | Row on disk | Text on relaunch |
| --- | --- | --- |
| Press the shortcut with focus still in the field | Café, 9:00 | Café, 9:00 |
| Press Tab, verify focus moved to Save, then press the shortcut | Café, 9:00 | Café, 9:00 |
| Click the Save button | Café, 9:00 | Café, 9:00 |
| Close the window without saving | Café, 8:30 | Café, 8:30 |

Quit the app before reading the fixture. In TablePlus, open the guest’s SQLite file and run the following query.

```sql
SELECT body FROM notes WHERE id = 1;
```

Record the OS, source revision, focused control at Save, editor text, draft, stored value and text after relaunch. For the focused shortcut, repeat with three fresh databases. Reject a Tab control if focus never moved. Use the optional trace only with sample text. It records your entire note locally.
