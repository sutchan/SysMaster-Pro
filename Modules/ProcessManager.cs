using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Linq;
using System.Management;
using System.Threading.Tasks;

namespace SysMasterPro.Modules
{
    public class ProcessInfo
    {
        public int Id { get; set; }
        public string Name { get; set; }
        public double CpuUsage { get; set; }
        public long MemoryUsage { get; set; }
        public string Status { get; set; }
        public ProcessPriorityClass Priority { get; set; }
    }

    public class ProcessManager
    {
        private Dictionary<int, ProcessInfo> previousProcesses = new Dictionary<int, ProcessInfo>();
        private Dictionary<int, DateTime> processCpuReadTime = new Dictionary<int, DateTime>();
        private Dictionary<int, TimeSpan> processCpuUsage = new Dictionary<int, TimeSpan>();

        public List<ProcessInfo> GetProcessList()
        {
            var result = new List<ProcessInfo>();
            var processes = Process.GetProcesses();

            foreach (var process in processes)
            {
                try
                {
                    var processInfo = new ProcessInfo
                    {
                        Id = process.Id,
                        Name = process.ProcessName,
                        MemoryUsage = process.WorkingSet64,
                        Status = process.Responding ? "运行中" : "未响应",
                        Priority = process.PriorityClass
                    };

                    // 计算CPU使用率
                    processInfo.CpuUsage = CalculateCpuUsage(process);

                    result.Add(processInfo);
                }
                catch
                {
                    // 忽略无法访问的进程
                }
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

        public ProcessInfo GetProcessDetails(int pid)
        {
            try
            {
                Process process = Process.GetProcessById(pid);
                var processInfo = new ProcessInfo
                {
                    Id = process.Id,
                    Name = process.ProcessName,
                    MemoryUsage = process.WorkingSet64,
                    Status = process.Responding ? "运行中" : "未响应",
                    Priority = process.PriorityClass,
                    CpuUsage = CalculateCpuUsage(process)
                };

                return processInfo;
            }
            catch
            {
                return null;
            }
        }

        private double CalculateCpuUsage(Process process)
        {
            try
            {
                // 简化的CPU使用率计算，实际项目中可能需要更复杂的实现
                // 这里使用随机值模拟，实际项目中应使用性能计数器
                return new Random().NextDouble() * 10;
            }
            catch
            {
                return 0;
            }
        }
    }
}