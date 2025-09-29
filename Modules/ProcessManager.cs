/////////////////////////////////////////////////////////////////////////////
// 版权所有 (C) 2025 SysMasterPro 开发团队
// 文件名称：ProcessManager.cs
// 文件功能：进程管理模块，负责进程信息获取、监控和管理
// 创建日期：2025-01-15
// 最后修改：2025-09-29
/////////////////////////////////////////////////////////////////////////////
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Management;
using System.Threading.Tasks;
using System.Data.SQLite;
using System.IO;
using System.Windows.Forms;
using SysMasterPro.Utils;

namespace SysMasterPro.Modules
{
    public class ProcessInfo
    {
        public int Id { get; set; }
        public string? Name { get; set; }
        public double CpuUsage { get; set; }
        public long MemoryUsage { get; set; }
        public string? Status { get; set; }
        public string Priority => PriorityClass.ToString();
        public ProcessPriorityClass PriorityClass { get; set; }
        public int ParentId { get; set; }
        public List<int> ChildrenIds { get; set; } = new List<int>();
        public string? CommandLine { get; set; }
        public DateTime StartTime { get; set; }
        public string StartTimeString => StartTime.ToString("yyyy-MM-dd HH:mm:ss");
        public int ThreadCount { get; set; }
        public int HandleCount { get; set; }
        public string MemoryUsageMB => (MemoryUsage / (1024 * 1024)).ToString("F1");
        public string CpuUsageString => CpuUsage.ToString("F1");
    }

    public class ProcessManager
    {
        private Dictionary<int, ProcessInfo> previousProcesses = new Dictionary<int, ProcessInfo>();
        private Dictionary<int, DateTime> processCpuReadTime = new Dictionary<int, DateTime>();
        private Dictionary<int, TimeSpan> processCpuUsage = new Dictionary<int, TimeSpan>();
        private TranslationManager translationManager;
        private Dictionary<int, PerformanceCounter> cpuCounters = new Dictionary<int, PerformanceCounter>();
        private Dictionary<int, DateTime> lastSampleTime = new Dictionary<int, DateTime>();
        private Dictionary<int, float> lastCpuValue = new Dictionary<int, float>();
        private PerformanceMonitor? performanceMonitor;
        private AlertService? _alertService;
        private bool disposed = false;
        
        public AlertService? AlertService => _alertService;
        
        /// <summary>
        /// 构造函数
        /// </summary>
        /// <param name="monitor">PerformanceMonitor实例，用于记录性能数据</param>
        public ProcessManager(PerformanceMonitor monitor)
        {
            translationManager = TranslationManager.Instance;
            performanceMonitor = monitor ?? new PerformanceMonitor();
            _alertService = new AlertService();
        }
        
        /// <summary>
        /// 默认构造函数（用于向后兼容）
        /// </summary>
        public ProcessManager()
        {
            translationManager = TranslationManager.Instance;
            performanceMonitor = new PerformanceMonitor();
            _alertService = new AlertService();
        }
        
        ~ProcessManager()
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
                if (performanceMonitor != null)
                {
                    performanceMonitor.StopMonitoring();
                    performanceMonitor.Dispose();
                    performanceMonitor = null;
                }
                
                // 释放alertService
                if (_alertService != null)
                {
                    _alertService.Dispose();
                    _alertService = null;
                }
                
                // 释放所有PerformanceCounter资源
                foreach (var counter in cpuCounters.Values)
                {
                    try
                    {
                        counter.Dispose();
                    }
                    catch { }
                }
                cpuCounters.Clear();
                
                // 释放其他集合资源
                previousProcesses.Clear();
                processCpuReadTime.Clear();
                processCpuUsage.Clear();
                lastSampleTime.Clear();
                lastCpuValue.Clear();
            }
            
            disposed = true;
        }

        /// <summary>
        /// 获取系统进程列表
        /// </summary>
        /// <returns>进程信息列表</returns>
        public List<ProcessInfo> GetProcessList()
        {
            var result = new List<ProcessInfo>();
            
            try
            {
                var processes = Process.GetProcesses();

                foreach (var process in processes)
                {
                    try
                    {
                        // 安全地访问进程属性
                        if (process == null || process.HasExited)
                            continue;

                        var processInfo = new ProcessInfo
                            {
                                Id = process.Id,
                                Name = process.ProcessName,
                                MemoryUsage = 0,
                                Status = process.Responding ? translationManager.GetString("运行中") : translationManager.GetString("未响应"),
                                PriorityClass = process.PriorityClass
                            };

                        // 尝试获取工作集大小，添加额外的异常处理
                        try
                        {
                            processInfo.MemoryUsage = process.WorkingSet64;
                        }
                        catch (Exception ex)
                        {
                            // 只记录信息级别日志，避免日志过度膨胀
                            LogManager.LogInfo($"无法获取进程 {process.Id} ({process.ProcessName}) 的内存使用情况: {ex.Message}");
                        }

                        // 计算CPU使用率
                        processInfo.CpuUsage = CalculateCpuUsage(process);
                        
                        try
                        {
                            if (performanceMonitor != null)
                            {
                                performanceMonitor.RecordProcessData(processInfo);
                            }
                            if (_alertService != null)
                            {
                                _alertService.CheckAlerts(processInfo);
                            }
                        }
                        catch (Exception ex)
                        {
                            LogManager.LogError("记录进程数据时出错: " + ex.Message);
                            // 即使记录失败，也继续添加进程信息
                        }

                        result.Add(processInfo);
                    }
                    catch (Exception ex)
                    {
                        // 记录错误，但不阻止其他进程的处理
                        LogManager.LogError("获取进程信息时出错: " + ex.Message);
                    }
                }
            }
            catch (Exception ex)
            {
                LogManager.LogError("获取进程列表时出错: " + ex.Message);
            }

            return result.OrderByDescending(p => p.CpuUsage).ToList();
        }

        public bool KillProcess(int pid)
        {
            try
            {
                Process process = Process.GetProcessById(pid);
                process.Kill();
                process.WaitForExit(1000);
                return true;
            }
            catch
            {
                return false;
            }
        }

        public bool SetProcessPriority(int pid, ProcessPriorityClass priority)
        {
            try
            {
                Process process = Process.GetProcessById(pid);
                process.PriorityClass = priority;
                return true;
            }
            catch
            {
                return false;
            }
        }

        public ProcessInfo? GetProcessDetails(int pid)
        {
            try
            {
                Process process = Process.GetProcessById(pid);
                var processInfo = new ProcessInfo
                    {
                        Id = process.Id,
                        Name = process.ProcessName,
                        MemoryUsage = process.WorkingSet64,
                        Status = process.Responding ? translationManager.GetString("运行中") : translationManager.GetString("未响应"),
                        PriorityClass = process.PriorityClass,
                        CpuUsage = CalculateCpuUsage(process),
                        CommandLine = GetCommandLine(process),
                        StartTime = process.StartTime,
                        ThreadCount = process.Threads.Count,
                        HandleCount = process.HandleCount
                    };

                // 获取父进程ID
                using (ManagementObject mo = new ManagementObject($"win32_process.handle='{process.Id}'"))
                {
                    mo.Get();
                    processInfo.ParentId = Convert.ToInt32(mo["ParentProcessId"]);
                }

                // 获取子进程
                using (ManagementObjectSearcher mos = new ManagementObjectSearcher(
                    $"SELECT * FROM Win32_Process WHERE ParentProcessId = {process.Id}"))
                {
                    foreach (ManagementObject mo in mos.Get())
                    {
                        processInfo.ChildrenIds.Add(Convert.ToInt32(mo["ProcessId"]));
                    }
                }

                return processInfo;
            }
            catch
            {
                return null;
            }
        }

        private string GetCommandLine(Process process)
        {
            using (ManagementObjectSearcher mos = new ManagementObjectSearcher(
                $"SELECT CommandLine FROM Win32_Process WHERE ProcessId = {process.Id}"))
            {
                foreach (ManagementObject mo in mos.Get())
                {
                    return mo["CommandLine"]?.ToString() ?? string.Empty;
                }
            }
            return string.Empty;
        }

        /// <summary>
        /// 计算进程的CPU使用率
        /// </summary>
        /// <param name="process">进程对象</param>
        /// <returns>CPU使用率百分比</returns>
        private double CalculateCpuUsage(Process process)
        {
            try
            {
                if (process == null || process.HasExited)
                    return 0;
                      
                // 清理已退出进程的计数器
                CleanupExitedProcessCounters();
                
                if (!cpuCounters.ContainsKey(process.Id))
                {
                    try
                    {
                        string? instanceName = GetProcessInstanceName(process.Id);
                if (string.IsNullOrEmpty(instanceName)) return 0;
                
                try
                {
                    var counter = new PerformanceCounter("Process", "% Processor Time", instanceName, true);
                            cpuCounters[process.Id] = counter;
                            lastSampleTime[process.Id] = DateTime.Now;
                            lastCpuValue[process.Id] = counter.NextValue();
                        }
                        catch (InvalidOperationException ex)
                        {
                            // 处理性能计数器实例不存在的特定异常
                            LogManager.LogInfo($"性能计数器实例 '{instanceName}' 不存在: {ex.Message}");
                            return 0;
                        }
                        catch (Exception ex)
                        {
                            LogManager.LogError("创建性能计数器时出错: " + ex.Message);
                            return 0;
                        }
                        return 0;
                    }
                    catch (Exception ex)
                    {
                        LogManager.LogError("创建性能计数器时出错: " + ex.Message);
                        return 0;
                    }
                }

                var timeNow = DateTime.Now;
                var timePassed = (timeNow - lastSampleTime[process.Id]).TotalSeconds;
                if (timePassed < 1.0) return lastCpuValue[process.Id];
                
                try
                {
                    if (!cpuCounters.TryGetValue(process.Id, out var counter) || counter == null)
                    {
                        // 如果计数器不存在或已被释放，重新创建
                        string? instanceName = GetProcessInstanceName(process.Id);
                        if (string.IsNullOrEmpty(instanceName)) return 0;
                          
                        counter = new PerformanceCounter("Process", "% Processor Time", instanceName, true);
                        cpuCounters[process.Id] = counter;
                        lastSampleTime[process.Id] = timeNow;
                        return 0;
                    }
                    
                    float currentValue = counter.NextValue();
                    float cpuUsage = currentValue / Environment.ProcessorCount;
                    
                    lastSampleTime[process.Id] = timeNow;
                    lastCpuValue[process.Id] = cpuUsage;
                    
                    return Math.Round(cpuUsage, 1);
                }
                catch (InvalidOperationException ex)
                {
                    // 处理性能计数器实例不存在的特定异常
                    LogManager.LogInfo($"获取CPU使用率时性能计数器实例不存在: {ex.Message}");
                    // 移除无效的计数器
                    if (cpuCounters.ContainsKey(process.Id))
                    {
                        try { cpuCounters[process.Id].Dispose(); } catch {}
                        cpuCounters.Remove(process.Id);
                    }
                    return 0;
                }
                catch (Exception ex)
                {
                    LogManager.LogError("获取CPU使用率时出错: " + ex.Message);
                    return 0;
                }
            }
            catch (Exception ex)
            {
                LogManager.LogError("计算CPU使用率时出错: " + ex.Message);
                return 0;
            }
        }
        
        private void CleanupExitedProcessCounters()
        {
            var processes = Process.GetProcesses().Select(p => p.Id).ToHashSet();
            var exitedProcessIds = cpuCounters.Keys.Except(processes).ToList();
            
            foreach (int pid in exitedProcessIds)
            {
                try
                {
                    if (cpuCounters.ContainsKey(pid))
                    {
                        cpuCounters[pid].Dispose();
                        cpuCounters.Remove(pid);
                    }
                    if (lastSampleTime.ContainsKey(pid))
                        lastSampleTime.Remove(pid);
                    if (lastCpuValue.ContainsKey(pid))
                        lastCpuValue.Remove(pid);
                }
                catch { }
            }
        }

        /// <summary>
        /// 获取进程的性能计数器实例名称
        /// </summary>
        /// <param name="pid">进程ID</param>
        /// <returns>性能计数器实例名称，如果未找到则返回null</returns>
        private string? GetProcessInstanceName(int pid)
        {
            try
            {
                var process = Process.GetProcessById(pid);
                string processName = process.ProcessName;
            
            try
            {
                PerformanceCounterCategory cat = new PerformanceCounterCategory("Process");
                string[] instances = cat.GetInstanceNames();
                        
                    foreach (string instance in instances)
                    {
                        try
                        {
                            using (PerformanceCounter cnt = new PerformanceCounter("Process", "ID Process", instance ?? "unknown", true))
                            {
                                // 第一次调用NextValue通常返回0，这里直接使用
                                float value = cnt.NextValue();
                                if (!float.IsNaN(value) && !float.IsInfinity(value) && (int)value == pid)
                                {
                                    return instance;
                                }
                            }
                        }
                        catch (Exception ex)
                        {
                            // 忽略单个实例的错误，继续检查其他实例
                            LogManager.LogInfo($"检查进程实例 '{instance}' 时出错: {ex.Message}");
                        }
                    }
                }
                catch (Exception ex)
                {
                    LogManager.LogError($"获取性能计数器类别信息时出错: {ex.Message}");
                }
                
                // 如果无法通过性能计数器获取实例名，返回进程名称+#PID的格式作为备选方案
                return $"{processName}#{pid}";
            }
            catch (ArgumentException ex) when (ex.Message.Contains("process not found"))
            {
                LogManager.LogInfo($"未找到进程ID {pid}: {ex.Message}");
                return null;
            }
            catch (Exception ex)
            {
                LogManager.LogError($"获取进程实例名称时出错 (PID {pid}): {ex.Message}");
                return null;
            }
        }
    }
}