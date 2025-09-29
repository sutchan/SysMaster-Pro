/////////////////////////////////////////////////////////////////////////////
// 版权所有 (C) 2025 SysMasterPro 开发团队
// 文件名称：PerformanceMonitor.cs
// 文件功能：系统性能监控模块，负责收集和分析系统资源使用数据
// 创建日期：2025-01-15
// 最后修改：2025-09-29
/////////////////////////////////////////////////////////////////////////////
using System;
using System.Collections.Generic;
using System.Data.SQLite;
using System.IO;
using System.Linq;
using System.Timers;
using System.Management;
using System.Windows.Forms;
using SysMasterPro.Utils;

namespace SysMasterPro.Modules
{
    public class PerformanceMonitor : IDisposable
    {
        private SQLiteConnection? dbConnection;
        private string dbPath;
        private bool isMonitoring = false;
        private System.Timers.Timer? monitorTimer;
        private ManagementObjectSearcher? cpuSearcher;
        private ManagementObjectSearcher? memorySearcher;
        private bool disposed = false;
        
        // 性能更新事件
        public event EventHandler<SystemPerformance>? PerformanceUpdated;
        
        // 当前性能数据
        private SystemPerformance currentPerformance = new SystemPerformance();

        public PerformanceMonitor()
        {
            // 使用用户目录作为数据库路径，避免权限问题
            string userDir = Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData);
            string appDir = Path.Combine(userDir, "SysMasterPro");
            string dataDir = Path.Combine(appDir, "Data");
            if (!Directory.Exists(dataDir))
            {
                Directory.CreateDirectory(dataDir);
            }
            dbPath = Path.Combine(dataDir, "performance.db");
            
            InitializeDatabase();
            InitializePerformanceCounters();
        }
        
        ~PerformanceMonitor()
        {
            Dispose(false);
        }
        
        public void Dispose()
        {
            Dispose(true);
            GC.SuppressFinalize(this);
        }
        
        protected virtual void Dispose(bool disposing)
        {
            if (disposed)
                return;
            
            if (disposing)
            {
                // 释放托管资源
                StopMonitoring();
                
                if (cpuSearcher != null)
                {
                    cpuSearcher.Dispose();
                    cpuSearcher = null;
                }
                
                if (memorySearcher != null)
                {
                    memorySearcher.Dispose();
                    memorySearcher = null;
                }
            }
            
            disposed = true;
        }
        
        private void InitializePerformanceCounters()
        {
            cpuSearcher = new ManagementObjectSearcher("SELECT * FROM Win32_PerfFormattedData_PerfOS_Processor WHERE Name='_Total'");
            memorySearcher = new ManagementObjectSearcher("SELECT * FROM Win32_OperatingSystem");
        }

        private void InitializeDatabase()
        {
            try
            {
                // 确保连接已经关闭
                if (dbConnection != null && dbConnection.State == System.Data.ConnectionState.Open)
                {
                    dbConnection.Close();
                }

                // 创建新的连接
                dbConnection = new SQLiteConnection($"Data Source={dbPath};Version=3;");
                
                // 仅在需要时创建表结构
                if (!File.Exists(dbPath))
                {
                    SQLiteConnection.CreateFile(dbPath);
                    dbConnection.Open();

                    string sql = @"
                    CREATE TABLE process_history (
                        id INTEGER PRIMARY KEY AUTOINCREMENT,
                        pid INTEGER,
                        name TEXT,
                        cpu_usage REAL,
                        memory_usage INTEGER,
                        thread_count INTEGER,
                        handle_count INTEGER,
                        timestamp DATETIME DEFAULT CURRENT_TIMESTAMP
                    );

                    CREATE TABLE system_history (
                        id INTEGER PRIMARY KEY AUTOINCREMENT,
                        cpu_usage REAL,
                        memory_usage REAL,
                        disk_usage REAL,
                        network_usage REAL,
                        timestamp DATETIME DEFAULT CURRENT_TIMESTAMP
                    );";

                    using (var command = new SQLiteCommand(sql, dbConnection))
                    {
                        command.ExecuteNonQuery();
                    }
                }
            }
            catch (Exception ex)
            {
                // 记录错误，但不抛出异常，避免程序崩溃
                LogManager.LogError("初始化数据库时出错: " + ex.Message);
            }
        }

        /// <summary>
        /// 获取当前系统性能数据
        /// </summary>
        /// <returns>包含当前CPU、内存等性能数据的SystemPerformance对象</returns>
        public SystemPerformance GetCurrentPerformance()
        {
            return currentPerformance;
        }
        
        /// <summary>
        /// 开始监控系统性能
        /// </summary>
        /// <param name="intervalMs">监控间隔（毫秒）</param>
        public void StartMonitoring(int intervalMs)
        {
            if (isMonitoring)
            {
                return;
            }

            if (monitorTimer != null)
            {
                monitorTimer.Stop();
                monitorTimer.Dispose();
            }
            
            monitorTimer = new System.Timers.Timer(intervalMs);
            monitorTimer.Elapsed += MonitorTimer_Elapsed;
            monitorTimer.Start();
            isMonitoring = true;
        }
        
        /// <summary>
        /// 停止监控系统性能
        /// </summary>
        public void StopMonitoring()
        {
            if (!isMonitoring)
            {
                return;
            }

            if (monitorTimer != null)
            {
                monitorTimer.Stop();
                monitorTimer.Dispose();
                monitorTimer = null;
            }
            
            // 关闭数据库连接
            if (dbConnection != null && dbConnection.State == System.Data.ConnectionState.Open)
            {
                try
                {
                    dbConnection.Close();
                    dbConnection.Dispose();
                    dbConnection = null;
                }
                catch (Exception ex)
                {
                    LogManager.LogError("关闭数据库连接时出错: " + ex.Message);
                }
            }
            
            isMonitoring = false;
        }
        
        private long lastDiskReadBytes = 0;
        private long lastDiskWriteBytes = 0;
        private long lastNetworkSendBytes = 0;
        private long lastNetworkReceiveBytes = 0;
        private DateTime lastPerformanceUpdate = DateTime.Now;
        
        private void MonitorTimer_Elapsed(object? sender, ElapsedEventArgs e)
        {
            try
            {
                DateTime now = DateTime.Now;
                double intervalSeconds = (now - lastPerformanceUpdate).TotalSeconds;
                lastPerformanceUpdate = now;
                
                // 获取CPU使用率
                double cpuUsage = GetCpuUsage();
                
                // 获取内存信息
                (long totalMemory, long availableMemory) = GetMemoryInfo();
                
                // 获取磁盘IO信息
                (long diskReadBytes, long diskWriteBytes) = GetDiskIOInfo();
                double diskReadRate = intervalSeconds > 0 ? 
                    ((diskReadBytes - lastDiskReadBytes) / intervalSeconds) / (1024 * 1024) : 0; // MB/s
                double diskWriteRate = intervalSeconds > 0 ? 
                    ((diskWriteBytes - lastDiskWriteBytes) / intervalSeconds) / (1024 * 1024) : 0; // MB/s
                lastDiskReadBytes = diskReadBytes;
                lastDiskWriteBytes = diskWriteBytes;
                
                // 获取网络IO信息
                (long networkReceiveBytes, long networkSendBytes) = GetNetworkIOInfo();
                double networkReceiveRate = intervalSeconds > 0 ? 
                    ((networkReceiveBytes - lastNetworkReceiveBytes) / intervalSeconds) / 1024 : 0; // KB/s
                double networkSendRate = intervalSeconds > 0 ? 
                    ((networkSendBytes - lastNetworkSendBytes) / intervalSeconds) / 1024 : 0; // KB/s
                lastNetworkReceiveBytes = networkReceiveBytes;
                lastNetworkSendBytes = networkSendBytes;
                
                // 更新当前性能数据
                currentPerformance = new SystemPerformance
                {
                    CpuUsage = cpuUsage,
                    TotalMemory = totalMemory,
                    AvailableMemory = availableMemory,
                    Timestamp = DateTime.Now,
                    DiskReadRate = Math.Round(diskReadRate, 2),
                    DiskWriteRate = Math.Round(diskWriteRate, 2),
                    NetworkReceiveRate = Math.Round(networkReceiveRate, 2),
                    NetworkSendRate = Math.Round(networkSendRate, 2)
                };
                
                // 触发性能更新事件
                PerformanceUpdated?.Invoke(this, currentPerformance);
            }
            catch (Exception ex)
            {
                // 记录错误信息
                LogManager.LogError("性能监控出错: " + ex.Message);
            }
        }
        
        private double GetCpuUsage()
        {
            try
            {
                if (cpuSearcher == null)
                {
                    return 0;
                }
                
                using (var collection = cpuSearcher.Get())
                {
                    foreach (ManagementObject obj in collection)
                    {
                        using (obj)
                        {
                            return Convert.ToDouble(obj["PercentProcessorTime"]);
                        }
                    }
                }
                return 0;
            }
            catch
            {
                return 0;
            }
        }
        
        private (long totalMemory, long availableMemory) GetMemoryInfo()
        {
            try
            {
                if (memorySearcher == null)
                {
                    return (0, 0);
                }
                
                using (var collection = memorySearcher.Get())
                {
                    foreach (ManagementObject obj in collection)
                    {
                        using (obj)
                        {
                            long totalMemory = Convert.ToInt64(obj["TotalVisibleMemorySize"]) / 1024; // KB to MB
                            long freeMemory = Convert.ToInt64(obj["FreePhysicalMemory"]) / 1024; // KB to MB
                            return (totalMemory, freeMemory);
                        }
                    }
                }
                return (0, 0);
            }
            catch
            {
                return (0, 0);
            }
        }
        
        /// <summary>
        /// 获取磁盘I/O信息
        /// </summary>
        /// <returns>读取字节数和写入字节数的元组</returns>
        private (long readBytes, long writeBytes) GetDiskIOInfo()
        {
            try
            {
                using (ManagementObjectSearcher diskSearcher = 
                    new ManagementObjectSearcher("SELECT * FROM Win32_PerfFormattedData_PerfDisk_PhysicalDisk WHERE Name='_Total'"))
                {
                    foreach (ManagementObject obj in diskSearcher.Get())
                    {
                        using (obj)
                        {
                            long readBytes = Convert.ToInt64(obj["DiskReadBytesPerSec"]);
                            long writeBytes = Convert.ToInt64(obj["DiskWriteBytesPerSec"]);
                            return (readBytes, writeBytes);
                        }
                    }
                }
                return (0, 0);
            }
            catch
            {
                return (0, 0);
            }
        }
        
        /// <summary>
        /// 获取网络I/O信息
        /// </summary>
        /// <returns>接收字节数和发送字节数的元组</returns>
        private (long receiveBytes, long sendBytes) GetNetworkIOInfo()
        {
            try
            {
                using (ManagementObjectSearcher networkSearcher = 
                    new ManagementObjectSearcher("SELECT * FROM Win32_PerfFormattedData_Tcpip_NetworkInterface"))
                {
                    long totalReceiveBytes = 0;
                    long totalSendBytes = 0;
                    
                    foreach (ManagementObject obj in networkSearcher.Get())
                    {
                        using (obj)
                        {
                            // 跳过环回接口
                            string description = obj["Description"]?.ToString() ?? "";
                            if (!description.Contains("Loopback"))
                            {
                                try
                                {
                                    totalReceiveBytes += Convert.ToInt64(obj["BytesReceivedPerSec"]);
                                    totalSendBytes += Convert.ToInt64(obj["BytesSentPerSec"]);
                                }
                                catch
                                {}
                            }
                        }
                    }
                    
                    return (totalReceiveBytes, totalSendBytes);
                }
            }
            catch
            {
                return (0, 0);
            }
        }
        
        public void RecordProcessData(ProcessInfo processInfo)
        {
            try
            {
                // 检查数据库连接状态，确保可用
                if (dbConnection == null || dbConnection.State != System.Data.ConnectionState.Open)
                {
                    InitializeDatabase();
                    if (dbConnection == null || dbConnection.State != System.Data.ConnectionState.Open)
                    {
                        return; // 连接不可用，放弃记录
                    }
                }

                string sql = @"
                INSERT INTO process_history 
                (pid, name, cpu_usage, memory_usage, thread_count, handle_count)
                VALUES (@pid, @name, @cpu, @memory, @threads, @handles)";

                using (var command = new SQLiteCommand(sql, dbConnection))
                {
                    command.Parameters.AddWithValue("@pid", processInfo.Id);
                    command.Parameters.AddWithValue("@name", processInfo.Name);
                    command.Parameters.AddWithValue("@cpu", processInfo.CpuUsage);
                    command.Parameters.AddWithValue("@memory", processInfo.MemoryUsage);
                    command.Parameters.AddWithValue("@threads", processInfo.ThreadCount);
                    command.Parameters.AddWithValue("@handles", processInfo.HandleCount);
                    
                    command.ExecuteNonQuery();
                }
            }
            catch (Exception ex)
            {
                // 记录错误但不抛出异常
                LogManager.LogError("记录进程数据时出错: " + ex.Message);
            }
        }

        public List<ProcessHistory> GetProcessHistory(int pid, DateTime start, DateTime end)
        {
            var history = new List<ProcessHistory>();
            
            string sql = @"
            SELECT timestamp, cpu_usage, memory_usage, thread_count, handle_count
            FROM process_history
            WHERE pid = @pid AND timestamp BETWEEN @start AND @end
            ORDER BY timestamp";

            using (var command = new SQLiteCommand(sql, dbConnection))
            {
                command.Parameters.AddWithValue("@pid", pid);
                command.Parameters.AddWithValue("@start", start);
                command.Parameters.AddWithValue("@end", end);
                
                using (var reader = command.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        history.Add(new ProcessHistory
                        {
                            Timestamp = reader.GetDateTime(0),
                            CpuUsage = reader.GetDouble(1),
                            MemoryUsage = reader.GetInt64(2),
                            ThreadCount = reader.GetInt32(3),
                            HandleCount = reader.GetInt32(4)
                        });
                    }
                }
            }
            
            return history;
        }

        public class ProcessHistory
        {
            public DateTime Timestamp { get; set; }
            public double CpuUsage { get; set; }
            public long MemoryUsage { get; set; }
            public int ThreadCount { get; set; }
            public int HandleCount { get; set; }
        }
    }
}