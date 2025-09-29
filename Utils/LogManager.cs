/////////////////////////////////////////////////////////////////////////////
// 版权所有 (C) 2025 SysMasterPro 开发团队
// 文件名称：LogManager.cs
// 文件功能：日志管理工具，负责应用程序的日志记录功能
// 创建日期：2025-01-15
// 最后修改：2025-09-29
/////////////////////////////////////////////////////////////////////////////
using System;
using System.IO;
using System.Text;
using System.Threading.Tasks;

namespace SysMasterPro.Utils
{
    /// <summary>
    /// 日志管理类，用于处理应用程序的日志记录
    /// </summary>
    public static class LogManager
    {
        private static string? logFilePath = null;
        private static bool initialized = false;
        private static object logLock = new object();

        /// <summary>
        /// 初始化日志系统（使用默认路径）
        /// </summary>
        public static void Initialize()
        {
            if (initialized)
                return;

            try
            {
                // 设置日志文件路径
                logFilePath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "app_log.txt");
                
                // 检查日志文件目录是否存在
                string logDir = Path.GetDirectoryName(logFilePath) ?? "";
                if (!string.IsNullOrEmpty(logDir) && !Directory.Exists(logDir))
                {
                    Directory.CreateDirectory(logDir);
                }
                
                // 限制日志文件大小，防止过大
                CheckLogFileSize();
                
                initialized = true;
            }
            catch (Exception ex)
            {
                // 如果初始化失败，输出到控制台
                Console.WriteLine("初始化日志系统失败: " + ex.Message);
            }
        }
        
        /// <summary>
        /// 初始化日志系统（指定日志文件路径）
        /// </summary>
        /// <param name="logPath">日志文件路径</param>
        public static void Initialize(string logPath)
        {
            if (initialized)
                return;

            try
            {
                // 设置日志文件路径
                logFilePath = logPath;
                
                // 检查日志文件目录是否存在
                string logDir = Path.GetDirectoryName(logFilePath) ?? "";
                if (!string.IsNullOrEmpty(logDir) && !Directory.Exists(logDir))
                {
                    Directory.CreateDirectory(logDir);
                }
                
                // 限制日志文件大小，防止过大
                CheckLogFileSize();
                
                initialized = true;
            }
            catch (Exception ex)
            {
                // 如果初始化失败，输出到控制台
                Console.WriteLine("初始化日志系统失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 记录信息日志
        /// </summary>
        /// <param name="message">日志消息</param>
        public static void LogInfo(string message)
        {
            Log("INFO", message);
        }

        /// <summary>
        /// 记录错误日志
        /// </summary>
        /// <param name="message">错误消息</param>
        public static void LogError(string message)
        {
            Log("ERROR", message);
        }

        /// <summary>
        /// 记录警告日志
        /// </summary>
        /// <param name="message">警告消息</param>
        public static void LogWarning(string message)
        {
            Log("WARNING", message);
        }

        /// <summary>
        /// 记录调试日志
        /// </summary>
        /// <param name="message">调试消息</param>
        public static void LogDebug(string message)
        {
#if DEBUG
            Log("DEBUG", message);
#endif
        }

        /// <summary>
        /// 核心日志记录方法
        /// </summary>
        /// <param name="level">日志级别</param>
        /// <param name="message">日志消息</param>
        private static void Log(string level, string message)
        {
            if (!initialized || string.IsNullOrEmpty(logFilePath))
                return;

            try
            {
                string logEntry = string.Format("[{0:yyyy-MM-dd HH:mm:ss}] [{1}] {2}",
                    DateTime.Now, level, message);

                // 使用锁确保多线程安全
                lock (logLock)
                {
                    // 异步写入日志
                    Task.Run(() =>
                    {
                        try
                        {
                            using (StreamWriter writer = new StreamWriter(logFilePath, true, Encoding.UTF8))
                            {
                                writer.WriteLine(logEntry);
                            }
                        }
                        catch
                        {
                            // 忽略写入错误
                        }
                    });
                }
            }
            catch
            {
                // 忽略日志记录错误
            }
        }

        /// <summary>
        /// 检查并限制日志文件大小
        /// </summary>
        private static void CheckLogFileSize()
        {
            try
            {
                if (File.Exists(logFilePath))
                {
                    FileInfo fileInfo = new FileInfo(logFilePath);
                    // 如果日志文件超过10MB，清空日志
                    if (fileInfo.Length > 10 * 1024 * 1024)
                    {
                        // 先备份当前日志
                        string backupPath = logFilePath + ".bak";
                        if (File.Exists(backupPath))
                        {
                            File.Delete(backupPath);
                        }
                        File.Move(logFilePath, backupPath);
                        // 创建新的空日志文件
                        File.Create(logFilePath).Close();
                    }
                }
            }
            catch
            {
                // 忽略大小检查错误
            }
        }

        /// <summary>
        /// 获取日志文件路径
        /// </summary>
        /// <returns>日志文件的完整路径</returns>
        public static string GetLogFilePath()
        {
            return logFilePath ?? "";
        }

        /// <summary>
        /// 检查日志系统是否已初始化
        /// </summary>
        /// <returns>初始化状态</returns>
        public static bool IsInitialized()
        {
            return initialized;
        }
    }
}