using System;
using System.IO;
using System.Text;

namespace SysMasterPro
{
    /// <summary>
    /// 日志管理类，负责记录应用程序运行日志
    /// </summary>
    public static class LogManager
    {
        private static readonly string LogFilePath = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "SysMasterPro", "app_log.txt");
        private static readonly object logLock = new object();

        static LogManager()
        {
            try
            {
                // 确保日志目录存在
                string? logDir = Path.GetDirectoryName(LogFilePath);
                if (!string.IsNullOrEmpty(logDir) && !Directory.Exists(logDir))
                {
                    Directory.CreateDirectory(logDir);
                }

                // 检查日志文件大小，如果过大则清理
                CheckLogFileSize();
            }
            catch (Exception ex)
            {
                // 如果无法初始化日志系统，忽略错误
                Console.WriteLine("无法初始化日志系统: " + ex.Message);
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
            Log("DEBUG", message);
        }

        /// <summary>
        /// 通用日志记录方法
        /// </summary>
        /// <param name="level">日志级别</param>
        /// <param name="message">日志消息</param>
        private static void Log(string level, string message)
        {
            try
            {
                lock (logLock)
                {
                    string logEntry = $"[{DateTime.Now:yyyy-MM-dd HH:mm:ss}] [{level}] {message}{Environment.NewLine}";
                    File.AppendAllText(LogFilePath, logEntry, Encoding.UTF8);
                }
            }
            catch (Exception ex)
            {
                // 如果无法写入日志，忽略错误
                Console.WriteLine("无法写入日志: " + ex.Message);
            }
        }

        /// <summary>
        /// 检查日志文件大小，如果过大则清理
        /// </summary>
        private static void CheckLogFileSize()
        {
            const long MaxLogSize = 10 * 1024 * 1024; // 10MB

            try
            {
                if (File.Exists(LogFilePath))
                {
                    FileInfo fileInfo = new FileInfo(LogFilePath);
                    if (fileInfo.Length > MaxLogSize)
                    {
                        // 保留日志的最后一部分
                        using (StreamReader reader = new StreamReader(LogFilePath, Encoding.UTF8))
                        {
                            // 移动到文件末尾前一半的位置
                            reader.BaseStream.Seek(fileInfo.Length / 2, SeekOrigin.Begin);
                            reader.ReadLine(); // 跳过部分内容

                            // 读取剩余内容
                            string remainingContent = reader.ReadToEnd();

                            // 重写日志文件，只保留剩余内容
                            File.WriteAllText(LogFilePath, "=== 日志已清理，保留最近的内容 ===" + Environment.NewLine + remainingContent, Encoding.UTF8);
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                // 如果无法检查或清理日志文件，忽略错误
                Console.WriteLine("无法检查或清理日志文件: " + ex.Message);
            }
        }
    }
}