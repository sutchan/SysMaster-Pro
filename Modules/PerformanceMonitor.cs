using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Threading.Tasks;
using System.Timers;

namespace SysMasterPro.Modules
{
    /// <summary>
    /// 性能监控告警类型枚举
    /// </summary>
    public enum AlertType
    {
        /// <summary>
        /// CPU使用率过高
        /// </summary>
        CpuUsage,
        
        /// <summary>
        /// 内存使用率过高
        /// </summary>
        MemoryUsage,
        
        /// <summary>
        /// 磁盘使用率过高
        /// </summary>
        DiskUsage,
        
        /// <summary>
        /// 网络使用率过高
        /// </summary>
        NetworkUsage
    }

    /// <summary>
    /// 性能监控告警事件参数
    /// </summary>
    public class PerformanceAlertEventArgs : EventArgs
    {
        /// <summary>
        /// 告警类型
        /// </summary>
        public AlertType AlertType { get; set; }
        
        /// <summary>
        /// 当前值
        /// </summary>
        public float CurrentValue { get; set; }
        
        /// <summary>
        /// 阈值
        /// </summary>
        public float ThresholdValue { get; set; }
        
        /// <summary>
        /// 告警时间
        /// </summary>
        public DateTime AlertTime { get; set; }
        
        /// <summary>
        /// 告警消息
        /// </summary>
        public string AlertMessage { get; set; }
    }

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
        
        /// <summary>
        /// 记录时间
        /// </summary>
        public DateTime RecordTime { get; set; }
        
        /// <summary>
        /// 构造函数
        /// </summary>
        public SystemPerformanceData()
        {
            RecordTime = DateTime.Now;
        }
    }
    
    /// <summary>
    /// 性能趋势分析结果类
    /// </summary>
    public class PerformanceTrend
    {
        /// <summary>
        /// CPU使用率趋势（百分比变化/分钟）
        /// </summary>
        public float CpuTrend { get; set; }
        
        /// <summary>
        /// 内存使用率趋势（百分比变化/分钟）
        /// </summary>
        public float MemoryTrend { get; set; }
        
        /// <summary>
        /// 磁盘使用率趋势（百分比变化/分钟）
        /// </summary>
        public float DiskTrend { get; set; }
        
        /// <summary>
        /// 网络使用率趋势（百分比变化/分钟）
        /// </summary>
        public float NetworkTrend { get; set; }
        
        /// <summary>
        /// 分析时间段
        /// </summary>
        public TimeSpan AnalysisPeriod { get; set; }
    }
    
    /// <summary>
    /// 性能预测结果类
    /// </summary>
    public class PerformancePrediction
    {
        /// <summary>
        /// 预测的CPU使用率（百分比）
        /// </summary>
        public float PredictedCpuUsage { get; set; }
        
        /// <summary>
        /// 预测的内存使用率（百分比）
        /// </summary>
        public float PredictedMemoryUsage { get; set; }
        
        /// <summary>
        /// 预测的磁盘使用率（百分比）
        /// </summary>
        public float PredictedDiskUsage { get; set; }
        
        /// <summary>
        /// 预测的网络使用率（百分比）
        /// </summary>
        public float PredictedNetworkUsage { get; set; }
        
        /// <summary>
        /// 预测时间点
        /// </summary>
        public DateTime PredictionTime { get; set; }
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
        
        // 历史性能数据列表
        private Queue<SystemPerformanceData> historicalPerformanceData = new Queue<SystemPerformanceData>();
        private const int MaxHistoryRecords = 300; // 最多保存300条记录（约5分钟数据，每秒钟记录一次）
        
        // 告警阈值
        private float cpuAlertThreshold = 90.0f; // CPU使用率告警阈值（百分比）
        private float memoryAlertThreshold = 85.0f; // 内存使用率告警阈值（百分比）
        private float diskAlertThreshold = 90.0f; // 磁盘使用率告警阈值（百分比）
        private float networkAlertThreshold = 90.0f; // 网络使用率告警阈值（百分比）
        
        // 告警检查定时器
        private System.Timers.Timer? alertCheckTimer = null;
        private const int AlertCheckInterval = 5000; // 告警检查间隔（毫秒）
        
        // 性能数据采集定时器
        private System.Timers.Timer? dataCollectionTimer = null;
        private const int DataCollectionInterval = 1000; // 数据采集间隔（毫秒）
        
        // 是否正在监控
        private bool isMonitoring = false;

        /// <summary>
        /// 性能数据更新事件
        /// </summary>
        public event EventHandler<SystemPerformanceData>? PerformanceDataUpdated = null;
        
        /// <summary>
        /// 性能告警事件
        /// </summary>
        public event EventHandler<PerformanceAlertEventArgs>? PerformanceAlertTriggered = null;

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
                
                // 初始化告警检查定时器
                alertCheckTimer = new System.Timers.Timer(AlertCheckInterval);
                alertCheckTimer.Elapsed += OnAlertCheckTimerElapsed;
                alertCheckTimer.AutoReset = true;
                
                // 初始化数据采集定时器
                dataCollectionTimer = new System.Timers.Timer(DataCollectionInterval);
                dataCollectionTimer.Elapsed += OnDataCollectionTimerElapsed;
                dataCollectionTimer.AutoReset = true;
                
                Modules.LogManager.LogInfo("性能监控模块初始化成功");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("初始化性能计数器失败: " + ex.Message);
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
                Modules.LogManager.LogError("初始化计数器失败: " + ex.Message);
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
                Modules.LogManager.LogError("获取性能数据失败: " + ex.Message);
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
                Modules.LogManager.LogError("获取总内存失败: " + ex.Message);
            }
            return 0;
        }

        /// <summary>
        /// 启动性能监控
        /// </summary>
        public void StartMonitoring()
        {
            try
            {
                if (!isMonitoring)
                {
                    dataCollectionTimer?.Start();
                    alertCheckTimer?.Start();
                    isMonitoring = true;
                    Modules.LogManager.LogInfo("性能监控已启动");
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("启动性能监控失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 停止性能监控
        /// </summary>
        public void StopMonitoring()
        {
            try
            {
                if (isMonitoring)
                {
                    dataCollectionTimer?.Stop();
                    alertCheckTimer?.Stop();
                    isMonitoring = false;
                    Modules.LogManager.LogInfo("性能监控已停止");
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("停止性能监控失败: " + ex.Message);
            }
        }
        
        /// <summary>
        /// 数据采集定时器触发事件
        /// </summary>
        private void OnDataCollectionTimerElapsed(object sender, ElapsedEventArgs e)
        {
            try
            {
                var performanceData = GetCurrentPerformanceData();
                AddHistoricalData(performanceData);
                OnPerformanceDataUpdated(performanceData);
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("采集性能数据时发生错误: " + ex.Message);
            }
        }
        
        /// <summary>
        /// 告警检查定时器触发事件
        /// </summary>
        private void OnAlertCheckTimerElapsed(object sender, ElapsedEventArgs e)
        {
            try
            {
                CheckPerformanceAlerts();
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("检查性能告警时发生错误: " + ex.Message);
            }
        }
        
        /// <summary>
        /// 添加历史性能数据
        /// </summary>
        /// <param name="data">性能数据</param>
        private void AddHistoricalData(SystemPerformanceData data)
        {
            lock (historicalPerformanceData)
            {
                historicalPerformanceData.Enqueue(data);
                
                // 保持历史数据数量不超过最大记录数
                while (historicalPerformanceData.Count > MaxHistoryRecords)
                {
                    historicalPerformanceData.Dequeue();
                }
            }
        }
        
        /// <summary>
        /// 获取历史性能数据
        /// </summary>
        /// <returns>历史性能数据列表</returns>
        public List<SystemPerformanceData> GetHistoricalPerformanceData()
        {
            lock (historicalPerformanceData)
            {
                return historicalPerformanceData.ToList();
            }
        }
        
        /// <summary>
        /// 获取指定时间段内的历史性能数据
        /// </summary>
        /// <param name="timeSpan">时间段</param>
        /// <returns>指定时间段内的历史性能数据</returns>
        public List<SystemPerformanceData> GetHistoricalPerformanceData(TimeSpan timeSpan)
        {
            DateTime startTime = DateTime.Now - timeSpan;
            lock (historicalPerformanceData)
            {
                return historicalPerformanceData.Where(d => d.RecordTime >= startTime).ToList();
            }
        }
        
        /// <summary>
        /// 设置告警阈值
        /// </summary>
        /// <param name="cpuThreshold">CPU使用率阈值（百分比）</param>
        /// <param name="memoryThreshold">内存使用率阈值（百分比）</param>
        /// <param name="diskThreshold">磁盘使用率阈值（百分比）</param>
        /// <param name="networkThreshold">网络使用率阈值（百分比）</param>
        public void SetAlertThresholds(float cpuThreshold, float memoryThreshold, float diskThreshold, float networkThreshold)
        {
            try
            {
                cpuAlertThreshold = Math.Max(0, Math.Min(100, cpuThreshold));
                memoryAlertThreshold = Math.Max(0, Math.Min(100, memoryThreshold));
                diskAlertThreshold = Math.Max(0, Math.Min(100, diskThreshold));
                networkAlertThreshold = Math.Max(0, Math.Min(100, networkThreshold));
                
                Modules.LogManager.LogInfo("性能监控告警阈值已更新");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("设置告警阈值失败: " + ex.Message);
            }
        }
        
        /// <summary>
        /// 获取告警阈值
        /// </summary>
        /// <returns>告警阈值元组</returns>
        public (float cpuThreshold, float memoryThreshold, float diskThreshold, float networkThreshold) GetAlertThresholds()
        {
            return (cpuAlertThreshold, memoryAlertThreshold, diskAlertThreshold, networkAlertThreshold);
        }
        
        /// <summary>
        /// 检查性能告警
        /// </summary>
        private void CheckPerformanceAlerts()
        {
            try
            {
                var performanceData = GetCurrentPerformanceData();
                
                // 检查CPU使用率告警
                if (performanceData.CpuUsage >= cpuAlertThreshold)
                {
                    TriggerAlert(AlertType.CpuUsage, performanceData.CpuUsage, cpuAlertThreshold,
                        $"CPU使用率过高: {performanceData.CpuUsage:F1}%（阈值: {cpuAlertThreshold}%）");
                }
                
                // 检查内存使用率告警
                if (performanceData.MemoryUsage >= memoryAlertThreshold)
                {
                    TriggerAlert(AlertType.MemoryUsage, performanceData.MemoryUsage, memoryAlertThreshold,
                        $"内存使用率过高: {performanceData.MemoryUsage:F1}%（阈值: {memoryAlertThreshold}%）");
                }
                
                // 检查磁盘使用率告警
                if (performanceData.DiskUsage >= diskAlertThreshold)
                {
                    TriggerAlert(AlertType.DiskUsage, performanceData.DiskUsage, diskAlertThreshold,
                        $"磁盘使用率过高: {performanceData.DiskUsage:F1}%（阈值: {diskAlertThreshold}%）");
                }
                
                // 检查网络使用率告警
                if (performanceData.NetworkUsage >= networkAlertThreshold)
                {
                    TriggerAlert(AlertType.NetworkUsage, performanceData.NetworkUsage, networkAlertThreshold,
                        $"网络使用率过高: {performanceData.NetworkUsage:F1}%（阈值: {networkAlertThreshold}%）");
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("检查性能告警时出错: " + ex.Message);
            }
        }
        
        /// <summary>
        /// 触发性能告警
        /// </summary>
        /// <param name="alertType">告警类型</param>
        /// <param name="currentValue">当前值</param>
        /// <param name="thresholdValue">阈值</param>
        /// <param name="message">告警消息</param>
        private void TriggerAlert(AlertType alertType, float currentValue, float thresholdValue, string message)
        {
            try
            {
                var alertArgs = new PerformanceAlertEventArgs
                {
                    AlertType = alertType,
                    CurrentValue = currentValue,
                    ThresholdValue = thresholdValue,
                    AlertTime = DateTime.Now,
                    AlertMessage = message
                };
                
                Modules.LogManager.LogWarning(message);
                PerformanceAlertTriggered?.Invoke(this, alertArgs);
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("触发性能告警时出错: " + ex.Message);
            }
        }
        
        /// <summary>
        /// 分析性能趋势
        /// </summary>
        /// <param name="analysisPeriod">分析时间段</param>
        /// <returns>性能趋势分析结果</returns>
        public PerformanceTrend AnalyzePerformanceTrend(TimeSpan analysisPeriod)
        {
            try
            {
                var trend = new PerformanceTrend { AnalysisPeriod = analysisPeriod };
                var historicalData = GetHistoricalPerformanceData(analysisPeriod);
                
                if (historicalData.Count < 2)
                {
                    return trend; // 数据不足，返回默认趋势
                }
                
                // 按时间排序
                var sortedData = historicalData.OrderBy(d => d.RecordTime).ToList();
                var firstData = sortedData.First();
                var lastData = sortedData.Last();
                
                // 计算时间差（分钟）
                float minutesDiff = (float)(lastData.RecordTime - firstData.RecordTime).TotalMinutes;
                
                if (minutesDiff > 0)
                {
                    // 计算各指标趋势（百分比变化/分钟）
                    trend.CpuTrend = (lastData.CpuUsage - firstData.CpuUsage) / minutesDiff;
                    trend.MemoryTrend = (lastData.MemoryUsage - firstData.MemoryUsage) / minutesDiff;
                    trend.DiskTrend = (lastData.DiskUsage - firstData.DiskUsage) / minutesDiff;
                    trend.NetworkTrend = (lastData.NetworkUsage - firstData.NetworkUsage) / minutesDiff;
                }
                
                return trend;
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("分析性能趋势时出错: " + ex.Message);
                return new PerformanceTrend();
            }
        }
        
        /// <summary>
        /// 预测未来性能
        /// </summary>
        /// <param name="predictionTime">预测时间点</param>
        /// <returns>性能预测结果</returns>
        public PerformancePrediction PredictPerformance(DateTime predictionTime)
        {
            try
            {
                var prediction = new PerformancePrediction { PredictionTime = predictionTime };
                
                // 使用最近10分钟的数据进行趋势分析
                var trend = AnalyzePerformanceTrend(TimeSpan.FromMinutes(10));
                
                // 计算从现在到预测时间点的分钟数
                float minutesToPrediction = (float)(predictionTime - DateTime.Now).TotalMinutes;
                
                if (minutesToPrediction <= 0)
                {
                    return prediction; // 预测时间小于当前时间，返回默认预测
                }
                
                // 获取当前性能数据
                var currentData = GetCurrentPerformanceData();
                
                // 基于趋势预测未来性能
                prediction.PredictedCpuUsage = Math.Max(0, Math.Min(100, currentData.CpuUsage + (trend.CpuTrend * minutesToPrediction)));
                prediction.PredictedMemoryUsage = Math.Max(0, Math.Min(100, currentData.MemoryUsage + (trend.MemoryTrend * minutesToPrediction)));
                prediction.PredictedDiskUsage = Math.Max(0, Math.Min(100, currentData.DiskUsage + (trend.DiskTrend * minutesToPrediction)));
                prediction.PredictedNetworkUsage = Math.Max(0, Math.Min(100, currentData.NetworkUsage + (trend.NetworkTrend * minutesToPrediction)));
                
                return prediction;
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("预测性能时出错: " + ex.Message);
                return new PerformancePrediction();
            }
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
                    
                    alertCheckTimer?.Stop();
                    alertCheckTimer?.Dispose();
                    
                    dataCollectionTimer?.Stop();
                    dataCollectionTimer?.Dispose();
                }
                isDisposed = true;
            }
        }
        
        /// <summary>
        /// 析构函数
        /// </summary>
        ~PerformanceMonitor()
        {
            Dispose(false);
        }
    }
}