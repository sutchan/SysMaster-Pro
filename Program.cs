using System;
using System.Windows.Forms;
using System.Diagnostics;
using SysMasterPro.Modules;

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

            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            Application.Run(new MainForm());
        }

        /// <summary>
        /// 处理UI线程异常
        /// </summary>
        private static void Application_ThreadException(object sender, System.Threading.ThreadExceptionEventArgs e)
        {
            Modules.LogManager.LogError("UI线程异常: " + e.Exception.Message + Environment.NewLine + e.Exception.StackTrace, "Program");
            ShowExceptionMessageBox("UI线程异常", e.Exception);
        }

        /// <summary>
        /// 处理未捕获的异常
        /// </summary>
        private static void CurrentDomain_UnhandledException(object sender, UnhandledExceptionEventArgs e)
        {
            Exception ex = e.ExceptionObject as Exception;
            Modules.LogManager.LogError("未捕获的异常: " + (ex?.Message ?? "未知异常") + Environment.NewLine + ex?.StackTrace, "Program");
            ShowExceptionMessageBox("未捕获的异常", ex);
        }

        /// <summary>
        /// 显示异常消息框
        /// </summary>
        private static void ShowExceptionMessageBox(string title, Exception ex)
        {
            if (ex != null)
            {
                string message = "错误: " + ex.Message + Environment.NewLine + "堆栈跟踪: " + ex.StackTrace;
                MessageBox.Show(message, title, MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        }
    }
}