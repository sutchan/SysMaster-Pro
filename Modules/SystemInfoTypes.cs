using System;
using System.Collections.Generic;

namespace SysMasterPro.Modules
{
    /// <summary>
    /// 操作系统信息类
    /// </summary>
    public class OSInfo
    {
        /// <summary>
        /// 操作系统名称
        /// </summary>
        public string Name { get; set; } = string.Empty;
        
        /// <summary>
        /// 操作系统版本
        /// </summary>
        public string Version { get; set; } = string.Empty;
        
        /// <summary>
        /// 操作系统构建号
        /// </summary>
        public string BuildNumber { get; set; } = string.Empty;
        
        /// <summary>
        /// 系统架构
        /// </summary>
        public string Architecture { get; set; } = string.Empty;
        
        /// <summary>
        /// 上次启动时间
        /// </summary>
        public DateTime LastBootTime { get; set; } = DateTime.MinValue;
    }
    
    /// <summary>
    /// 硬件信息类
    /// </summary>
    public class HardwareInfo
    {
        /// <summary>
        /// CPU信息
        /// </summary>
        public string CPU { get; set; } = string.Empty;
        
        /// <summary>
        /// CPU名称
        /// </summary>
        public string CPUName { get; set; } = string.Empty;
        
        /// <summary>
        /// CPU核心数
        /// </summary>
        public int CPUCores { get; set; }
        
        /// <summary>
        /// CPU逻辑处理器数
        /// </summary>
        public int CPULogicalProcessors { get; set; }
        
        /// <summary>
        /// 主板信息
        /// </summary>
        public string Motherboard { get; set; } = string.Empty;
        
        /// <summary>
        /// 总内存大小（GB）
        /// </summary>
        public float TotalMemoryGB { get; set; }
        
        /// <summary>
        /// 显卡信息
        /// </summary>
        public string GPU { get; set; } = string.Empty;
        
        /// <summary>
        /// 硬盘总容量（GB）
        /// </summary>
        public float TotalDiskSpaceGB { get; set; }
        
        /// <summary>
        /// 已用硬盘空间（GB）
        /// </summary>
        public float UsedDiskSpaceGB { get; set; }
        
        /// <summary>
        /// 系统类型
        /// </summary>
        public string SystemType { get; set; } = string.Empty;
        
        /// <summary>
        /// BIOS版本
        /// </summary>
        public string BIOSVersion { get; set; } = string.Empty;
        
        /// <summary>
        /// 磁盘列表
        /// </summary>
        public List<DiskInfo> Disks { get; set; } = new List<DiskInfo>();
    }
    
    /// <summary>
    /// 磁盘信息类
    /// </summary>
    public class DiskInfo
    {
        /// <summary>
        /// 磁盘型号
        /// </summary>
        public string Model { get; set; } = string.Empty;
        
        /// <summary>
        /// 接口类型
        /// </summary>
        public string InterfaceType { get; set; } = string.Empty;
        
        /// <summary>
        /// 磁盘大小（GB）
        /// </summary>
        public double SizeGB { get; set; }
    }
    
    /// <summary>
    /// 软件信息类
    /// </summary>
    public class SoftwareInfo
    {
        /// <summary>
        /// 操作系统名称
        /// </summary>
        public string OSName { get; set; } = string.Empty;
        
        /// <summary>
        /// 操作系统版本
        /// </summary>
        public string OSVersion { get; set; } = string.Empty;
        
        /// <summary>
        /// 操作系统制造商
        /// </summary>
        public string OSTManufacturer { get; set; } = string.Empty;
        
        /// <summary>
        /// 已安装软件列表
        /// </summary>
        public List<SoftwareItem> InstalledSoftware { get; set; } = new List<SoftwareItem>();
    }
    
    /// <summary>
    /// 软件项类
    /// </summary>
    public class SoftwareItem
    {
        /// <summary>
        /// 软件名称
        /// </summary>
        public string Name { get; set; } = string.Empty;
        
        /// <summary>
        /// 软件版本
        /// </summary>
        public string Version { get; set; } = string.Empty;
        
        /// <summary>
        /// 软件发布者
        /// </summary>
        public string Publisher { get; set; } = string.Empty;
    }
    
    /// <summary>
    /// 网络信息类
    /// </summary>
    public class NetworkInfo
    {
        /// <summary>
        /// 网络适配器列表
        /// </summary>
        public List<NetworkAdapter> NetworkAdapters { get; set; } = new List<NetworkAdapter>();
    }
    
    /// <summary>
    /// 网络适配器类
    /// </summary>
    public class NetworkAdapter
    {
        /// <summary>
        /// 适配器名称
        /// </summary>
        public string Name { get; set; } = string.Empty;
        
        /// <summary>
        /// IP地址列表
        /// </summary>
        public List<string> IPAddresses { get; set; } = new List<string>();
        
        /// <summary>
        /// 子网掩码
        /// </summary>
        public string? SubnetMask { get; set; }
        
        /// <summary>
        /// 默认网关
        /// </summary>
        public string? DefaultGateway { get; set; }
    }
    
    /// <summary>
    /// 系统信息主类
    /// </summary>
    public class SystemInfo
    {
        /// <summary>
        /// 操作系统信息
        /// </summary>
        public OSInfo OSInfo { get; set; }

        /// <summary>
        /// 硬件信息
        /// </summary>
        public HardwareInfo HardwareInfo { get; set; }
        
        /// <summary>
        /// 软件信息
        /// </summary>
        public SoftwareInfo SoftwareInfo { get; set; }
        
        /// <summary>
        /// 网络信息
        /// </summary>
        public NetworkInfo NetworkInfo { get; set; }

        /// <summary>
        /// 构造函数
        /// </summary>
        public SystemInfo()
        {
            OSInfo = new OSInfo();
            HardwareInfo = new HardwareInfo();
            SoftwareInfo = new SoftwareInfo();
            NetworkInfo = new NetworkInfo();
        }
    }
}