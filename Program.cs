/////////////////////////////////////////////////////////////////////////////
// 版权所有 (C) 2025 SysMasterPro 开发团队
// 文件名称：Program.cs
// 文件功能：应用程序入口点及全局异常处理
// 创建日期：2025-01-15
// 最后修改：2025-09-29
/////////////////////////////////////////////////////////////////////////////
using System;
using System.Diagnostics;
using System.Reflection;
using System.Security.Principal;
using System.Windows.Forms;
using System.IO;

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
            // 添加全局异常处理
            AppDomain.CurrentDomain.UnhandledException += CurrentDomain_UnhandledException;
            Application.ThreadException += Application_ThreadException;

            try
            {
                // 初始化日志系统
                Utils.LogManager.Initialize();
                Utils.LogManager.LogInfo("应用程序启动");

                // 检查管理员权限
                if (!IsAdmin())
                {
                    Utils.LogManager.LogInfo("当前无管理员权限，尝试以管理员身份重启");
                    RestartElevated();
                    return;
                }

                ApplicationConfiguration.Initialize();
                Application.EnableVisualStyles();
                Application.SetCompatibleTextRenderingDefault(false);

                // 创建并运行主窗口
                Application.Run(new MainForm());
            }
            catch (Exception ex)
            {
                // 捕获所有启动时的异常
                string errorMsg = "应用程序启动失败: " + ex.Message + Environment.NewLine + ex.StackTrace;
                LogError(errorMsg);
                
                // 显示错误信息
                MessageBox.Show(
                    errorMsg,
                    "应用程序错误",
                    MessageBoxButtons.OK,
                    MessageBoxIcon.Error
                );
            }
        }

        private static void LogError(string errorMsg)
        {
            try
            {
                // 简化的日志记录
                string logFilePath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "test_app_log.txt");
                using (StreamWriter sw = new StreamWriter(logFilePath, true))
                {
                    sw.WriteLine(DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + " - " + errorMsg);
                }
            }
            catch { }
        }

        private static void CurrentDomain_UnhandledException(object sender, UnhandledExceptionEventArgs e)
        {
            try
            {
                Exception? ex = e.ExceptionObject as Exception;
                string errorMsg = ex is null 
                    ? "未处理的异常: 未知错误" 
                    : string.Concat("未处理的异常: ", (ex.Message ?? "未知错误消息"), Environment.NewLine, (ex.StackTrace ?? "无堆栈跟踪"));
                LogError(errorMsg);
                
                // 检查应用程序是否即将终止
                if (e.IsTerminating)
                {
                    errorMsg += Environment.NewLine + Environment.NewLine + "应用程序即将终止。";
                }
                
                // 如果应用程序已经启动了主窗口，显示错误对话框
                if (Application.OpenForms.Count > 0)
                {
                    try
                    {
                        // 在UI线程上显示错误对话框
                        Application.OpenForms[0].Invoke(new Action(() =>
                        {
                            MessageBox.Show(
                                errorMsg,
                                "未处理的异常",
                                MessageBoxButtons.OK,
                                MessageBoxIcon.Error
                            );
                        }));
                    }
                    catch { }
                }
                else
                {
                    // 如果主窗口尚未创建，直接显示错误对话框
                    MessageBox.Show(
                        errorMsg,
                        "未处理的异常",
                        MessageBoxButtons.OK,
                        MessageBoxIcon.Error
                    );
                }
            }
            catch (Exception ex)
            {
                // 防止异常处理代码本身出错
                Console.WriteLine("未处理异常的处理程序出错: " + ex.Message);
            }
        }

        private static void Application_ThreadException(object sender, System.Threading.ThreadExceptionEventArgs e)
        {
            try
            {
                string errorMsg = "线程异常: " + e.Exception.Message + Environment.NewLine + e.Exception.StackTrace;
                LogError(errorMsg);
                
                // 如果应用程序已经启动了主窗口，显示错误对话框
                if (Application.OpenForms.Count > 0)
                {
                    // 在UI线程上显示错误对话框
                    Application.OpenForms[0].Invoke(new Action(() =>
                    {
                        MessageBox.Show(
                            errorMsg,
                            "线程异常",
                            MessageBoxButtons.OK,
                            MessageBoxIcon.Error
                        );
                    }));
                }
                else
                {
                    // 如果主窗口尚未创建，直接显示错误对话框
                    MessageBox.Show(
                        errorMsg,
                        "线程异常",
                        MessageBoxButtons.OK,
                        MessageBoxIcon.Error
                    );
                }
            }
            catch (Exception ex)
            {
                // 防止异常处理代码本身出错
                Console.WriteLine("异常处理程序出错: " + ex.Message);
            }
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
                LogError("Failed to restart with elevated privileges: " + ex.ToString());
                MessageBox.Show($"无法以管理员权限启动程序：{ex.Message}\n\n本程序需要管理员权限才能正常运行。",
                    "权限错误", MessageBoxButtons.OK, MessageBoxIcon.Error);
                Environment.Exit(1);
            }
        }
    }
}