# Joy for macOS

A single reminder, built with Swift, AppKit and the system SQLite library. Use macOS 13 or later with a recent version of Xcode or its Command Line Tools. Run the following commands in `macos/`.

## Build and open

```sh
./build.sh
open build/Joy.app
```

With full Xcode, open `Joy.xcodeproj` and press ⌘R. The equivalent command-line build is

```sh
xcodebuild -project Joy.xcodeproj -scheme Joy -configuration Debug -derivedDataPath .build build
open .build/Build/Products/Debug/Joy.app
```

## Try the focused Save

1. Launch Joy. A new database starts with **Café, 8:30**.
2. Change the time to **9:00** and press **⌘S** with the cursor still in the field.
3. Quit with **⌘Q** and relaunch. The reminder should read **Café, 9:00**.
4. Repeat with **Tab** before **⌘S**, or click **Save**. Quitting or closing without saving discards the draft immediately.

In [Joy.swift](Joy.swift), `controlTextDidChange(_:)` updates the draft on each edit. The menu and button both call `save(_:)`. [NoteStore.swift](NoteStore.swift) binds the text as a parameter and commits a single SQLite update. The default file is `~/Library/Application Support/Joy/joy.db`.

## Isolate a run

With Joy closed, use a new folder to keep the test separate from the default database. Optional tracing writes the reminder text in plain text, so use it only with example data.

```sh
run="$(mktemp -d)"
export JOY_DB_PATH="$run/joy.db" JOY_TRACE_PATH="$run/trace.jsonl"
./build/Joy.app/Contents/MacOS/Joy
sqlite3 -readonly "$JOY_DB_PATH" 'SELECT body FROM notes WHERE id = 1;'
cat "$JOY_TRACE_PATH"
```

Launch that same executable from the same shell to reopen this test database. To run another independent case, repeat the block with a new temporary directory.
