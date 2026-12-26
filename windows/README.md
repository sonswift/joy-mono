# Joy for Windows

Build on Windows 11 with the .NET 10 SDK. WPF provides the controls and Windows supplies SQLite through `winsqlite3.dll`. No NuGet packages or database service are required.

```powershell
dotnet build Joy.csproj -c Debug
.\bin\Debug\net10.0-windows\Joy.exe
```

Edit the reminder and press **Ctrl+S** or click **Save**. Closing discards unsaved changes. The default database is `%LOCALAPPDATA%\Joy\joy.db`.

## Run the focus experiment

Use a new test folder in PowerShell to keep the experiment separate from your own notes.

```powershell
$testDir = New-Item -ItemType Directory -Path (Join-Path $env:TEMP ([guid]::NewGuid()))
$env:JOY_DB_PATH = Join-Path $testDir.FullName 'joy.db'
$env:JOY_TRACE_PATH = Join-Path $testDir.FullName 'trace.jsonl'
.\bin\Debug\net10.0-windows\Joy.exe
```

Replace `8:30` with `9:00` and press **Ctrl+S** while the text field still has focus. Close and relaunch in the same shell. Compare the reopened text with the value of row 1 in SQLite. Run again with a fresh folder and use **Tab** before **Ctrl+S**.

The optional trace writes the full test note as plain text, including the editor, the WPF draft and the last value read from SQLite. Use only with sample text. Close the PowerShell session to clear these two environment variables.

## Focused shortcut regression

Run `dotnet run --project tests/Focus.csproj` on an interactive Windows desktop. The test edits the focused WPF text field, resolves the Ctrl+S binding, executes its routed command and checks the value loaded by a new window. It exits with status 1 if focus moved or the edit failed to survive. The test has a temporary database and leaves your normal note alone.

This checks the binding and command inside WPF. Use the manual experiment above to test keyboard delivery and a fresh application process.
