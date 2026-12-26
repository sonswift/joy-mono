# Joy on Ubuntu

A native GTK 4 window for one local reminder. Install the dependencies on Ubuntu 24.04 or later, then build and run from this directory.

```sh
sudo apt install build-essential meson valac libgtk-4-dev libsqlite3-dev sqlite3
meson setup build && meson compile -C build
./build/joy
```

The editor starts focused. Use **Ctrl+S** or click **Save**. Pressing **Tab** moves focus to Save. Closing the window discards edits since the last save.

Joy stores row 1 in `$XDG_DATA_HOME/joy/joy.db`, normally `~/.local/share/joy/joy.db`. This is the only row Joy reads and updates. A new database starts with *Café, 8:30*.

## Try it in an isolated directory

```sh
lab=$(mktemp -d)
export JOY_DB_PATH="$lab/joy.db"
./build/joy
sqlite3 "$JOY_DB_PATH" 'SELECT body FROM notes WHERE id = 1;'
```

Run `./build/joy` again in the same shell to check the reopened value. Use another temporary directory to reset the fixture.

For a test fixture only, set `JOY_TRACE_PATH="$lab/trace.tsv"` in the environment before launching Joy. The optional log records the event, focus, editor text, draft and SQLite value on opening and around each save. It contains the actual text in plain sight. Leave this variable unset for private notes.
