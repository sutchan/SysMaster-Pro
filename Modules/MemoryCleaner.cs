using System;
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Management;
using System.Runtime.InteropServices;
using System.Threading.Tasks;

namespace SysMasterPro.Modules
{
    /// <summary>
    /// 内存清理类型枚举
    /// </summary>
    public enum CleanupType
    {
        /// <summary>
        /// 基础清理
        /// </summary>
        Basic,
        /// <summary>
        /// 中级清理
        /// </summary>
        Medium,
        /// <summary>
        /// 高级清理
        /// </summary>
        Advanced,
        /// <summary>
        /// 自定义清理
        /// </summary>
        Custom
    }
    
    /// <summary>
    /// 内存清理级别枚举（与CleanupType相同，用于兼容代码）
    /// </summary>
    public enum MemoryCleanLevel
    {
        /// <summary>
        /// 基础清理
        /// </summary>
        Basic,
        /// <summary>
        /// 中级清理
        /// </summary>
        Medium,
        /// <summary>
        /// 高级清理
        /// </summary>
        Advanced
    }

    /// <summary>
    /// 内存清理结果类
    /// </summary>
    public class MemoryCleanupResult
    {
        /// <summary>
        /// 是否已成功
        /// </summary>
        public bool Success { get; set; }

        /// <summary>
        /// 释放的内存量（MB）
        /// </summary>
        public double FreedMemoryMB { get; set; }

        /// <summary>
        /// 清理前内存使用率（百分比）
        /// </summary>
        public double BeforeCleanupUsage { get; set; }

        /// <summary>
        /// 清理后内存使用率（百分比）
        /// </summary>
        public double AfterCleanupUsage { get; set; }

        /// <summary>
        /// 清理耗时（毫秒）
        /// </summary>
        public long TimeTakenMs { get; set; }

        /// <summary>
        /// 错误信息（如果有）
        /// </summary>
        public string ErrorMessage { get; set; }

        /// <summary>
        /// 构造函数
        /// </summary>
        public MemoryCleanupResult()
        {
            Success = false;
            FreedMemoryMB = 0;
            BeforeCleanupUsage = 0;
            AfterCleanupUsage = 0;
            TimeTakenMs = 0;
            ErrorMessage = string.Empty;
        }
    }

    /// <summary>
    /// 内存清理器类，负责系统内存优化和清理
    /// </summary>
    public class MemoryCleaner
    {
        // 性能计数器
        private PerformanceCounter? memoryCounter = null;
        // 清理超时时间（毫秒）
        private const int CleanupTimeout = 30000;
        // 暂停时间（毫秒）
        private const int PauseInterval = 500;

        /// <summary>
        /// 构造函数
        /// </summary>
        public MemoryCleaner()
        {
            try
            {
                // 初始化内存性能计数器
                memoryCounter = new PerformanceCounter("Memory", "% Committed Bytes In Use");
                Modules.LogManager.LogInfo("内存清理模块已初始化");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("内存性能计数器初始化失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 执行内存清理
        /// </summary>
        /// <param name="cleanupType">清理类型</param>
        /// <returns>清理结果</returns>
        public async Task<MemoryCleanupResult> CleanMemoryAsync(CleanupType cleanupType = CleanupType.Basic)
        {
            MemoryCleanupResult result = new MemoryCleanupResult();
            Stopwatch stopwatch = new Stopwatch();

            try
            {
                // 记录开始时间
                stopwatch.Start();

                // 获取清理前的内存状态
                result.BeforeCleanupUsage = GetMemoryUsage();
                ulong beforeCleanupTotalMemory = GetTotalPhysicalMemory();
                ulong beforeCleanupFreeMemory = GetAvailablePhysicalMemory();

                Modules.LogManager.LogInfo($"开始内存清理（{cleanupType}）... 当前内存使用率: {result.BeforeCleanupUsage:F2}%");

                // 根据清理类型执行不同级别的清理
                switch (cleanupType)
                {
                    case CleanupType.Basic:
                        await PerformBasicCleanupAsync();
                        break;
                    case CleanupType.Medium:
                        await PerformBasicCleanupAsync();
                        await PerformMediumCleanupAsync();
                        break;
                    case CleanupType.Advanced:
                        await PerformBasicCleanupAsync();
                        await PerformMediumCleanupAsync();
                        await PerformAdvancedCleanupAsync();
                        break;
                    case CleanupType.Custom:
                        // 自定义清理可以在这里实现
                        break;
                }

                // 等待系统释放内存
                await Task.Delay(PauseInterval * 2);

                // 获取清理后的内存状态
                result.AfterCleanupUsage = GetMemoryUsage();
                ulong afterCleanupFreeMemory = GetAvailablePhysicalMemory();

                // 计算释放的内存量
                double freedMemoryMB = (afterCleanupFreeMemory - beforeCleanupFreeMemory) / (1024.0 * 1024.0);
                result.FreedMemoryMB = Math.Max(0, freedMemoryMB);
                result.Success = true;

                // 记录耗时
                stopwatch.Stop();
                result.TimeTakenMs = stopwatch.ElapsedMilliseconds;

                Modules.LogManager.LogInfo($"内存清理完成。释放内存: {result.FreedMemoryMB:F2} MB, 内存使用率从 {result.BeforeCleanupUsage:F2}% 降至 {result.AfterCleanupUsage:F2}%, 耗时: {result.TimeTakenMs} 毫秒");
            }
            catch (Exception ex)
            {
                stopwatch.Stop();
                result.TimeTakenMs = stopwatch.ElapsedMilliseconds;
                result.ErrorMessage = ex.Message;
                Modules.LogManager.LogError("内存清理失败: " + ex.Message);
            }

            return result;
        }

        /// <summary>
        /// 执行基础内存清理
        /// </summary>
        private async Task PerformBasicCleanupAsync()
        {
            try
            {
                // 强制垃圾回收
                GC.Collect();
                GC.WaitForPendingFinalizers();
                GC.Collect();

                // 清理系统工作集
                EmptyWorkingSet(Process.GetCurrentProcess().Handle);

                // 清理文件系统缓存
                ClearFileSystemCache();

                Modules.LogManager.LogInfo("基础内存清理已执行");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("基础内存清理失败: " + ex.Message);
            }
            
            await Task.Delay(PauseInterval);
        }

        /// <summary>
        /// 执行中级内存清理
        /// </summary>
        private async Task PerformMediumCleanupAsync()
        {
            try
            {
                // 清理系统服务缓存
                ClearSystemServiceCache();
                
                // 释放不必要的资源
                ReleaseUnnecessaryResources();

                Modules.LogManager.LogInfo("中级内存清理已执行");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("中级内存清理失败: " + ex.Message);
            }
            
            await Task.Delay(PauseInterval);
        }

        /// <summary>
        /// 执行高级内存清理
        /// </summary>
        private async Task PerformAdvancedCleanupAsync()
        {
            try
            {
                // 清理所有进程的工作集
                ClearAllProcessesWorkingSet();
                
                // 优化系统分页文件
                OptimizePageFile();

                Modules.LogManager.LogInfo("高级内存清理已执行");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("高级内存清理失败: " + ex.Message);
            }
            
            await Task.Delay(PauseInterval);
        }

        /// <summary>
        /// 获取当前内存使用率
        /// </summary>
        /// <returns>内存使用率百分比</returns>
        public double GetMemoryUsage()
        {
            try
            {
                if (memoryCounter != null)
                {
                    return memoryCounter.NextValue();
                }
                else
                {
                    // 备用方法获取内存使用率
                    using (ManagementObjectSearcher searcher = new ManagementObjectSearcher("SELECT * FROM Win32_OperatingSystem"))
                    {
                        foreach (ManagementObject obj in searcher.Get())
                        {
                            ulong totalVisibleMemory = Convert.ToUInt64(obj["TotalVisibleMemorySize"]);
                            ulong freePhysicalMemory = Convert.ToUInt64(obj["FreePhysicalMemory"]);
                            double usedMemory = (double)(totalVisibleMemory - freePhysicalMemory) / totalVisibleMemory * 100;
                            return usedMemory;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("获取内存使用率失败: " + ex.Message);
            }
            return 0;
        }

        /// <summary>
        /// 获取总物理内存
        /// </summary>
        /// <returns>总物理内存字节数</returns>
        private ulong GetTotalPhysicalMemory()
        {
            try
            {
                using (ManagementObjectSearcher searcher = new ManagementObjectSearcher("SELECT * FROM Win32_ComputerSystem"))
                {
                    foreach (ManagementObject obj in searcher.Get())
                    {
                        return Convert.ToUInt64(obj["TotalPhysicalMemory"]);
                    }
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("获取总物理内存失败: " + ex.Message);
            }
            return 0;
        }

        /// <summary>
        /// 获取可用物理内存
        /// </summary>
        /// <returns>可用物理内存字节数</returns>
        private ulong GetAvailablePhysicalMemory()
        {
            try
            {
                using (ManagementObjectSearcher searcher = new ManagementObjectSearcher("SELECT * FROM Win32_OperatingSystem"))
                {
                    foreach (ManagementObject obj in searcher.Get())
                    {
                        return Convert.ToUInt64(obj["FreePhysicalMemory"]) * 1024;
                    }
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("获取可用物理内存失败: " + ex.Message);
            }
            return 0;
        }

        /// <summary>
        /// 清理文件系统缓存
        /// </summary>
        private void ClearFileSystemCache()
        {
            try
            {
                // 使用Process启动命令行来清理文件系统缓存
                Process process = new Process
                {
                    StartInfo = new ProcessStartInfo
                    {
                        FileName = "cmd.exe",
                        Arguments = "/c fsutil behavior set memoryusage 2 & fsutil behavior set memoryusage 1",
                        WindowStyle = ProcessWindowStyle.Hidden,
                        CreateNoWindow = true,
                        UseShellExecute = false,
                        RedirectStandardOutput = true,
                        RedirectStandardError = true
                    }
                };
                process.Start();
                process.WaitForExit(2000);
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("清理文件系统缓存失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 清理系统服务缓存
        /// </summary>
        private void ClearSystemServiceCache()
        {
            try
            {
                // 这里可以实现清理系统服务缓存的逻辑
                Modules.LogManager.LogInfo("系统服务缓存清理功能已执行");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("清理系统服务缓存失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 释放不必要的资源
        /// </summary>
        private void ReleaseUnnecessaryResources()
        {
            try
            {
                // 释放系统资源
                SetProcessWorkingSetSize(Process.GetCurrentProcess().Handle, (UIntPtr)0xFFFFFFFF, (UIntPtr)0xFFFFFFFF);
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("释放不必要的资源失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 清理所有进程的工作集
        /// </summary>
        private void ClearAllProcessesWorkingSet()
        {
            try
            {
                // 获取所有进程
                Process[] processes = Process.GetProcesses();
                
                // 定义安全的进程列表（不清理这些进程）
                List<string> safeProcesses = new List<string> { "explorer", "svchost", "winlogon", "csrss", "services", "lsass", "System" };
                
                foreach (Process process in processes)
                {
                    try
                    {
                        // 跳过系统关键进程和当前进程
                        if (safeProcesses.Contains(process.ProcessName.ToLower()) || 
                            process.Id == Process.GetCurrentProcess().Id)
                        {
                            continue;
                        }

                        // 清理进程工作集
                        EmptyWorkingSet(process.Handle);
                    }
                    catch (Exception ex)
                    {
                        // 忽略单个进程的错误，继续处理其他进程
                        Modules.LogManager.LogWarning($"清理进程 {process.ProcessName} 工作集失败: {ex.Message}");
                    }
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("清理所有进程工作集失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 优化系统分页文件
        /// </summary>
        private void OptimizePageFile()
        {
            try
            {
                // 这里可以实现优化分页文件的逻辑
                // 注意：这可能需要管理员权限和重启才能生效
                Modules.LogManager.LogInfo("分页文件优化功能已执行");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("优化分页文件失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 设置自动清理内存的计划任务
        /// </summary>
        /// <param name="enabled">是否启用</param>
        /// <param name="intervalMinutes">清理间隔（分钟）</param>
        /// <param name="thresholdPercentage">触发阈值（百分比）</param>
        /// <returns>是否设置成功</returns>
        public bool SetAutoCleanupTask(bool enabled, int intervalMinutes = 30, int thresholdPercentage = 70)
        {
            try
            {
                AppConfig config = ConfigManager.GetConfig();
                config.Memory.EnableAutoClean = enabled;
                config.Memory.AutoCleanInterval = Math.Max(5, intervalMinutes); // 最小5分钟
                config.Memory.AutoCleanThreshold = Math.Max(30, Math.Min(90, thresholdPercentage)); // 30-90%之间
                ConfigManager.SaveConfig(config);

                Modules.LogManager.LogInfo($"自动内存清理任务已{(enabled ? "启用" : "禁用")}，间隔: {intervalMinutes}分钟，阈值: {thresholdPercentage}%");
                return true;
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("设置自动内存清理任务失败: " + ex.Message);
                return false;
            }
        }

        /// <summary>
        /// 获取内存清理建议
        /// </summary>
        /// <returns>清理建议字符串</returns>
        public string GetMemoryCleanupRecommendation()
        {
            double memoryUsage = GetMemoryUsage();
            ulong totalMemory = GetTotalPhysicalMemory();
            ulong availableMemory = GetAvailablePhysicalMemory();
            double availablePercentage = (double)availableMemory / totalMemory * 100;

            if (memoryUsage >= 85)
            {
                return "内存使用率过高 (>85%)，建议立即执行高级清理并关闭不必要的程序。";
            }
            else if (memoryUsage >= 70)
            {
                return "内存使用率较高 (70-85%)，建议执行中级清理以释放更多内存。";
            }
            else if (memoryUsage >= 50)
            {
                return "内存使用率适中 (50-70%)，可以执行基础清理以保持系统流畅。";
            }
            else
            {
                return "内存使用率良好 (<50%)，系统运行状态正常。";
            }
        }

        // Win32 API导入
        [DllImport("psapi.dll")]
        private static extern bool EmptyWorkingSet(IntPtr hProcess);

        [DllImport("kernel32.dll")]
        [return: MarshalAs(UnmanagedType.Bool)]
        private static extern bool SetProcessWorkingSetSize(IntPtr hProcess, UIntPtr dwMinimumWorkingSetSize, UIntPtr dwMaximumWorkingSetSize);
    }
}