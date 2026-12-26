using System.Windows;

namespace Joy;

public partial class App : Application
{
    protected override void OnStartup(StartupEventArgs e)
    {
        base.OnStartup(e);
        try
        {
            new MainWindow().Show();
        }
        catch (Exception ex)
        {
            MessageBox.Show(ex.Message, "Could not open Joy", MessageBoxButton.OK, MessageBoxImage.Error);
            Shutdown(1);
        }
    }
}
