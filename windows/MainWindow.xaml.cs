using System.IO;
using System.Text.Json;
using System.Windows;
using System.Windows.Input;

namespace Joy;

public partial class MainWindow : Window
{
    private readonly NoteStore store = new();
    private string persisted;
    public string Draft { get; set; }

    public MainWindow()
    {
        Draft = persisted = store.Read();
        InitializeComponent();
        DataContext = this;
        Editor.TextChanged += (_, _) => UpdateStatus();
        ContentRendered += (_, _) =>
        {
            Editor.Focus();
            Editor.CaretIndex = Editor.Text.Length;
            UpdateStatus();
            Trace("open");
        };
    }

    private void Save(object sender, ExecutedRoutedEventArgs e)
    {
        Trace("save");
        try
        {
            store.Write(Draft);
            persisted = store.Read();
            UpdateStatus();
            Trace("readback");
        }
        catch (Exception ex)
        {
            MessageBox.Show(this, ex.Message, "Could not save reminder", MessageBoxButton.OK, MessageBoxImage.Error);
        }
    }

    private void UpdateStatus() =>
        Status.Text = Editor.Text == persisted ? "Saved locally" : "Unsaved changes";

    // Optional diagnostics for the isolated test fixture only.
    private void Trace(string action)
    {
        if (Environment.GetEnvironmentVariable("JOY_TRACE_PATH") is not { Length: > 0 } path) return;
        var line = JsonSerializer.Serialize(new
        {
            utc = DateTime.UtcNow, pid = Environment.ProcessId, action,
            focus = (Keyboard.FocusedElement as FrameworkElement)?.Name,
            editor = Editor.Text, draft = Draft, sqlite = persisted
        });
        try { File.AppendAllText(path, line + Environment.NewLine); }
        catch (Exception ex) when (ex is IOException or UnauthorizedAccessException)
        {
            System.Diagnostics.Debug.WriteLine(ex.Message);
        }
    }
}
