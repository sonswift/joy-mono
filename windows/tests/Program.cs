using System.IO;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using Joy;

internal static class Program
{
    [STAThread]
    private static int Main()
    {
        var folder = Directory.CreateTempSubdirectory("joy-test-");
        Environment.SetEnvironmentVariable("JOY_DB_PATH", Path.Combine(folder.FullName, "joy.db"));
        Environment.SetEnvironmentVariable("JOY_TRACE_PATH", null);
        try
        {
            var app = new Application { ShutdownMode = ShutdownMode.OnExplicitShutdown };
            var window = new MainWindow();
            window.ContentRendered += (_, _) =>
            {
                var editor = (TextBox)window.FindName("Editor");
                editor.Focus();
                editor.SelectAll();
                editor.SelectedText = "Café, 9:00";
                var shortcut = window.InputBindings.OfType<KeyBinding>()
                    .Single(b => b.Key == Key.S && b.Modifiers == ModifierKeys.Control);

                // Execute the actual Ctrl+S command without tabbing or clicking.
                bool focused = editor.IsKeyboardFocused;
                ((RoutedCommand)shortcut.Command).Execute(null, editor);
                bool valid = focused && editor.IsKeyboardFocused;
                window.Close();

                var reopened = new MainWindow();
                valid &= reopened.Draft == "Café, 9:00";
                Console.WriteLine($"Editor focused = {focused}, reopened = {reopened.Draft}");
                reopened.Close();
                app.Shutdown(valid ? 0 : 1);
            };
            return app.Run(window);
        }
        finally
        {
            folder.Delete(recursive: true);
        }
    }
}
