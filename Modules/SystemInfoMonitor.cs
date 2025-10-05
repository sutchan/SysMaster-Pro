using System;
using System.Collections.Generic;
using System.Management;
using System.Net.NetworkInformation;
using System.Linq;

namespace SysMasterPro.Modules
{
    /// <summary>
    /// 系统信息监视器类，负责收集和提供系统信息
    /// </summary>
    public class SystemInfoMonitor
    {
        /// <summary>
        /// 获取完整的系统信息
        /// </summary>
        /// <returns>系统信息对象</returns>
        public SystemInfo GetSystemInfo()
        {
            try
            {
                SystemInfo systemInfo = new SystemInfo();
                
                // 收集操作系统信息
                CollectOSInfo(systemInfo.OSInfo);
                
                // 收集硬件信息
                CollectHardwareInfo(systemInfo.HardwareInfo);
                
                // 收集软件信息
                CollectSoftwareInfo(systemInfo.SoftwareInfo);
                
                // 收集网络信息
                CollectNetworkInfo(systemInfo.NetworkInfo);
                
                return systemInfo;
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("获取系统信息失败: " + ex.Message);
                return new SystemInfo(); // 返回空的系统信息对象
            }
        }
        
        /// <summary>
        /// 收集操作系统信息
        /// </summary>
        private void CollectOSInfo(OSInfo osInfo)
        {
            try
            {
                using (ManagementObjectSearcher searcher = new ManagementObjectSearcher("SELECT * FROM Win32_OperatingSystem"))
                {
                    foreach (ManagementObject os in searcher.Get())
                    {
                        osInfo.Name = os["Caption"]?.ToString() ?? "未知";
                        osInfo.Version = os["Version"]?.ToString() ?? "未知";
                        osInfo.BuildNumber = os["BuildNumber"]?.ToString() ?? "未知";
                        osInfo.Architecture = Environment.Is64BitOperatingSystem ? "64位" : "32位";
                        
                        // 计算启动时间
                        DateTime bootTime = ManagementDateTimeConverter.ToDateTime(os["LastBootUpTime"]?.ToString() ?? "");
                        osInfo.LastBootTime = bootTime;
                        
                        break;
                    }
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("收集操作系统信息失败: " + ex.Message);
            }
        }
        
        /// <summary>
        /// 收集硬件信息
        /// </summary>
        private void CollectHardwareInfo(HardwareInfo hardwareInfo)
        {
            try
            {
                // 获取CPU信息
                using (ManagementObjectSearcher cpuSearcher = new ManagementObjectSearcher("SELECT * FROM Win32_Processor"))
                {
                    foreach (ManagementObject cpu in cpuSearcher.Get())
                    {
                        hardwareInfo.CPUName = cpu["Name"]?.ToString() ?? "未知";
                        hardwareInfo.CPUCores = Convert.ToInt32(cpu["NumberOfCores"] ?? 0);
                        hardwareInfo.CPULogicalProcessors = Convert.ToInt32(cpu["NumberOfLogicalProcessors"] ?? 0);
                        break;
                    }
                }
                
                // 获取内存信息
                using (ManagementObjectSearcher memorySearcher = new ManagementObjectSearcher("SELECT * FROM Win32_ComputerSystem"))
                {
                    foreach (ManagementObject system in memorySearcher.Get())
                    {
                        ulong totalPhysicalMemory = Convert.ToUInt64(system["TotalPhysicalMemory"] ?? 0);
                        hardwareInfo.TotalMemoryGB = (float)Math.Round(totalPhysicalMemory / 1024.0 / 1024.0 / 1024.0, 2); // 显式转换为float类型
                        break;
                    }
                }
                
                // 获取磁盘信息
                using (ManagementObjectSearcher diskSearcher = new ManagementObjectSearcher("SELECT * FROM Win32_DiskDrive"))
                {
                    hardwareInfo.Disks = new List<DiskInfo>();
                    foreach (ManagementObject disk in diskSearcher.Get())
                    {
                        DiskInfo diskInfo = new DiskInfo();
                        diskInfo.Model = disk["Model"]?.ToString() ?? "未知";
                        diskInfo.InterfaceType = disk["InterfaceType"]?.ToString() ?? "未知";
                        
                        ulong diskSize = Convert.ToUInt64(disk["Size"] ?? 0);
                        diskInfo.SizeGB = Math.Round(diskSize / 1024.0 / 1024.0 / 1024.0, 2);
                        
                        hardwareInfo.Disks.Add(diskInfo);
                    }
                }
                
                // 获取主板信息
                using (ManagementObjectSearcher boardSearcher = new ManagementObjectSearcher("SELECT * FROM Win32_BaseBoard"))
                {
                    foreach (ManagementObject board in boardSearcher.Get())
                    {
                        hardwareInfo.Motherboard = board["Manufacturer"]?.ToString() + " " + board["Product"]?.ToString();
                        break;
                    }
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("收集硬件信息失败: " + ex.Message);
            }
        }
        
        /// <summary>
        /// 收集软件信息
        /// </summary>
        private void CollectSoftwareInfo(SoftwareInfo softwareInfo)
        {
            try
            {
                softwareInfo.InstalledSoftware = new List<SoftwareItem>();
                
                // 注意：获取已安装软件的完整列表可能需要管理员权限
                // 这里只添加一些示例数据
                
                // 添加示例软件
                softwareInfo.InstalledSoftware.Add(new SoftwareItem { Name = "SysMaster Pro", Version = "1.0.0", Publisher = "SutChan" });
                softwareInfo.InstalledSoftware.Add(new SoftwareItem { Name = ".NET Runtime", Version = "6.0", Publisher = "Microsoft" });
                softwareInfo.InstalledSoftware.Add(new SoftwareItem { Name = "Windows 10 SDK", Version = "2004", Publisher = "Microsoft" });
                
                // 实际应用中可能需要从注册表或WMI查询更多软件信息
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("收集软件信息失败: " + ex.Message);
            }
        }
        
        /// <summary>
        /// 收集网络信息
        /// </summary>
        private void CollectNetworkInfo(NetworkInfo networkInfo)
        {
            try
            {
                networkInfo.NetworkAdapters = new List<NetworkAdapter>();
                
                // 获取所有网络适配器
                foreach (NetworkInterface adapter in NetworkInterface.GetAllNetworkInterfaces())
                {
                    // 跳过未连接和环回接口
                    if (adapter.OperationalStatus != OperationalStatus.Up || 
                        adapter.NetworkInterfaceType == NetworkInterfaceType.Loopback)
                    {
                        continue;
                    }
                    
                    NetworkAdapter networkAdapter = new NetworkAdapter();
                    networkAdapter.Name = adapter.Name;
                    networkAdapter.IPAddresses = new List<string>();
                    
                    // 获取IP地址
                    foreach (UnicastIPAddressInformation ipInfo in adapter.GetIPProperties().UnicastAddresses)
                    {
                        if (ipInfo.Address.AddressFamily == System.Net.Sockets.AddressFamily.InterNetwork)
                        {
                            networkAdapter.IPAddresses.Add(ipInfo.Address.ToString());
                            networkAdapter.SubnetMask = ipInfo.IPv4Mask?.ToString();
                        }
                    }
                    
                    // 获取默认网关
                    var gateways = adapter.GetIPProperties().GatewayAddresses;
                    if (gateways.Count > 0)
                    {
                        networkAdapter.DefaultGateway = gateways[0].Address.ToString();
                    }
                    
                    networkInfo.NetworkAdapters.Add(networkAdapter);
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("收集网络信息失败: " + ex.Message);
            }
        }
    }
}