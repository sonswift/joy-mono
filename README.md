# Joy · One Mac, three native apps

Joy is a one-line reminder app with three native implementations. I built it to answer a question you can test in a minute. **Why would pressing Tab before Save make a lost edit come back?**

![The same Café reminder in three native editors, built with AppKit on macOS, WPF on Windows and GTK 4 on Ubuntu](docs/joy.png)

Each project owns its UI, keyboard handling and SQLite code. They share a [Save contract](spec/save.md) and a [seed row](fixtures/note.sql). You can run a single project locally or give each coding agent its own desktop through [VMPal MCP](docs/agents.md).

| Platform | Native toolkit | Build instructions | Save |
| --- | --- | --- | --- |
| macOS 13+ | Swift and AppKit | [Xcode or Command Line Tools](macos/README.md) | ⌘S |
| Windows 11 | C# and WPF | [.NET 10 SDK](windows/README.md) | Ctrl+S |
| Ubuntu 24.04+ | Vala and GTK 4 | [Meson and Vala](linux/README.md) | Ctrl+S |

## Try the experiment

The default branch contains the fix. [`joy-B`](https://github.com/sonswift/joy-mono/tree/joy-B) contains the deliberate Windows bug. [`joy-F`](https://github.com/sonswift/joy-mono/tree/joy-F) pins the corrected code and its regression test.

```sh
git clone https://github.com/sonswift/joy-mono.git
cd joy-mono
git worktree add --detach ../joy-before joy-B
git worktree add --detach ../joy-after joy-F
```

The two worktrees keep the build files separate and leave `joy-mono` on `main`. Start in `joy-before` on Windows, then repeat in `joy-after` and compare with another OS.

1. Build the project in the matching OS. Follow the isolation instructions in its guide to set a fresh `JOY_DB_PATH` **before launching**. Both revisions otherwise use the same default database.
2. Change **Café, 8:30** to **Café, 9:00**. Keep the cursor in the field and use the Save shortcut. Quit and reopen from the same shell using the same database.
3. Repeat with a fresh database. This time press **Tab** to move focus to Save, then use the same shortcut.
4. Compare the reopened text and the stored value. Open the SQLite file in TablePlus or another SQLite client and run the query below.

```sql
SELECT body FROM notes WHERE id = 1;
```

A successful save brings back **Café, 9:00**. Closing without saving should leave **Café, 8:30**. Use sample data only. The optional `JOY_TRACE_PATH` log records the complete note in plain text.

<details>
<summary>What changed on Windows?</summary>

In `joy-B`, the field displayed 9:00 but the Save command still received 8:30. Tabbing out updated the WPF binding. The [binding change](https://github.com/sonswift/joy-mono/compare/joy-B...joy-F) keeps the draft current as you type. Only Save updates the row.

```sh
git diff joy-B joy-F -- windows/MainWindow.xaml
```

I ran the Windows and Ubuntu builds in parallel, then tested the same revisions on macOS. Each cell shows the time Joy displayed after restarting with the same SQLite file.

| Test | macOS | Windows | Ubuntu |
| --- | --- | --- | --- |
| B · Save in the editor | 9:00 (3/3) | **8:30 (3/3)** | 9:00 (3/3) |
| B · Tab, then Save | 9:00 | 9:00 | 9:00 |
| F · Save in the editor | 9:00 (3/3) | 9:00 (3/3) | 9:00 (3/3) |
| F · Tab, then Save | 9:00 | 9:00 | 9:00 |
| F · Click Save | 9:00 | 9:00 | 9:00 |
| F · Close unsaved | 8:30 | 8:30 | 8:30 |

</details>

## Check the fix

On an interactive Windows desktop, run this from `joy-mono/windows` with the .NET 10 SDK installed.

```powershell
dotnet run --project tests/Focus.csproj
```

The [test](windows/tests/Program.cs) edits the focused text field, invokes the command bound to Ctrl+S, then opens a new window on the same temporary database. Exit code 0 means the field retained focus through Save and the new window loaded 9:00. The [manual checks](spec/save.md) also cover real key presses, a full restart and discarding an edit.

## License

[MIT License](LICENSE) © 2026 Son Thai.
