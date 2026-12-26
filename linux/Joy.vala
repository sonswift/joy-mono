class JoyWindow : Gtk.ApplicationWindow {
    private NoteStore store;
    private Gtk.Entry editor = new Gtk.Entry ();
    private Gtk.Label status = new Gtk.Label (null);
    private string draft;
    private string saved;

    public JoyWindow (Gtk.Application app) throws IOError {
        Object (application: app, title: "Joy", default_width: 600, default_height: 350);
        store = new NoteStore ();
        saved = draft = store.read ();

        var action = new SimpleAction ("save", null);
        action.activate.connect (save);
        add_action (action);
        app.set_accels_for_action ("win.save", { "<Control>s" });

        var button = new Gtk.Button.with_label ("Save");
        button.action_name = "win.save";
        button.add_css_class ("suggested-action");
        button.add_css_class ("joy-save");
        var header = new Gtk.HeaderBar ();
        header.pack_end (button);
        set_titlebar (header);

        var box = new Gtk.Box (Gtk.Orientation.VERTICAL, 14);
        box.valign = Gtk.Align.CENTER;
        box.margin_top = box.margin_bottom = 30;
        box.margin_start = box.margin_end = 40;

        var label = new Gtk.Label ("Reminder");
        label.xalign = 0;
        label.add_css_class ("heading");
        label.mnemonic_widget = editor;
        var heading = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 8);
        var bell = new Gtk.Image.from_icon_name ("alarm-symbolic");
        bell.pixel_size = 20;
        bell.add_css_class ("joy-bell");
        heading.append (bell);
        heading.append (label);
        box.append (heading);

        editor.text = draft;
        editor.add_css_class ("joy-note");
        editor.changed.connect (() => {
            draft = editor.text;
            show_status ();
        });
        box.append (editor);

        // Tab from the editor reaches Save before any window controls.
        var keys = new Gtk.EventControllerKey ();
        keys.key_pressed.connect ((key, code, state) => {
            if (key == Gdk.Key.Tab && (state & Gtk.accelerator_get_default_mod_mask ()) == 0)
                return button.grab_focus ();
            return false;
        });
        editor.add_controller (keys);

        var footer = new Gtk.Box (Gtk.Orientation.HORIZONTAL, 8);
        footer.opacity = 0.83;
        status.xalign = 0;
        status.hexpand = true;
        footer.append (status);
        footer.append (new Gtk.ShortcutLabel ("<Control>s"));
        box.append (footer);
        show_status ();

        var css = new Gtk.CssProvider ();
        css.load_from_string ("""
            entry.joy-note { font-size: 24pt; padding: 14px; border-radius: 10px; }
            .joy-bell { color: #ed7846; }
            button.joy-save {
                background: #ff905c; color: #26130a; font-weight: bold;
                padding: 4px 22px; border-radius: 8px; text-shadow: none;
            }
            button.joy-save:hover { background: #ffa779; }
            button.joy-save:active { background: #e87a4b; }
            button.joy-save:focus-visible { outline: 2px solid currentColor; outline-offset: -4px; }
        """);
        Gtk.StyleContext.add_provider_for_display (get_display (), css,
                                                  Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION);
        child = box;
        editor.grab_focus ();
        editor.select_region (0, -1);
        trace ("open");
    }

    private void show_status () {
        status.label = draft == saved ? "Saved locally" : "Unsaved changes";
    }

    private void save () {
        trace ("before");
        try {
            store.write (draft);
            saved = draft;
            show_status ();
            trace ("after");
        } catch (IOError error) {
            status.label = "Save failed. Try again.";
            warning ("%s", error.message);
        }
    }

    // Optional lab trace. Leave JOY_TRACE_PATH unset for ordinary use.
    private void trace (string event) {
        string? path = Environment.get_variable ("JOY_TRACE_PATH");
        if (path == null) return;
        var file = FileStream.open (path, "a");
        if (file == null) return;
        var focus = get_focus ();
        string control = (focus != null && (focus == editor || focus.is_ancestor (editor)))
                         ? "editor" : ((focus is Gtk.Button) ? "button" : "other");
        try {
            file.printf ("%s\t%s\t%s\t%s\t%s\n", event, control, editor.text, draft, store.read ());
        } catch (IOError error) {
            warning ("%s", error.message);
        }
    }
}

int main (string[] args) {
    var app = new Gtk.Application ("org.example.Joy", ApplicationFlags.NON_UNIQUE);
    int result = 0;
    app.activate.connect (() => {
        try {
            var window = new JoyWindow (app);
            window.present ();
        } catch (IOError error) {
            stderr.printf ("Could not open Joy: %s\n", error.message);
            result = 1;
        }
    });
    int code = app.run (args);
    return code != 0 ? code : result;
}
