using System;
using System.IO;
using System.Text;
using System.Collections.Generic;
using System.Threading;
using System.Diagnostics;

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
        private static string _logDirectory = string.Empty;
        private static Queue<LogEntry> _recentLogs = new Queue<LogEntry>(100); // 保存最近100条日志
        private static bool _initialized = false;
        private static bool _isConsoleOutputEnabled = true;
        private static bool _isEventLogOutputEnabled = false;
        private static long _maxLogFileSize = 10 * 1024 * 1024; // 10MB
        private static System.Threading.Timer? _logRollingTimer = null;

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
                _logDirectory = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "SysMasterPro", "Logs");
                if (!Directory.Exists(_logDirectory))
                {
                    Directory.CreateDirectory(_logDirectory);
                }

                // 设置日志文件路径（按日期命名）
                string dateString = DateTime.Now.ToString("yyyyMMdd");
                _logFilePath = Path.Combine(_logDirectory, $"SysMasterPro_{dateString}.log");

                // 从配置中加载日志设置
                LoadLogSettings();

                // 如果是新创建的日志文件，添加文件头
                if (!File.Exists(_logFilePath))
                {
                    AddLogFileHeader();
                }

                _initialized = true;
                LogInfo("日志管理器已初始化", "LogManager");
                LogInfo($"当前版本: {System.Reflection.Assembly.GetExecutingAssembly().GetName().Version.ToString()}", "LogManager");
                LogInfo($"操作系统: {Environment.OSVersion.VersionString}", "LogManager");
                LogInfo($"用户名: {Environment.UserName}", "LogManager");
                LogInfo($"当前日志级别: {_currentLogLevel}", "LogManager");
                LogInfo($"控制台输出: {(_isConsoleOutputEnabled ? "启用" : "禁用")}", "LogManager");
                LogInfo($"文件日志输出: {(_isEventLogOutputEnabled ? "启用" : "禁用")}", "LogManager");
                LogInfo($"最大日志文件大小: {_maxLogFileSize / 1024 / 1024}MB", "LogManager");

                // 配置日志滚动
                ConfigureLogRolling();

                // 清理过期日志
                CleanupOldLogs(30); // 默认保留30天
            }
            catch (Exception ex)
            {
                // 如果初始化失败，输出到控制台
                Console.WriteLine("日志管理器初始化失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 从配置中加载日志设置
        /// </summary>
        private static void LoadLogSettings()
        {
            try
            {
                // 从配置文件中获取日志设置
                AppConfig config = ConfigManager.GetConfig();
                if (config != null)
                {
                    // 加载日志级别
                    if (config.General != null && !string.IsNullOrEmpty(config.General.LogLevel))
                    {
                        if (Enum.TryParse(config.General.LogLevel, true, out LogLevel level))
                        {
                            _currentLogLevel = level;
                        }
                    }

                    // 加载日志设置 - 注意：控制台输出和事件日志输出在配置中没有对应字段，保持默认值
                    // 只加载日志文件大小限制
                    if (config.General != null && config.General.LogFileSizeLimit > 0)
                    {
                        _maxLogFileSize = config.General.LogFileSizeLimit * 1024 * 1024; // 转换为字节
                    }
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine("加载日志设置失败: " + ex.Message);
                // 使用默认设置
                _currentLogLevel = LogLevel.Info;
                _isConsoleOutputEnabled = true;
                _isEventLogOutputEnabled = false;
                _maxLogFileSize = 10 * 1024 * 1024; // 10MB
            }
        }

        /// <summary>
        /// 添加日志文件头
        /// </summary>
        private static void AddLogFileHeader()
        {
            try
            {
                using (StreamWriter writer = new StreamWriter(_logFilePath, true, Encoding.UTF8))
                {
                    writer.WriteLine("=" + new string('=', 78) + "=");
                    writer.WriteLine("=" + "日志文件创建于: " + DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss").PadRight(64) + "=");
                    writer.WriteLine("=" + "应用程序: SysMaster Pro v" + System.Reflection.Assembly.GetExecutingAssembly().GetName().Version.ToString().PadRight(66) + "=");
                    writer.WriteLine("=" + "操作系统: " + Environment.OSVersion.VersionString.PadRight(69) + "=");
                    writer.WriteLine("=" + "用户名: " + Environment.UserName.PadRight(74) + "=");
                    writer.WriteLine("=" + new string('=', 78) + "=");
                    writer.WriteLine();
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine("添加日志文件头失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 设置日志级别
        /// </summary>
        /// <param name="level">日志级别</param>
        public static void SetLogLevel(LogLevel level)
        {
            _currentLogLevel = level;
            LogInfo($"日志级别已设置为: {level}", "LogManager");

            // 保存配置
            try
            {
                AppConfig config = ConfigManager.GetConfig();
                if (config != null && config.General != null)
                {
                    config.General.LogLevel = level.ToString();
                    ConfigManager.SaveConfig(config);
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine("保存日志级别配置失败: " + ex.Message);
            }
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
        /// 设置是否启用控制台输出
        /// </summary>
        /// <param name="enabled">是否启用</param>
        public static void SetConsoleOutput(bool enabled)
        {
            _isConsoleOutputEnabled = enabled;
            LogInfo($"控制台输出已{(enabled ? "启用" : "禁用")}", "LogManager");

            // 注意：控制台输出设置不会保存到配置文件，因为配置中没有对应的属性
            // 这是一个临时设置，只在当前会话有效
        }

        /// <summary>
        /// 设置是否启用事件日志输出
        /// </summary>
        /// <param name="enabled">是否启用</param>
        public static void SetEventLogOutput(bool enabled)
        {
            _isEventLogOutputEnabled = enabled;
            LogInfo($"事件日志输出已{(enabled ? "启用" : "禁用")}", "LogManager");

            // 注意：事件日志输出设置不会保存到配置文件，因为配置中没有对应的属性
            // 这是一个临时设置，只在当前会话有效
        }

        /// <summary>
        /// 设置最大日志文件大小
        /// </summary>
        /// <param name="maxSizeMB">最大大小（MB）</param>
        public static void SetMaxLogFileSize(int maxSizeMB)
        {
            _maxLogFileSize = maxSizeMB * 1024 * 1024; // 转换为字节
            LogInfo($"最大日志文件大小已设置为: {maxSizeMB}MB", "LogManager");

            // 更新配置文件中的日志文件大小限制
            try
            {
                AppConfig config = ConfigManager.GetConfig();
                if (config != null)
                {
                    config.General.LogFileSizeLimit = maxSizeMB;
                    ConfigManager.SaveConfig(config);
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine("保存最大日志文件大小配置失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 配置日志滚动
        /// </summary>
        private static void ConfigureLogRolling()
        {
            // 取消之前的定时器
            if (_logRollingTimer != null)
            {
                _logRollingTimer.Dispose();
                _logRollingTimer = null;
            }

            // 设置定时器，每分钟检查一次是否需要滚动日志
            // System.Threading.Timer需要一个回调方法作为参数
            // 创建定时器但不立即启动
            _logRollingTimer = new System.Threading.Timer(state =>
            {
                try
                {
                    // 检查是否是新的一天
                    string expectedFileName = Path.Combine(_logDirectory, "SysMasterPro_" + DateTime.Now.ToString("yyyyMMdd") + ".log");
                    if (_logFilePath != expectedFileName)
                    {
                        // 创建新的日志文件
                        _logFilePath = expectedFileName;
                        AddLogFileHeader();
                        LogInfo("新的日志文件已创建", "LogManager");
                    }
                    else
                    {
                        // 检查文件大小是否超过限制
                        if (File.Exists(_logFilePath))
                        {
                            FileInfo fileInfo = new FileInfo(_logFilePath);
                            if (fileInfo.Length >= _maxLogFileSize)
                            {
                                // 生成带时间戳的新文件名
                                string timestamp = DateTime.Now.ToString("yyyyMMdd_HHmmss");
                                _logFilePath = Path.Combine(_logDirectory, "SysMasterPro_" + timestamp + ".log");
                                AddLogFileHeader();
                                LogInfo("日志文件大小超过限制，已创建新的日志文件", "LogManager");
                            }
                        }
                    }
                }
                catch (Exception ex)
                {
                    Console.WriteLine("日志滚动检查失败: " + ex.Message);
                }
            });
            
            // 使用Change方法启动定时器，设置为1分钟后开始，每分钟执行一次
            _logRollingTimer.Change(TimeSpan.FromMinutes(1), TimeSpan.FromMinutes(1));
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
        /// 记录异常信息
        /// </summary>
        /// <param name="ex">异常对象</param>
        /// <param name="source">来源</param>
        public static void LogException(Exception ex, string? source = null)
        {
            Log(LogLevel.Error, ex.Message, ex.ToString(), source);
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

                // 写入控制台
                if (_isConsoleOutputEnabled && level >= LogLevel.Info)
                {
                    Console.WriteLine(entry.ToString());
                }

                // 写入事件日志（仅错误级别以上）
                if (_isEventLogOutputEnabled && level >= LogLevel.Error)
                {
                    WriteToEventLog(entry);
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
                    // 确保日志目录存在
                    if (!Directory.Exists(_logDirectory))
                    {
                        Directory.CreateDirectory(_logDirectory);
                    }

                    // 检查日志文件大小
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
        /// 写入事件日志
        /// </summary>
        /// <param name="entry">日志条目</param>
        private static void WriteToEventLog(LogEntry entry)
        {
            try
            {
                const string EventSource = "SysMaster Pro";
                const string EventLogName = "Application";

                // 检查事件源是否存在，如果不存在则创建
                if (!EventLog.SourceExists(EventSource))
                {
                    EventLog.CreateEventSource(EventSource, EventLogName);
                }

                // 确定事件类型
                EventLogEntryType eventType = EventLogEntryType.Information;
                switch (entry.Level)
                {
                    case LogLevel.Warning:
                        eventType = EventLogEntryType.Warning;
                        break;
                    case LogLevel.Error:
                    case LogLevel.Fatal:
                        eventType = EventLogEntryType.Error;
                        break;
                }

                // 写入事件日志
                using (EventLog eventLog = new EventLog(EventLogName))
                {
                    eventLog.Source = EventSource;
                    eventLog.WriteEntry(entry.ToString(), eventType);
                }
            }
            catch (Exception ex)
            {
                // 忽略写入事件日志时的错误
                Console.WriteLine("写入事件日志失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 检查日志文件大小
        /// </summary>
        private static void CheckLogFileSize()
        {
            try
            {
                if (File.Exists(_logFilePath))
                {
                    FileInfo fileInfo = new FileInfo(_logFilePath);
                    if (fileInfo.Length >= _maxLogFileSize)
                    {
                        // 文件过大，创建新文件
                        string timestamp = DateTime.Now.ToString("yyyyMMdd_HHmmss");
                        string newLogFilePath = Path.Combine(
                            _logDirectory,
                            $"SysMasterPro_{timestamp}.log");
                        _logFilePath = newLogFilePath;
                        AddLogFileHeader();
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

                    LogInfo("所有日志已清除", "LogManager");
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
        /// 获取日志目录
        /// </summary>
        /// <returns>日志目录路径</returns>
        public static string GetLogDirectory()
        {
            return _logDirectory;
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
                
                if (Directory.Exists(_logDirectory))
                {
                    string[] files = Directory.GetFiles(_logDirectory, "SysMasterPro_*.log");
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
            catch (Exception ex)
            {
                Console.WriteLine("获取日志文件列表失败: " + ex.Message);
            }

            return logFiles;
        }

        /// <summary>
        /// 清理过期日志文件
        /// </summary>
        /// <param name="daysToKeep">保留的天数</param>
        public static void CleanupOldLogs(int daysToKeep)
        {
            try
            {
                if (!Directory.Exists(_logDirectory))
                {
                    return;
                }

                DateTime cutoffDate = DateTime.Now.AddDays(-daysToKeep);
                string[] logFiles = Directory.GetFiles(_logDirectory, "SysMasterPro_*.log");
                int deletedCount = 0;

                foreach (string logFile in logFiles)
                {
                    // 跳过当前日志文件
                    if (logFile.Equals(_logFilePath, StringComparison.OrdinalIgnoreCase))
                    {
                        continue;
                    }

                    try
                    {
                        FileInfo fileInfo = new FileInfo(logFile);
                        if (fileInfo.CreationTime < cutoffDate)
                        {
                            fileInfo.Delete();
                            deletedCount++;
                        }
                    }
                    catch (Exception ex)
                    {
                        Console.WriteLine("删除过期日志文件失败: " + ex.Message);
                    }
                }

                if (deletedCount > 0)
                {
                    LogInfo($"已删除 {deletedCount} 个过期日志文件", "LogManager");
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine("清理过期日志文件失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 读取日志文件内容
        /// </summary>
        /// <param name="filePath">日志文件路径</param>
        /// <param name="maxLines">最大读取行数</param>
        /// <returns>日志文件内容</returns>
        public static string ReadLogFile(string filePath, int maxLines = 1000)
        {
            StringBuilder content = new StringBuilder();
            try
            {
                if (File.Exists(filePath))
                {
                    // 对于大文件，只读取最后指定行数
                    FileInfo fileInfo = new FileInfo(filePath);
                    if (fileInfo.Length > 5 * 1024 * 1024) // 如果文件大于5MB
                    {
                        content.AppendLine("(文件过大，仅显示最后" + maxLines + "行)");
                        content.AppendLine();
                        content.Append(ReadLastLines(filePath, maxLines));
                    }
                    else
                    {
                        // 对于小文件，读取全部内容
                        using (StreamReader reader = new StreamReader(filePath, Encoding.UTF8))
                        {
                            content.Append(reader.ReadToEnd());
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine("读取日志文件失败: " + ex.Message);
                content.AppendLine("读取日志文件失败: " + ex.Message);
            }
            return content.ToString();
        }

        /// <summary>
        /// 读取文件的最后N行
        /// </summary>
        /// <param name="filePath">文件路径</param>
        /// <param name="lineCount">行数</param>
        /// <returns>最后N行内容</returns>
        private static string ReadLastLines(string filePath, int lineCount)
        {
            using (FileStream fs = new FileStream(filePath, FileMode.Open, FileAccess.Read, FileShare.ReadWrite))
            {
                using (StreamReader sr = new StreamReader(fs, Encoding.UTF8))
                {
                    // 从文件末尾开始向前读取
                    long position = fs.Length - 1;
                    List<string> lines = new List<string>();
                    string currentLine = string.Empty;
                    char ch;

                    while (position >= 0 && lines.Count < lineCount)
                    {
                        fs.Position = position;
                        ch = (char)fs.ReadByte();

                        if (ch == '\n' && position < fs.Length - 1)
                        {
                            lines.Add(currentLine);
                            currentLine = string.Empty;
                        }
                        else if (ch != '\r')
                        {
                            currentLine = ch + currentLine;
                        }

                        position--;
                    }

                    if (currentLine.Length > 0)
                    {
                        lines.Add(currentLine);
                    }

                    // 反转列表并连接
                    lines.Reverse();
                    return string.Join("\n", lines);
                }
            }
        }

        /// <summary>
        /// 导出当前日志
        /// </summary>
        /// <param name="exportPath">导出路径</param>
        /// <returns>导出是否成功</returns>
        public static bool ExportCurrentLog(string exportPath)
        {
            try
            {
                if (!File.Exists(_logFilePath))
                {
                    LogError("导出日志失败: 当前日志文件不存在", "LogManager");
                    return false;
                }

                // 确保导出目录存在
                string? exportDir = Path.GetDirectoryName(exportPath);
                if (!string.IsNullOrEmpty(exportDir) && !Directory.Exists(exportDir))
                {
                    Directory.CreateDirectory(exportDir);
                }

                // 复制文件
                File.Copy(_logFilePath, exportPath, true);
                LogInfo("当前日志已导出到: " + exportPath, "LogManager");
                return true;
            }
            catch (Exception ex)
            {
                LogError("导出日志失败: " + ex.Message, "LogManager");
                return false;
            }
        }

        /// <summary>
        /// 批量导出所有日志
        /// </summary>
        /// <param name="exportDir">导出目录</param>
        /// <returns>导出的文件数量</returns>
        public static int ExportAllLogs(string exportDir)
        {
            int exportedCount = 0;
            try
            {
                if (!Directory.Exists(_logDirectory))
                {
                    LogError("导出日志失败: 日志目录不存在", "LogManager");
                    return 0;
                }

                // 确保导出目录存在
                if (!Directory.Exists(exportDir))
                {
                    Directory.CreateDirectory(exportDir);
                }

                string[] logFiles = Directory.GetFiles(_logDirectory, "SysMasterPro_*.log");
                foreach (string logFile in logFiles)
                {
                    try
                    {
                        string fileName = Path.GetFileName(logFile);
                        string exportPath = Path.Combine(exportDir, fileName);
                        File.Copy(logFile, exportPath, true);
                        exportedCount++;
                    }
                    catch (Exception ex)
                    {
                        LogError("导出日志文件失败: " + ex.Message, "LogManager");
                    }
                }

                LogInfo("所有日志已导出到: " + exportDir + " (" + exportedCount + "个文件)", "LogManager");
                return exportedCount;
            }
            catch (Exception ex)
            {
                LogError("批量导出日志失败: " + ex.Message, "LogManager");
                return exportedCount;
            }
        }

        /// <summary>
        /// 获取日志文件大小
        /// </summary>
        /// <param name="filePath">日志文件路径</param>
        /// <returns>文件大小（字节）</returns>
        public static long GetLogFileSize(string filePath)
        {
            try
            {
                if (File.Exists(filePath))
                {
                    FileInfo fileInfo = new FileInfo(filePath);
                    return fileInfo.Length;
                }
                return 0;
            }
            catch (Exception ex)
            {
                Console.WriteLine("获取日志文件大小失败: " + ex.Message);
                return 0;
            }
        }

        /// <summary>
        /// 检查日志系统是否正常工作
        /// </summary>
        /// <returns>是否正常</returns>
        public static bool CheckLogSystem()
        {
            try
            {
                string testMessage = "日志系统检查";
                LogDebug(testMessage, "LogManager");
                return true;
            }
            catch (Exception ex)
            {
                Console.WriteLine("日志系统检查失败: " + ex.Message);
                return false;
            }
        }

        /// <summary>
        /// 释放日志管理器资源
        /// </summary>
        public static void Dispose()
        {
            try
            {
                // 停止定时器
                if (_logRollingTimer != null)
                {
                    // 对于System.Threading.Timer，使用Change方法停止
                    _logRollingTimer.Change(System.Threading.Timeout.Infinite, System.Threading.Timeout.Infinite);
                    _logRollingTimer.Dispose();
                    _logRollingTimer = null;
                }
                
                // 记录关闭信息
                LogInfo("SysMaster Pro 应用程序已关闭", "LogManager");
            }
            catch (Exception ex)
            {
                Console.WriteLine("释放日志管理器资源失败: " + ex.Message);
            }
        }
    }
}