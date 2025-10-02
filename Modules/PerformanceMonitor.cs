using System;
using System.Diagnostics;
using System.Threading.Tasks;

namespace SysMasterPro.Modules
{
    /// <summary>
    /// 系统性能数据类
    /// </summary>
    public class SystemPerformanceData
    {
        /// <summary>
        /// CPU使用率（百分比）
        /// </summary>
        public float CpuUsage { get; set; }

        /// <summary>
        /// 内存使用率（百分比）
        /// </summary>
        public float MemoryUsage { get; set; }

        /// <summary>
        /// 可用内存（MB）
        /// </summary>
        public float AvailableMemory { get; set; }

        /// <summary>
        /// 总内存（MB）
        /// </summary>
        public float TotalMemory { get; set; }

        /// <summary>
        /// 磁盘读取速率（MB/s）
        /// </summary>
        public float DiskReadRate { get; set; }

        /// <summary>
        /// 磁盘写入速率（MB/s）
        /// </summary>
        public float DiskWriteRate { get; set; }
        
        /// <summary>
        /// 磁盘使用率（百分比）
        /// </summary>
        public float DiskUsage { get; set; }

        /// <summary>
        /// 网络发送速率（MB/s）
        /// </summary>
        public float NetworkSendRate { get; set; }

        /// <summary>
        /// 网络接收速率（MB/s）
        /// </summary>
        public float NetworkReceiveRate { get; set; }
        
        /// <summary>
        /// 网络使用率（百分比）
        /// </summary>
        public float NetworkUsage { get; set; }
    }

    /// <summary>
    /// 性能监控类，负责收集和监控系统性能数据
    /// </summary>
    public class PerformanceMonitor : IDisposable
    {
        private PerformanceCounter? cpuCounter = null;
        private PerformanceCounter? memoryCounter = null;
        private PerformanceCounter? diskReadCounter = null;
        private PerformanceCounter? diskWriteCounter = null;
        private PerformanceCounter? networkSendCounter = null;
        private PerformanceCounter? networkReceiveCounter = null;
        private bool isDisposed = false;

        // 上一次获取的磁盘和网络数据，用于计算速率
        private float lastDiskReadBytes = 0;
        private float lastDiskWriteBytes = 0;
        private float lastNetworkSendBytes = 0;
        private float lastNetworkReceiveBytes = 0;
        private DateTime lastUpdateTime = DateTime.Now;

        /// <summary>
        /// 性能数据更新事件
        /// </summary>
        public event EventHandler<SystemPerformanceData>? PerformanceDataUpdated = null;

        /// <summary>
        /// 构造函数，初始化性能计数器
        /// </summary>
        public PerformanceMonitor()
        {
            try
            {
                // 初始化性能计数器
                cpuCounter = new PerformanceCounter("Processor", "% Processor Time", "_Total");
                memoryCounter = new PerformanceCounter("Memory", "Available MBytes");
                diskReadCounter = new PerformanceCounter("PhysicalDisk", "Disk Read Bytes/sec", "_Total");
                diskWriteCounter = new PerformanceCounter("PhysicalDisk", "Disk Write Bytes/sec", "_Total");
                networkSendCounter = new PerformanceCounter("Network Interface", "Bytes Sent/sec", "_Total");
                networkReceiveCounter = new PerformanceCounter("Network Interface", "Bytes Received/sec", "_Total");

                // 首次调用NextValue()返回0，这里调用一次以准备数据
                InitializeCounters();
                
                LogManager.LogInfo("性能监控模块初始化成功");
            }
            catch (Exception ex)
            {
                LogManager.LogError("初始化性能计数器失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 初始化计数器
        /// </summary>
        private void InitializeCounters()
        {
            try
            {
                cpuCounter?.NextValue();
                memoryCounter?.NextValue();
                lastDiskReadBytes = diskReadCounter?.NextValue() ?? 0;
                lastDiskWriteBytes = diskWriteCounter?.NextValue() ?? 0;
                lastNetworkSendBytes = networkSendCounter?.NextValue() ?? 0;
                lastNetworkReceiveBytes = networkReceiveCounter?.NextValue() ?? 0;
                lastUpdateTime = DateTime.Now;
            }
            catch (Exception ex)
            {
                LogManager.LogError("初始化计数器失败: " + ex.Message);
            }
        }

        /// <summary>
        /// GetPerformanceData方法作为GetCurrentPerformanceData的别名
        /// </summary>
        /// <returns>系统性能数据对象</returns>
        public SystemPerformanceData GetPerformanceData()
        {
            return GetCurrentPerformanceData();
        }

        /// <summary>
        /// 获取当前系统性能数据
        /// </summary>
        /// <returns>系统性能数据对象</returns>
        public SystemPerformanceData GetCurrentPerformanceData()
        {
            try
            {
                SystemPerformanceData data = new SystemPerformanceData();
                DateTime currentTime = DateTime.Now;
                TimeSpan timeDiff = currentTime - lastUpdateTime;
                float timeDiffSeconds = (float)timeDiff.TotalSeconds;

                // 计算CPU使用率
                data.CpuUsage = cpuCounter?.NextValue() ?? 0;

                // 获取内存信息
                data.AvailableMemory = memoryCounter?.NextValue() ?? 0;
                data.TotalMemory = GetTotalSystemMemory();
                data.MemoryUsage = data.TotalMemory > 0 ? 100 - (data.AvailableMemory / data.TotalMemory * 100) : 0;

                // 计算磁盘读写速率
                float currentDiskReadBytes = diskReadCounter?.NextValue() ?? 0;
                float currentDiskWriteBytes = diskWriteCounter?.NextValue() ?? 0;
                data.DiskReadRate = CalculateRate(currentDiskReadBytes, lastDiskReadBytes, timeDiffSeconds);
                data.DiskWriteRate = CalculateRate(currentDiskWriteBytes, lastDiskWriteBytes, timeDiffSeconds);

                // 计算网络收发速率
                float currentNetworkSendBytes = networkSendCounter?.NextValue() ?? 0;
                float currentNetworkReceiveBytes = networkReceiveCounter?.NextValue() ?? 0;
                data.NetworkSendRate = CalculateRate(currentNetworkSendBytes, lastNetworkSendBytes, timeDiffSeconds);
                data.NetworkReceiveRate = CalculateRate(currentNetworkReceiveBytes, lastNetworkReceiveBytes, timeDiffSeconds);

                // 更新上次值和时间
                lastDiskReadBytes = currentDiskReadBytes;
                lastDiskWriteBytes = currentDiskWriteBytes;
                lastNetworkSendBytes = currentNetworkSendBytes;
                lastNetworkReceiveBytes = currentNetworkReceiveBytes;
                lastUpdateTime = currentTime;

                return data;
            }
            catch (Exception ex)
            {
                LogManager.LogError("获取性能数据失败: " + ex.Message);
                return new SystemPerformanceData();
            }
        }

        /// <summary>
        /// 计算速率
        /// </summary>
        /// <param name="currentValue">当前值</param>
        /// <param name="lastValue">上次值</param>
        /// <param name="timeDiff">时间差（秒）</param>
        /// <returns>速率（MB/s）</returns>
        private float CalculateRate(float currentValue, float lastValue, float timeDiff)
        {
            if (timeDiff <= 0)
                return 0;

            // 计算字节每秒，然后转换为MB/s
            float bytesPerSecond = (currentValue - lastValue) / timeDiff;
            return bytesPerSecond / (1024 * 1024); // 转换为MB/s
        }

        /// <summary>
        /// 获取系统总内存（MB）
        /// </summary>
        /// <returns>系统总内存</returns>
        private float GetTotalSystemMemory()
        {
            try
            {
                using (var mc = new System.Management.ManagementClass("Win32_ComputerSystem"))
                {
                    var instances = mc.GetInstances();
                    foreach (var instance in instances)
                    {
                        ulong totalPhysicalMemory = Convert.ToUInt64(instance["TotalPhysicalMemory"]);
                        return (float)(totalPhysicalMemory / (1024 * 1024.0)); // 转换为MB
                    }
                }
            }
            catch (Exception ex)
            {
                LogManager.LogError("获取总内存失败: " + ex.Message);
            }
            return 0;
        }

        /// <summary>
        /// 启动性能监控
        /// </summary>
        public void StartMonitoring()
        {
            LogManager.LogInfo("性能监控已启动");
        }

        /// <summary>
        /// 停止性能监控
        /// </summary>
        public void StopMonitoring()
        {
            LogManager.LogInfo("性能监控已停止");
        }

        /// <summary>
        /// 触发性能数据更新事件
        /// </summary>
        protected virtual void OnPerformanceDataUpdated(SystemPerformanceData data)
        {
            PerformanceDataUpdated?.Invoke(this, data);
        }

        /// <summary>
        /// 释放资源
        /// </summary>
        public void Dispose()
        {
            Dispose(true);
            GC.SuppressFinalize(this);
        }

        /// <summary>
        /// 释放资源
        /// </summary>
        /// <param name="disposing">是否释放托管资源</param>
        protected virtual void Dispose(bool disposing)
        {
            if (!isDisposed)
            {
                if (disposing)
                {
                    // 释放托管资源
                    cpuCounter?.Dispose();
                    memoryCounter?.Dispose();
                    diskReadCounter?.Dispose();
                    diskWriteCounter?.Dispose();
                    networkSendCounter?.Dispose();
                    networkReceiveCounter?.Dispose();
                }
                isDisposed = true;
            }
        }
    }
}