using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Threading;
using System.Threading.Tasks;
using Microsoft.VisualBasic.Devices;

namespace SysMasterPro.Modules
{
    /// <summary>
    /// 性能监控类，用于监控系统CPU、内存、磁盘和网络性能
    /// </summary>
    public class PerformanceMonitor
    {
        private bool isMonitoring = false;
        private CancellationTokenSource cancellationTokenSource;
        private List<SystemPerformance> performanceHistory = new List<SystemPerformance>();
        private int maxHistoryItems = 600; // 10分钟，每秒一个数据点
        private PerformanceCounter cpuCounter;
        private PerformanceCounter diskReadCounter;
        private PerformanceCounter diskWriteCounter;
        private PerformanceCounter networkSendCounter;
        private PerformanceCounter networkReceiveCounter;

        /// <summary>
        /// 性能数据更新事件
        /// </summary>
        public event EventHandler<SystemPerformance> PerformanceUpdated;

        /// <summary>
        /// 构造函数，初始化性能计数器
        /// </summary>
        public PerformanceMonitor()
        {
            InitializeCounters();
        }

        /// <summary>
        /// 初始化性能计数器
        /// </summary>
        private void InitializeCounters()
        {
            try
            {
                cpuCounter = new PerformanceCounter("Processor", "% Processor Time", "_Total");
                diskReadCounter = new PerformanceCounter("PhysicalDisk", "Disk Read Bytes/sec", "_Total");
                diskWriteCounter = new PerformanceCounter("PhysicalDisk", "Disk Write Bytes/sec", "_Total");
                
                // 网络计数器可能需要特殊处理，这里简化处理
                try
                {
                    var networkInterfaces = new PerformanceCounterCategory("Network Interface").GetInstanceNames();
                    if (networkInterfaces.Length > 0)
                    {
                        networkSendCounter = new PerformanceCounter("Network Interface", "Bytes Sent/sec", networkInterfaces[0]);
                        networkReceiveCounter = new PerformanceCounter("Network Interface", "Bytes Received/sec", networkInterfaces[0]);
                    }
                }
                catch
                {
                    // 如果无法获取网络接口，使用空字符串
                    networkSendCounter = new PerformanceCounter("Network Interface", "Bytes Sent/sec", "");
                    networkReceiveCounter = new PerformanceCounter("Network Interface", "Bytes Received/sec", "");
                }

                // 首次读取以初始化
                cpuCounter.NextValue();
                diskReadCounter.NextValue();
                diskWriteCounter.NextValue();
                if (networkSendCounter != null) networkSendCounter.NextValue();
                if (networkReceiveCounter != null) networkReceiveCounter.NextValue();
            }
            catch (Exception ex)
            {
                Console.WriteLine($"初始化性能计数器时出错: {ex.Message}");
            }
        }

        /// <summary>
        /// 开始监控系统性能
        /// </summary>
        /// <param name="intervalMs">监控间隔（毫秒）</param>
        public void StartMonitoring(int intervalMs = 1000)
        {
            if (isMonitoring)
                return;

            isMonitoring = true;
            cancellationTokenSource = new CancellationTokenSource();
            var token = cancellationTokenSource.Token;

            Task.Run(async () =>
            {
                while (!token.IsCancellationRequested)
                {
                    try
                    {
                        var performance = GetCurrentPerformance();
                        
                        // 添加到历史记录
                        performanceHistory.Add(performance);
                        if (performanceHistory.Count > maxHistoryItems)
                        {
                            performanceHistory.RemoveAt(0);
                        }
                        
                        // 触发事件
                        PerformanceUpdated?.Invoke(this, performance);
                    }
                    catch (Exception ex)
                    {
                        Console.WriteLine($"监控性能时出错: {ex.Message}");
                    }

                    await Task.Delay(intervalMs, token);
                }
            }, token);
        }

        /// <summary>
        /// 停止监控系统性能
        /// </summary>
        public void StopMonitoring()
        {
            if (!isMonitoring)
                return;

            cancellationTokenSource?.Cancel();
            isMonitoring = false;
        }

        /// <summary>
        /// 获取当前系统性能数据
        /// </summary>
        public SystemPerformance GetCurrentPerformance()
        {
            var performance = new SystemPerformance
            {
                Timestamp = DateTime.Now
            };

            try
            {
                // 获取CPU使用率
                if (cpuCounter != null)
                {
                    performance.CpuUsage = Math.Round(cpuCounter.NextValue(), 1);
                }
                else
                {
                    performance.CpuUsage = 0;
                }

                // 获取内存信息
                var computerInfo = new ComputerInfo();
                performance.TotalMemory = (long)(computerInfo.TotalPhysicalMemory / 1024 / 1024);
                performance.AvailableMemory = (long)(computerInfo.AvailablePhysicalMemory / 1024 / 1024);

                // 获取磁盘活动
                if (diskReadCounter != null && diskWriteCounter != null)
                {
                    performance.DiskReadRate = Math.Round(diskReadCounter.NextValue() / 1024 / 1024, 2);
                    performance.DiskWriteRate = Math.Round(diskWriteCounter.NextValue() / 1024 / 1024, 2);
                }

                // 获取网络活动
                if (networkSendCounter != null && networkReceiveCounter != null)
                {
                    performance.NetworkSendRate = Math.Round(networkSendCounter.NextValue() / 1024, 2);
                    performance.NetworkReceiveRate = Math.Round(networkReceiveCounter.NextValue() / 1024, 2);
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine($"获取性能数据时出错: {ex.Message}");
            }

            return performance;
        }

        /// <summary>
        /// 获取历史性能数据
        /// </summary>
        /// <param name="period">时间段</param>
        public List<SystemPerformance> GetHistoricalData(TimeSpan period)
        {
            var cutoffTime = DateTime.Now - period;
            return performanceHistory.FindAll(p => p.Timestamp >= cutoffTime);
        }
    }
}