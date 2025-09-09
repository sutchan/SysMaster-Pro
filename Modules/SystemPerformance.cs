using System;

namespace SysMasterPro.Modules
{
    /// <summary>
    /// 系统性能信息类，用于存储系统各项性能指标
    /// </summary>
    public class SystemPerformance
    {
        /// <summary>
        /// CPU使用率（百分比）
        /// </summary>
        public double CpuUsage { get; set; }
        
        /// <summary>
        /// 总物理内存（MB）
        /// </summary>
        public long TotalMemory { get; set; }
        
        /// <summary>
        /// 可用物理内存（MB）
        /// </summary>
        public long AvailableMemory { get; set; }
        
        /// <summary>
        /// 磁盘读取速率（MB/s）
        /// </summary>
        public double DiskReadRate { get; set; }
        
        /// <summary>
        /// 磁盘写入速率（MB/s）
        /// </summary>
        public double DiskWriteRate { get; set; }
        
        /// <summary>
        /// 网络发送速率（KB/s）
        /// </summary>
        public double NetworkSendRate { get; set; }
        
        /// <summary>
        /// 网络接收速率（KB/s）
        /// </summary>
        public double NetworkReceiveRate { get; set; }
        
        /// <summary>
        /// 数据采集时间戳
        /// </summary>
        public DateTime Timestamp { get; set; }
    }
}