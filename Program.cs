using System;
using System.Diagnostics;
using System.Reflection;
using System.Security.Principal;
using System.Windows.Forms;

namespace SysMasterPro
{
    internal static class Program
    {
        /// <summary>
        /// 应用程序的主入口点。
        /// </summary>
        [STAThread]
        static void Main()
        {
            // 检查是否以管理员运行，否则重新启动
            if (!IsAdmin())
            {
                RestartElevated();
                return;
            }

            ApplicationConfiguration.Initialize();
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            Application.Run(new MainForm());
        }

        /// <summary>
        /// 检查当前进程是否以管理员权限运行
        /// </summary>
        static bool IsAdmin()
        {
            return new WindowsPrincipal(WindowsIdentity.GetCurrent())
                .IsInRole(WindowsBuiltInRole.Administrator);
        }

        /// <summary>
        /// 以管理员权限重新启动应用程序
        /// </summary>
        static void RestartElevated()
        {
            try
            {
                var startInfo = new ProcessStartInfo(Assembly.GetEntryAssembly()!.Location)
                {
                    UseShellExecute = true,
                    Verb = "runas"
                };
                Process.Start(startInfo);
                Environment.Exit(0);
            }
            catch (Exception ex)
            {
                MessageBox.Show($"无法以管理员权限启动程序：{ex.Message}\n\n本程序需要管理员权限才能正常运行。",
                    "权限错误", MessageBoxButtons.OK, MessageBoxIcon.Error);
                Environment.Exit(1);
            }
        }
    }
}