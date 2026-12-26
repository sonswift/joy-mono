# Give each native build its own desktop

This is the workflow I use with [VMPal](https://vmpal.com/blog/give-your-ai-agent-a-whole-computer) and a coding agent on the Mac. One agent coordinates the work. The other agents each get one VM, one project and the same test.

## Prepare the guests

Start with a stopped template for each OS you want to test. Install VMPal Tools and the [native build tools](../README.md) in each template. Use test accounts and disposable databases. No database server is required.

A trusted coordinator can use the library MCP connection to clone the templates. Give each worker a per-VM MCP connection if you want VMPal to restrict it to that guest. A VM name in a prompt alone cannot enforce that boundary.

```text
Use VMPal MCP to list the templates I supplied. Verify each source
is stopped before cloning it. Create Joy-mac, Joy-win and Joy-linux
only if the corresponding guest does not already exist. Report each
new VM ID and give one guest to each agent. Do not reuse a machine
with an unknown owner. Keep host folders and clipboard sharing off.
Start only the assigned guests when capacity allows. Check that
VMPal Tools is ready before running a build.
```

From the repository root, export a reproducible snapshot for each run.

```sh
git archive --format=zip -o ../joy-mono-B.zip joy-B
git archive --format=zip -o ../joy-mono-F.zip joy-F
shasum -a 256 ../joy-mono-B.zip ../joy-mono-F.zip
```

Send the same archive to each guest with `vmpal_send_files`. Compare each guest's SHA-256 with the host value. Unpack B and F into separate directories. If a guest has to wait, keep the same archives for its turn.

## Reproduce before editing

Assign one of `macos/`, `windows/` or `linux/` to each worker. Begin with B.

```text
Work only in your assigned VM. Read spec/save.md and your project
README. Build the app locally. Start with a fresh database and change
Café, 8:30 to Café, 9:00. Keep focus in the editor, use the Save
shortcut and quit. Check the row with a second SQLite reader.
Relaunch Joy against the same file and read the field.

Repeat in a fresh database after pressing Tab. Verify that focus
moved. Record the field, draft and SQLite values at Save and on
relaunch. Report the first mismatch, the source location and
any blocked steps. Leave the code unchanged.
```

For the screenshots, use dark mode, a clean desktop and a hidden Dock or taskbar. Keep unrelated apps and identifiers out of the recording. Compare original captures before lining up clips.

## Compare behavior and retest

The same rule can have a different implementation in each toolkit. Compare the order of events across guests before changing a single project.

```text
Use the working guest as a reference. Find where the failing app
first diverges. Propose the smallest native change that keeps the
draft current while leaving database writes on Save. Add a regression
test that fails before the change and passes after it.
```

To test the supplied solution, give each agent F and the [same matrix](../spec/save.md). Repeat the focused shortcut three times. Check Tab then Save, clicking Save and closing without saving once each. Use a fresh database for each trial. Keep blocked runs separate from passes. Close the apps and shut down the assigned guests once the evidence is saved.
