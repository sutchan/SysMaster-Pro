using System;
using System.Diagnostics;
using System.Runtime.InteropServices;
using Microsoft.VisualBasic.Devices;

namespace SysMasterPro.Modules
{
    /// <summary>
    /// 内存清理类，用于释放系统内存
    /// </summary>
    public class MemoryCleaner
    {
        [DllImport("psapi.dll")]
        private static extern bool EmptyWorkingSet(IntPtr hProcess);

        /// <summary>
        /// 获取可用物理内存（MB）
        /// </summary>
        public long GetAvailableMemory()
        {
            var computerInfo = new ComputerInfo();
            return (long)(computerInfo.AvailablePhysicalMemory / 1024 / 1024);
        }

        /// <summary>
        /// 获取总物理内存（MB）
        /// </summary>
        public long GetTotalMemory()
        {
            var computerInfo = new ComputerInfo();
            return (long)(computerInfo.TotalPhysicalMemory / 1024 / 1024);
        }

        /// <summary>
        /// 获取内存使用率（百分比）
        /// </summary>
        public double GetMemoryUsagePercentage()
        {
            var computerInfo = new ComputerInfo();
            double total = computerInfo.TotalPhysicalMemory;
            double available = computerInfo.AvailablePhysicalMemory;
            return Math.Round((total - available) * 100 / total, 1);
        }

        /// <summary>
        /// 清理系统内存
        /// </summary>
        public bool CleanMemory()
        {
            try
            {
                // 清理所有进程的工作集
                foreach (var process in Process.GetProcesses())
                {
                    try
                    {
                        if (process.Handle != IntPtr.Zero)
                        {
                            EmptyWorkingSet(process.Handle);
                        }
                    }
                    catch
                    {
                        // 忽略无法访问的进程
                    }
                }

                // 调用垃圾回收器
                GC.Collect();
                GC.WaitForPendingFinalizers();
                GC.Collect();

                return true;
            }
            catch (Exception ex)
            {
                Console.WriteLine($"清理内存时出错: {ex.Message}");
                return false;
            }
        }

        /// <summary>
        /// 获取指定进程的内存使用情况（MB）
        /// </summary>
        /// <param name="processId">进程ID</param>
        public double GetProcessMemoryUsage(int processId)
        {
            try
            {
                var process = Process.GetProcessById(processId);
                return Math.Round(process.WorkingSet64 / 1024.0 / 1024.0, 1);
            }
            catch
            {
                return 0;
            }
        }
    }
}