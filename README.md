# Joy · One Mac, three native apps

A tiny desktop reminder for a VMPal walkthrough. Each project owns its editor, shortcuts and SQLite code. The only shared inputs are [a behavior spec](spec/save.md) and [one seed row](fixtures/note.sql). The apps initialize new databases themselves.

| Guest | Native target | Build and run | Save |
| --- | --- | --- | --- |
| macOS | Swift · AppKit | [macos](macos/README.md) | ⌘S |
| Windows 11 | C# · WPF | [windows](windows/README.md) | Ctrl+S |
| Ubuntu | Vala · GTK 4 | [linux](linux/README.md) | Ctrl+S |

## Run the experiment

1. Unpack the same source archive into a local directory on each guest. Follow that platform’s build instructions. Use a new temporary folder for each database and set `JOY_DB_PATH` to an absolute file path inside it.
2. Change **Café, 8:30** to **Café, 9:00**. Keep the cursor in the field and save with the keyboard. Quit. Relaunch using the same path and compare the text with row 1 of `notes`.
3. Try again with a new file and Tab out before saving. Does the result differ? Try the other checks in the spec.
4. Give the three observations to the agent responsible for the platform that failed. Compare the editor, draft and saved value to locate the first mismatch.

The tutorial ships two snapshots. **B** has an intentional Windows defect for diagnosis. **F** includes the repair. Only use sample text. Closing Joy without saving discards the current edit. The optional `JOY_TRACE_PATH` logs plaintext values and is off by default.

To read the commit ID embedded in either Git archive, use `unzip -z joy-mono-B.zip` or `unzip -z joy-mono-F.zip` where available.
