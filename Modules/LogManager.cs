using System;
using System.IO;
using System.Text;
using System.Collections.Generic;

namespace SysMasterPro.Modules
{
    /// <summary>
    /// 日志级别枚举
    /// </summary>
    public enum LogLevel
    {
        /// <summary>
        /// 调试信息
        /// </summary>
        Debug,
        /// <summary>
        /// 一般信息
        /// </summary>
        Info,
        /// <summary>
        /// 警告信息
        /// </summary>
        Warning,
        /// <summary>
        /// 错误信息
        /// </summary>
        Error,
        /// <summary>
        /// 致命错误
        /// </summary>
        Fatal
    }

    /// <summary>
    /// 日志条目类
    /// </summary>
    public class LogEntry
    {
        /// <summary>
        /// 时间戳
        /// </summary>
        public DateTime Timestamp { get; set; }

        /// <summary>
        /// 日志级别
        /// </summary>
        public LogLevel Level { get; set; }

        /// <summary>
        /// 消息内容
        /// </summary>
        public string? Message { get; set; }

        /// <summary>
        /// 异常信息（如果有）
        /// </summary>
        public string? Exception { get; set; }

        /// <summary>
        /// 来源
        /// </summary>
        public string Source { get; set; }

        /// <summary>
        /// 构造函数
        /// </summary>
        /// <param name="level">日志级别</param>
        /// <param name="message">消息内容</param>
        /// <param name="exception">异常信息</param>
        /// <param name="source">来源</param>
        public LogEntry(LogLevel level, string? message, string? exception = null, string? source = null)
        {
            Timestamp = DateTime.Now;
            Level = level;
            Message = message;
            Exception = exception;
            Source = source ?? "Unknown";
        }

        /// <summary>
        /// 转换为字符串
        /// </summary>
        /// <returns>日志字符串</returns>
        public override string ToString()
        {
            StringBuilder sb = new StringBuilder();
            sb.AppendFormat("[{0:yyyy-MM-dd HH:mm:ss.fff}] [{1}] [{2}] {3}",
                Timestamp, Level.ToString().ToUpper(), Source, Message);
            if (!string.IsNullOrEmpty(Exception))
            {
                sb.AppendLine();
                sb.AppendFormat("Exception: {0}", Exception);
            }
            return sb.ToString();
        }
    }

    /// <summary>
    /// 日志管理器，负责记录应用程序日志
    /// </summary>
    public static class LogManager
    {
        private static readonly object _lockObject = new object();
        private static LogLevel _currentLogLevel = LogLevel.Info;
        private static string _logFilePath = string.Empty;
        private static Queue<LogEntry> _recentLogs = new Queue<LogEntry>(100); // 保存最近100条日志
        private static bool _initialized = false;

        /// <summary>
        /// 静态构造函数
        /// </summary>
        static LogManager()
        {
            Initialize();
        }

        /// <summary>
        /// 初始化日志管理器
        /// </summary>
        private static void Initialize()
        {
            try
            {
                // 创建日志文件夹
                string logFolder = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "SysMasterPro", "Logs");
                if (!Directory.Exists(logFolder))
                {
                    Directory.CreateDirectory(logFolder);
                }

                // 设置日志文件路径（按日期命名）
                string dateString = DateTime.Now.ToString("yyyyMMdd");
                _logFilePath = Path.Combine(logFolder, $"SysMasterPro_{dateString}.log");

                // 从配置中加载日志级别
                LoadLogLevel();

                _initialized = true;
                LogInfo("日志管理器已初始化");
            }
            catch (Exception ex)
            {
                // 如果初始化失败，输出到控制台
                Console.WriteLine("日志管理器初始化失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 从配置中加载日志级别
        /// </summary>
        private static void LoadLogLevel()
        {
            try
            {
                // 从配置文件中获取日志级别
                AppConfig config = ConfigManager.GetConfig();
                if (config != null && config.General != null && !string.IsNullOrEmpty(config.General.LogLevel))
                {
                    if (Enum.TryParse(config.General.LogLevel, true, out LogLevel level))
                    {
                        _currentLogLevel = level;
                    }
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine("加载日志级别失败: " + ex.Message);
                _currentLogLevel = LogLevel.Info; // 默认使用Info级别
            }
        }

        /// <summary>
        /// 设置日志级别
        /// </summary>
        /// <param name="level">日志级别</param>
        public static void SetLogLevel(LogLevel level)
        {
            _currentLogLevel = level;
            LogInfo($"日志级别已设置为: {level}");
        }

        /// <summary>
        /// 获取当前日志级别
        /// </summary>
        /// <returns>日志级别</returns>
        public static LogLevel GetLogLevel()
        {
            return _currentLogLevel;
        }

        /// <summary>
        /// 记录调试信息
        /// </summary>
        /// <param name="message">消息内容</param>
        /// <param name="source">来源</param>
        public static void LogDebug(string message, string? source = null)
        {
            Log(LogLevel.Debug, message, null, source);
        }

        /// <summary>
        /// 记录一般信息
        /// </summary>
        /// <param name="message">消息内容</param>
        /// <param name="source">来源</param>
        public static void LogInfo(string message, string? source = null)
        {
            Log(LogLevel.Info, message, null, source);
        }

        /// <summary>
        /// 记录警告信息
        /// </summary>
        /// <param name="message">消息内容</param>
        /// <param name="source">来源</param>
        public static void LogWarning(string message, string? source = null)
        {
            Log(LogLevel.Warning, message, null, source);
        }

        /// <summary>
        /// 记录错误信息
        /// </summary>
        /// <param name="message">消息内容</param>
        /// <param name="exception">异常信息</param>
        /// <param name="source">来源</param>
        public static void LogError(string message, string? exception = null, string? source = null)
        {
            Log(LogLevel.Error, message, exception, source);
        }

        /// <summary>
        /// 记录致命错误
        /// </summary>
        /// <param name="message">消息内容</param>
        /// <param name="exception">异常信息</param>
        /// <param name="source">来源</param>
        public static void LogFatal(string message, string? exception = null, string? source = null)
        {
            Log(LogLevel.Fatal, message, exception, source);
        }

        /// <summary>
        /// 记录日志
        /// </summary>
        /// <param name="level">日志级别</param>
        /// <param name="message">消息内容</param>
        /// <param name="exception">异常信息</param>
        /// <param name="source">来源</param>
        private static void Log(LogLevel level, string? message, string? exception = null, string? source = null)
        {
            // 检查日志级别
            if (level < _currentLogLevel)
            {
                return;
            }

            try
            {
                // 创建日志条目
                LogEntry entry = new LogEntry(level, message, exception, source);

                // 添加到最近日志队列
                lock (_lockObject)
                {
                    _recentLogs.Enqueue(entry);
                    // 如果队列超过容量，移除最早的日志
                    if (_recentLogs.Count > 100)
                    {
                        _recentLogs.Dequeue();
                    }
                }

                // 写入日志文件
                WriteToLogFile(entry);

                // 如果是错误或致命错误，同时输出到控制台
                if (level >= LogLevel.Error)
                {
                    Console.WriteLine(entry.ToString());
                }
            }
            catch (Exception ex)
            {
                // 防止日志本身的错误导致应用程序崩溃
                Console.WriteLine("日志记录失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 写入日志文件
        /// </summary>
        /// <param name="entry">日志条目</param>
        private static void WriteToLogFile(LogEntry entry)
        {
            if (!_initialized)
            {
                return;
            }

            lock (_lockObject)
            {
                try
                {
                    // 检查日志文件大小，如果超过10MB，创建新文件
                    CheckLogFileSize();

                    // 写入日志
                    using (StreamWriter writer = new StreamWriter(_logFilePath, true, Encoding.UTF8))
                    {
                        writer.WriteLine(entry.ToString());
                    }
                }
                catch (Exception ex)
                {
                    Console.WriteLine("写入日志文件失败: " + ex.Message);
                }
            }
        }

        /// <summary>
        /// 检查日志文件大小
        /// </summary>
        private static void CheckLogFileSize()
        {
            const long MaxLogFileSize = 10 * 1024 * 1024; // 10MB

            try
            {
                if (File.Exists(_logFilePath))
                {
                    FileInfo fileInfo = new FileInfo(_logFilePath);
                    if (fileInfo.Length > MaxLogFileSize)
                    {
                        // 文件过大，创建新文件
                        string dateString = DateTime.Now.ToString("yyyyMMdd_HHmmss");
                        string logDirectory = Path.GetDirectoryName(_logFilePath) ?? string.Empty;
                        string newLogFilePath = Path.Combine(
                            logDirectory,
                            $"SysMasterPro_{dateString}.log");
                        _logFilePath = newLogFilePath;
                    }
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine("检查日志文件大小失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 获取最近的日志条目
        /// </summary>
        /// <param name="count">获取的日志数量</param>
        /// <returns>日志条目列表</returns>
        public static List<LogEntry> GetRecentLogs(int count = 50)
        {
            lock (_lockObject)
            {
                List<LogEntry> logs = new List<LogEntry>(_recentLogs);
                // 返回最近的指定数量的日志
                if (logs.Count > count)
                {
                    return logs.GetRange(logs.Count - count, count);
                }
                return logs;
            }
        }

        /// <summary>
        /// 清除所有日志
        /// </summary>
        public static void ClearLogs()
        {
            lock (_lockObject)
            {
                try
                {
                    // 清除最近日志队列
                    _recentLogs.Clear();

                    // 清除日志文件
                    if (File.Exists(_logFilePath))
                    {
                        File.Delete(_logFilePath);
                    }

                    LogInfo("所有日志已清除");
                }
                catch (Exception ex)
                {
                    Console.WriteLine("清除日志失败: " + ex.Message);
                }
            }
        }

        /// <summary>
        /// 获取日志文件路径
        /// </summary>
        /// <returns>日志文件路径</returns>
        public static string GetLogFilePath()
        {
            return _logFilePath;
        }

        /// <summary>
        /// 获取所有日志文件
        /// </summary>
        /// <returns>日志文件列表</returns>
        public static List<string> GetAllLogFiles()
        {
            List<string> logFiles = new List<string>();

            try
            {
                // 确保日志管理器已初始化
                if (!_initialized)
                {
                    Initialize();
                }
                
                if (!string.IsNullOrEmpty(_logFilePath))
                {
                    string logFolder = Path.GetDirectoryName(_logFilePath) ?? string.Empty;
                    if (Directory.Exists(logFolder))
                    {
                        string[] files = Directory.GetFiles(logFolder, "SysMasterPro_*.log");
                        logFiles.AddRange(files);
                        // 按修改时间排序，最新的在前
                        logFiles.Sort((a, b) => 
                        {
                            try
                            {
                                DateTime timeA = File.Exists(a) ? File.GetLastWriteTime(a) : DateTime.MinValue;
                                DateTime timeB = File.Exists(b) ? File.GetLastWriteTime(b) : DateTime.MinValue;
                                return timeB.CompareTo(timeA);
                            }
                            catch
                            {
                                // 如果获取时间失败，返回默认比较结果
                                return 0;
                            }
                        });
                    }
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine("获取日志文件列表失败: " + ex.Message);
            }

            return logFiles;
        }
    }
}