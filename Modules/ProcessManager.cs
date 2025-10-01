using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Management;
using System.Threading;
using System.Text;
using System.Runtime.Versioning;
using System.Reflection;

namespace SysMasterPro.Modules
{
    /// <summary>
    /// 进程信息类，包含进程的详细信息
    /// </summary>
    public class ProcessInfo
    {
        /// <summary>
        /// 默认构造函数，初始化所有属性
        /// </summary>
        public ProcessInfo()
        {
            Name = string.Empty;
            Description = string.Empty;
            FilePath = string.Empty;
            CommandLine = string.Empty;
            Children = new List<ProcessInfo>();
        }

        /// <summary>
        /// 进程ID
        /// </summary>
        public int Id { get; set; }

        /// <summary>
        /// 父进程ID
        /// </summary>
        public int ParentId { get; set; }

        /// <summary>
        /// 进程名称
        /// </summary>
        public string Name { get; set; }

        /// <summary>
        /// 进程描述
        /// </summary>
        public string Description { get; set; }

        /// <summary>
        /// 可执行文件路径
        /// </summary>
        public string FilePath { get; set; }

        /// <summary>
        /// 命令行参数
        /// </summary>
        public string CommandLine { get; set; }

        /// <summary>
        /// CPU使用率（百分比）
        /// </summary>
        public float CpuUsage { get; set; }

        /// <summary>
        /// 内存使用率（MB）
        /// </summary>
        public float MemoryUsage { get; set; }

        /// <summary>
        /// 进程优先级
        /// </summary>
        public ProcessPriorityClass Priority { get; set; }

        /// <summary>
        /// 线程数
        /// </summary>
        public int ThreadCount { get; set; }

        /// <summary>
        /// 句柄数
        /// </summary>
        public int HandleCount { get; set; }

        /// <summary>
        /// 启动时间
        /// </summary>
        public DateTime? StartTime { get; set; }

        /// <summary>
        /// 子进程列表
        /// </summary>
        public List<ProcessInfo> Children { get; set; }
    }

    /// <summary>
        /// 进程管理类，负责获取和管理系统进程信息
        /// </summary>
        public class ProcessManager
        {
            // 用于计算CPU使用率的上一次时间
            private DateTime lastCpuTime = DateTime.Now;
            private Dictionary<int, TimeSpan> lastProcessCpuTime = new Dictionary<int, TimeSpan>();

            // 用于精确CPU使用率计算的性能计数器
            private PerformanceCounter? cpuCounter = null;
            private Dictionary<int, PerformanceCounter> processCpuCounters = new Dictionary<int, PerformanceCounter>();

            /// <summary>
            /// 初始化性能计数器
            /// </summary>
            private void InitializeCpuCounters()
            {
                try
                {
                    if (cpuCounter == null)
                    {
                        cpuCounter = new PerformanceCounter("Processor", "% Processor Time", "_Total");
                        cpuCounter.NextValue(); // 第一次调用返回0，需要预热
                    }
                }
                catch (Exception ex)
                {
                    Modules.LogManager.LogError("初始化CPU计数器失败: " + ex.Message);
                }
            }

        /// <summary>
        /// 默认构造函数，用于在应用程序启动时的异常处理部分直接实例化
        /// </summary>
        public ProcessManager()
        {
            Modules.LogManager.LogInfo("进程管理模块已初始化");
        }

        /// <summary>
        /// 获取所有正在运行的进程列表
        /// </summary>
        /// <returns>进程信息列表</returns>
        public List<ProcessInfo> GetProcessList()
        {
            List<ProcessInfo> processList = new List<ProcessInfo>();
            try
            {
                // 获取当前时间
                DateTime currentTime = DateTime.Now;
                TimeSpan timeDiff = TimeSpan.Zero;
                float timeDiffSeconds = 0;

                if (lastCpuTime != DateTime.MinValue)
                {
                    timeDiff = currentTime - lastCpuTime;
                    timeDiffSeconds = (float)timeDiff.TotalSeconds;
                }

                // 初始化CPU计数器
                InitializeCpuCounters();

                // 获取所有进程
                Process[] processes = Process.GetProcesses();
                Dictionary<int, ProcessInfo> processDict = new Dictionary<int, ProcessInfo>();

                // 第一遍：创建所有进程的基础信息
                foreach (Process process in processes)
                {
                    try
                    {
                        ProcessInfo info = new ProcessInfo
                        {
                            Id = process.Id,
                            Name = process.ProcessName,
                            ThreadCount = process.Threads.Count,
                            HandleCount = process.HandleCount,
                            Priority = process.PriorityClass,
                            ParentId = GetParentProcessId(process.Id)
                        };

                        // 尝试获取更多信息
                        try
                        {
                            info.FilePath = process.MainModule?.FileName ?? "";
                            info.Description = GetProcessDescription(process);
                            info.CommandLine = GetProcessCommandLine(process.Id);
                        }
                        catch (Exception ex)
                        {
                            // 有些进程可能因为权限问题无法获取详细信息
                            Modules.LogManager.LogDebug($"无法获取进程 {process.ProcessName} (ID: {process.Id}) 的详细信息: {ex.Message}");
                        }

                        // 计算内存使用情况
                        info.MemoryUsage = process.WorkingSet64 / (1024 * 1024.0f); // 转换为MB

                        // 计算CPU使用率
                        try
                        {
                            TimeSpan currentCpuTime = process.TotalProcessorTime;
                            if (lastProcessCpuTime.TryGetValue(process.Id, out TimeSpan lastTime) && timeDiffSeconds > 0)
                            {
                                TimeSpan cpuDiff = currentCpuTime - lastTime;
                                float cpuUsage = (float)(cpuDiff.TotalSeconds / (timeDiffSeconds * Environment.ProcessorCount) * 100);
                                info.CpuUsage = Math.Min(100, Math.Max(0, cpuUsage));
                            }
                            lastProcessCpuTime[process.Id] = currentCpuTime;
                        }
                        catch (Exception ex)
                        {
                            Modules.LogManager.LogDebug($"无法计算进程 {process.ProcessName} (ID: {process.Id}) 的CPU使用率: {ex.Message}");
                        }

                        // 尝试获取启动时间
                        try
                        {
                            info.StartTime = process.StartTime;
                        }
                        catch (Exception ex)
                        {
                            Modules.LogManager.LogDebug($"无法获取进程 {process.ProcessName} (ID: {process.Id}) 的启动时间: {ex.Message}");
                        }

                        processDict[process.Id] = info;
                        processList.Add(info);
                    }
                    catch (Exception ex)
                        {
                            Modules.LogManager.LogError($"处理进程信息时出错: {ex.Message}");
                            // 继续处理下一个进程
                        }
                }

                // 更新上次CPU时间
                lastCpuTime = currentTime;

                // 清理不再存在的进程的CPU时间记录
                CleanupProcessCpuTimeRecords(processes.Select(p => p.Id).ToList());
            }
            catch (Exception ex)
                {
                    Modules.LogManager.LogError($"获取进程列表失败: {ex.Message}");
                }

            return processList;
        }

        /// <summary>
        /// 构建进程树结构
        /// </summary>
        /// <param name="processDict">进程字典，键为进程ID，值为进程信息</param>
        private void BuildProcessTree(Dictionary<int, ProcessInfo> processDict)
        {
            try
            {
                foreach (var kvp in processDict)
                {
                    int parentId = kvp.Value.ParentId;
                    if (parentId > 0 && processDict.ContainsKey(parentId))
                    {
                        processDict[parentId].Children.Add(kvp.Value);
                    }
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("构建进程树失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 获取父进程ID
        /// </summary>
        /// <param name="processId">进程ID</param>
        /// <returns>父进程ID</returns>
        private int GetParentProcessId(int processId)
        {
            try
            {
                using (ManagementObjectSearcher searcher = new ManagementObjectSearcher(
                    "SELECT ParentProcessId FROM Win32_Process WHERE ProcessId = " + processId))
                {
                    using (ManagementObjectCollection collection = searcher.Get())
                    {
                        foreach (ManagementObject obj in collection)
                        {
                            return Convert.ToInt32(obj["ParentProcessId"]);
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogDebug("获取父进程ID失败: " + ex.Message);
            }
            return 0;
        }

        /// <summary>
        /// 获取进程命令行参数
        /// </summary>
        /// <param name="processId">进程ID</param>
        /// <returns>命令行参数</returns>
        private string GetProcessCommandLine(int processId)
        {
            try
            {
                using (ManagementObjectSearcher searcher = new ManagementObjectSearcher(
                    "SELECT CommandLine FROM Win32_Process WHERE ProcessId = " + processId))
                {
                    using (ManagementObjectCollection collection = searcher.Get())
                    {
                        foreach (ManagementObject obj in collection)
                        {
                            return obj["CommandLine"]?.ToString() ?? "";
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogDebug("获取进程命令行失败: " + ex.Message);
            }
            return "";
        }

        /// <summary>
        /// 清理不再存在的进程的CPU计数器
        /// </summary>
        /// <param name="currentProcessIds">当前存在的进程ID列表</param>
        private void CleanupProcessCpuCounters(List<int> currentProcessIds)
        {
            try
            {
                List<int> processIdsToRemove = processCpuCounters.Keys
                    .Where(id => !currentProcessIds.Contains(id))
                    .ToList();

                foreach (int id in processIdsToRemove)
                {
                    processCpuCounters[id].Dispose();
                    processCpuCounters.Remove(id);
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("清理进程CPU计数器失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 清理不再存在的进程的CPU时间记录
        /// </summary>
        /// <param name="currentProcessIds">当前存在的进程ID列表</param>
        private void CleanupProcessCpuTimeRecords(List<int> currentProcessIds)
        {
            try
            {
                List<int> processIdsToRemove = lastProcessCpuTime.Keys
                    .Where(id => !currentProcessIds.Contains(id))
                    .ToList();

                foreach (int id in processIdsToRemove)
                {
                    lastProcessCpuTime.Remove(id);
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError($"清理进程CPU时间记录失败: {ex.Message}");
            }
        }

        /// <summary>
        /// 获取进程描述
        /// </summary>
        /// <param name="process">进程对象</param>
        /// <returns>进程描述</returns>
        private string GetProcessDescription(Process process)
        {
            try
            {
                if (process.MainModule != null && !string.IsNullOrEmpty(process.MainModule.FileName))
                {
                    return FileVersionInfo.GetVersionInfo(process.MainModule.FileName)?.FileDescription ?? string.Empty;
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogDebug($"无法获取进程描述: {ex.Message}");
            }
            return string.Empty;
        }

        /// <summary>
        /// 结束指定进程
        /// </summary>
        /// <param name="processId">进程ID</param>
        /// <returns>操作是否成功</returns>
        public bool TerminateProcess(int processId)
        {
            try
            {
                Process process = Process.GetProcessById(processId);
                process.Kill();
                process.WaitForExit(5000); // 等待进程退出，最多5秒
                Modules.LogManager.LogInfo($"进程已终止: {process.ProcessName} (ID: {processId})");
                return true;
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError($"无法终止进程 (ID: {processId}): {ex.Message}");
                return false;
            }
        }

        /// <summary>
        /// 设置进程优先级
        /// </summary>
        /// <param name="processId">进程ID</param>
        /// <param name="priority">新的优先级</param>
        /// <returns>操作是否成功</returns>
        public bool SetProcessPriority(int processId, ProcessPriorityClass priority)
        {
            try
            {
                Process process = Process.GetProcessById(processId);
                process.PriorityClass = priority;
                Modules.LogManager.LogInfo($"进程优先级已设置: {process.ProcessName} (ID: {processId}) -> {priority}");
                return true;
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError($"无法设置进程优先级 (ID: {processId}): {ex.Message}");
                return false;
            }
        }

        /// <summary>
        /// 根据名称查找进程
        /// </summary>
        /// <param name="processName">进程名称</param>
        /// <returns>进程信息列表</returns>
        public List<ProcessInfo> FindProcessesByName(string processName)
        {
            try
            {
                List<ProcessInfo> allProcesses = GetProcessList();
                return allProcesses.Where(p => p.Name.IndexOf(processName, StringComparison.OrdinalIgnoreCase) >= 0).ToList();
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError($"查找进程失败: {ex.Message}");
                return new List<ProcessInfo>();
            }
        }

        /// <summary>
        /// 高级搜索进程
        /// </summary>
        /// <param name="searchTerm">搜索关键词</param>
        /// <param name="searchInDescription">是否在描述中搜索</param>
        /// <param name="searchInFilePath">是否在文件路径中搜索</param>
        /// <param name="searchInCommandLine">是否在命令行中搜索</param>
        /// <returns>匹配的进程信息列表</returns>
        public List<ProcessInfo> AdvancedSearchProcesses(string searchTerm, bool searchInDescription = true, bool searchInFilePath = true, bool searchInCommandLine = true)
        {
            try
            {
                List<ProcessInfo> allProcesses = GetProcessList();
                
                return allProcesses.Where(p =>
                    p.Name.IndexOf(searchTerm, StringComparison.OrdinalIgnoreCase) >= 0 ||
                    (searchInDescription && p.Description.IndexOf(searchTerm, StringComparison.OrdinalIgnoreCase) >= 0) ||
                    (searchInFilePath && p.FilePath.IndexOf(searchTerm, StringComparison.OrdinalIgnoreCase) >= 0) ||
                    (searchInCommandLine && p.CommandLine.IndexOf(searchTerm, StringComparison.OrdinalIgnoreCase) >= 0)
                ).ToList();
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError($"高级搜索进程失败: {ex.Message}");
                return new List<ProcessInfo>();
            }
        }

        /// <summary>
        /// 根据内存使用量排序进程
        /// </summary>
        /// <param name="processes">进程列表</param>
        /// <param name="ascending">是否升序排序</param>
        /// <returns>排序后的进程列表</returns>
        public List<ProcessInfo> SortProcessesByMemoryUsage(List<ProcessInfo> processes, bool ascending = false)
        {
            try
            {
                if (ascending)
                {
                    return processes.OrderBy(p => p.MemoryUsage).ToList();
                }
                else
                {
                    return processes.OrderByDescending(p => p.MemoryUsage).ToList();
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError($"排序进程失败: {ex.Message}");
                return processes;
            }
        }

        /// <summary>
        /// 根据CPU使用率排序进程
        /// </summary>
        /// <param name="processes">进程列表</param>
        /// <param name="ascending">是否升序排序</param>
        /// <returns>排序后的进程列表</returns>
        public List<ProcessInfo> SortProcessesByCpuUsage(List<ProcessInfo> processes, bool ascending = false)
        {
            try
            {
                if (ascending)
                {
                    return processes.OrderBy(p => p.CpuUsage).ToList();
                }
                else
                {
                    return processes.OrderByDescending(p => p.CpuUsage).ToList();
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError($"排序进程失败: {ex.Message}");
                return processes;
            }
        }

        /// <summary>
        /// 获取进程的详细信息
        /// </summary>
        /// <param name="processId">进程ID</param>
        /// <returns>进程信息对象，失败时返回null</returns>
        public ProcessInfo? GetProcessDetails(int processId)
        {
            try
            {
                Process process = Process.GetProcessById(processId);
                ProcessInfo info = new ProcessInfo
                {
                    Id = process.Id,
                    Name = process.ProcessName,
                    ThreadCount = process.Threads.Count,
                    HandleCount = process.HandleCount,
                    Priority = process.PriorityClass
                };

                // 尝试获取更多信息
                try
                {
                    info.FilePath = process.MainModule?.FileName ?? "";
                    info.Description = GetProcessDescription(process);
                    info.MemoryUsage = process.WorkingSet64 / (1024 * 1024.0f);
                    info.StartTime = process.StartTime;
                }
                catch (Exception ex)
                {
                    Modules.LogManager.LogDebug($"无法获取进程详细信息: {ex.Message}");
                }

                return info;
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError($"无法获取进程详细信息 (ID: {processId}): {ex.Message}");
                return null;
            }
        }

        /// <summary>
        /// 获取当前运行的进程数
        /// </summary>
        /// <returns>进程数量</returns>
        public int GetRunningProcessCount()
        {
            try
            {
                return Process.GetProcesses().Length;
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError($"获取进程数量失败: {ex.Message}");
                return 0;
            }
        }

        /// <summary>
        /// 获取系统总进程数
        /// </summary>
        public int TotalProcesses => GetRunningProcessCount();

        /// <summary>
        /// 获取系统总线程数
        /// </summary>
        public int TotalThreads
        {
            get
            {
                try
                {
                    return Process.GetProcesses().Sum(p => 
                    {
                        try { return p.Threads.Count; } 
                        catch { return 0; }
                    });
                }
                catch (Exception ex)
                {
                    Modules.LogManager.LogError("获取总线程数失败: " + ex.Message);
                    return 0;
                }
            }
        }

        /// <summary>
        /// 获取系统总句柄数
        /// </summary>
        public int TotalHandles
        {
            get
            {
                try
                {
                    return Process.GetProcesses().Sum(p =>
                    {
                        try { return p.HandleCount; }
                        catch { return 0; }
                    });
                }
                catch (Exception ex)
                {
                    Modules.LogManager.LogError("获取总句柄数失败: " + ex.Message);
                    return 0;
                }
            }
        }

        /// <summary>
        /// 获取系统总内存使用量（MB）
        /// </summary>
        public float TotalMemoryUsage
        {
            get
            {
                try
                {
                    return Process.GetProcesses().Sum(p =>
                    {
                        try { return p.WorkingSet64 / (1024 * 1024.0f); }
                        catch { return 0; }
                    });
                }
                catch (Exception ex)
                {
                    Modules.LogManager.LogError("获取总内存使用量失败: " + ex.Message);
                    return 0;
                }
            }
        }

        /// <summary>
        /// 释放资源
        /// </summary>
        public void Dispose()
        {
            try
            {
                if (cpuCounter != null)
                {
                    cpuCounter.Dispose();
                    cpuCounter = null;
                }

                foreach (var counter in processCpuCounters.Values)
                {
                    counter.Dispose();
                }
                processCpuCounters.Clear();
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("释放进程管理资源失败: " + ex.Message);
            }
        }
    }
}