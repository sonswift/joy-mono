import AppKit

// Allow Tab to reach Save even when macOS keyboard navigation is off.
final class SaveButton: NSButton {
    override var acceptsFirstResponder: Bool { true }
}

@main
@MainActor
final class Joy: NSObject, NSApplicationDelegate, NSTextFieldDelegate {
    static func main() {
        let app = NSApplication.shared
        let joy = Joy()
        app.setActivationPolicy(.regular)
        app.appearance = NSAppearance(named: .darkAqua)
        app.delegate = joy
        withExtendedLifetime(joy) { app.run() }
    }

    private let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 584, height: 288),
                                  styleMask: [.titled, .closable, .miniaturizable],
                                  backing: .buffered, defer: false)
    private let editor = NSTextField()
    private let button = SaveButton(title: "Save", target: nil, action: nil)
    private let status = NSTextField(labelWithString: "")
    private var store: NoteStore!
    private var draft = ""
    private var saved = ""

    func applicationDidFinishLaunching(_ notification: Notification) {
        do {
            store = try NoteStore()
            saved = try store.read()
            draft = saved
        } catch {
            NSAlert(error: error).runModal()
            NSApp.terminate(nil)
            return
        }
        installMenu()
        layout()
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        window.makeFirstResponder(editor)
        editor.currentEditor()?.selectedRange = NSRange(location: draft.utf16.count, length: 0)
        trace("open")
    }

    func controlTextDidChange(_ notification: Notification) {
        draft = editor.stringValue
        status.stringValue = draft == saved ? "Saved" : "Unsaved changes"
        trace("edit")
    }

    @objc private func save(_ sender: Any?) {
        do {
            try store.save(draft)
            saved = draft
            status.stringValue = "Saved"
            trace("save")
        } catch {
            status.stringValue = "Couldn’t save"
            NSAlert(error: error).beginSheetModal(for: window)
        }
    }

    func control(_ control: NSControl, textView: NSTextView,
                 doCommandBy command: Selector) -> Bool {
        guard command == #selector(NSResponder.insertTab(_:)) else { return false }
        return window.makeFirstResponder(button)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true  // Discard any unsaved draft. Only Save updates SQLite.
    }

    private func layout() {
        window.title = "Joy"
        window.isReleasedWhenClosed = false
        window.isRestorable = false
        let view = window.contentView!
        let sun = NSImageView(frame: NSRect(x: 36, y: 234, width: 23, height: 23))
        sun.image = NSImage(systemSymbolName: "sun.max.fill", accessibilityDescription: nil)
        sun.symbolConfiguration = .init(pointSize: 19, weight: .semibold)
        sun.contentTintColor = .systemOrange
        view.addSubview(sun)

        let header = NSTextField(labelWithString: "LOCAL NOTE")
        header.font = .systemFont(ofSize: 12, weight: .semibold)
        header.textColor = .secondaryLabelColor
        header.frame = NSRect(x: 66, y: 237, width: 200, height: 17)
        view.addSubview(header)

        let label = NSTextField(labelWithString: "Reminder")
        label.font = .systemFont(ofSize: 28, weight: .bold)
        label.frame = NSRect(x: 34, y: 173, width: 500, height: 37)
        view.addSubview(label)

        editor.delegate = self
        editor.usesSingleLineMode = true
        editor.cell?.isScrollable = true
        editor.bezelStyle = .roundedBezel
        editor.controlSize = .large
        editor.font = .systemFont(ofSize: 25)
        editor.stringValue = draft
        editor.setAccessibilityLabel("Reminder")
        editor.frame = NSRect(x: 36, y: 109, width: 512, height: editor.intrinsicContentSize.height)
        view.addSubview(editor)

        status.font = .systemFont(ofSize: 15)
        status.textColor = .secondaryLabelColor
        status.stringValue = "Saved"
        status.frame = NSRect(x: 34, y: 42, width: 320, height: 21)
        view.addSubview(status)

        button.target = self
        button.action = #selector(save(_:))
        button.controlSize = .large
        button.keyEquivalent = "\r"
        button.frame = NSRect(x: 430, y: 29, width: 124, height: 46)
        view.addSubview(button)
        editor.nextKeyView = button
        button.nextKeyView = editor
    }

    private func installMenu() {
        let bar = NSMenu()
        func menu(_ title: String) -> NSMenu {
            let menu = NSMenu(title: title)
            bar.addItem(withTitle: title, action: nil, keyEquivalent: "").submenu = menu
            return menu
        }
        menu("Joy").addItem(withTitle: "Quit Joy", action: #selector(NSApp.terminate(_:)), keyEquivalent: "q")
        let file = menu("File")
        file.addItem(withTitle: "Save", action: #selector(save(_:)), keyEquivalent: "s").target = self
        file.addItem(withTitle: "Close", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w")
        let edit = menu("Edit")
        edit.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
        edit.addItem(withTitle: "Redo", action: Selector(("redo:")), keyEquivalent: "Z")
        edit.addItem(.separator())
        edit.addItem(withTitle: "Cut", action: #selector(NSText.cut(_:)), keyEquivalent: "x")
        edit.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
        edit.addItem(withTitle: "Paste", action: #selector(NSText.paste(_:)), keyEquivalent: "v")
        edit.addItem(withTitle: "Select All", action: #selector(NSText.selectAll(_:)), keyEquivalent: "a")
        NSApp.mainMenu = bar
    }

    // Optional diagnostics for the local teaching fixture only.
    private func trace(_ event: String) {
        guard let path = ProcessInfo.processInfo.environment["JOY_TRACE_PATH"] else { return }
        let record: [String: Any] = [
            "event": event, "time": Date().timeIntervalSince1970,
            "pid": ProcessInfo.processInfo.processIdentifier,
            "editor": editor.stringValue, "draft": draft, "database": store.url.path,
            "sqlite": (try? store.read()) ?? "<read failed>",
            "focus": editor.currentEditor() != nil ? "editor" :
                (window.firstResponder === button ? "button" : "other")
        ]
        let url = URL(fileURLWithPath: path)
        guard var data = try? JSONSerialization.data(withJSONObject: record, options: [.sortedKeys]) else { return }
        data.append(10)
        if !FileManager.default.fileExists(atPath: path) {
            FileManager.default.createFile(atPath: path, contents: nil)
        }
        guard let file = try? FileHandle(forWritingTo: url) else { return }
        defer { try? file.close() }
        do {
            try file.seekToEnd()
            try file.write(contentsOf: data)
        } catch { NSLog("Unable to append the Joy trace.") }
    }
}
