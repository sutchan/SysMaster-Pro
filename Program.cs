using System;
using System.Windows.Forms;
using System.Diagnostics;

namespace SysMasterPro
{
    /// <summary>
    /// 应用程序的主入口点
    /// </summary>
    internal static class Program
    {
        /// <summary>
        /// 应用程序的主入口点
        /// </summary>
        [STAThread]
        static void Main()
        {
            // 配置全局异常处理
            Application.SetUnhandledExceptionMode(UnhandledExceptionMode.CatchException);
            Application.ThreadException += new System.Threading.ThreadExceptionEventHandler(Application_ThreadException);
            AppDomain.CurrentDomain.UnhandledException += new UnhandledExceptionEventHandler(CurrentDomain_UnhandledException);

            // 检查是否以管理员身份运行
            if (!IsRunningAsAdministrator())
            {
                // 以管理员身份重启应用程序
                RestartAsAdministrator();
                return;
            }

            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            Application.Run(new MainForm());
        }

        /// <summary>
        /// 检查应用程序是否以管理员身份运行
        /// </summary>
        /// <returns>如果以管理员身份运行则返回true，否则返回false</returns>
        private static bool IsRunningAsAdministrator()
        {
            var identity = System.Security.Principal.WindowsIdentity.GetCurrent();
            var principal = new System.Security.Principal.WindowsPrincipal(identity);
            return principal.IsInRole(System.Security.Principal.WindowsBuiltInRole.Administrator);
        }

        /// <summary>
        /// 以管理员身份重启应用程序
        /// </summary>
        private static void RestartAsAdministrator()
        {
            try
            {
                ProcessStartInfo startInfo = new ProcessStartInfo();
                startInfo.UseShellExecute = true;
                startInfo.WorkingDirectory = Environment.CurrentDirectory;
                startInfo.FileName = Application.ExecutablePath;
                startInfo.Verb = "runas";

                Process.Start(startInfo);
                Application.Exit();
            }
            catch (Exception ex)
            {
                LogManager.LogError("无法以管理员身份重启应用程序: " + ex.Message);
                MessageBox.Show("某些功能可能需要管理员权限才能正常工作。\n错误: " + ex.Message,
                    "权限不足", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            }
        }

        /// <summary>
        /// 处理UI线程异常
        /// </summary>
        private static void Application_ThreadException(object sender, System.Threading.ThreadExceptionEventArgs e)
        {
            LogManager.LogError("UI线程异常: " + e.Exception.Message + Environment.NewLine + e.Exception.StackTrace);
            ShowErrorDialog("应用程序遇到错误", e.Exception.Message);
        }

        /// <summary>
        /// 处理非UI线程未捕获异常
        /// </summary>
        private static void CurrentDomain_UnhandledException(object sender, UnhandledExceptionEventArgs e)
        {
            Exception? ex = e.ExceptionObject as Exception;
            if (ex != null)
            {
                LogManager.LogError("未捕获的异常: " + ex.Message + Environment.NewLine + ex.StackTrace);
                ShowErrorDialog("应用程序遇到严重错误", ex.Message);
            }
        }

        /// <summary>
        /// 显示错误对话框
        /// </summary>
        private static void ShowErrorDialog(string title, string message)
        {
            try
            {
                MessageBox.Show("错误: " + message, title, MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
            catch
            {
                // 如果无法显示消息框，忽略错误
            }
        }
    }
}