using System;
using System.Diagnostics;
using System.Linq;
using SysMasterPro.Modules;
using Xunit;

namespace SysMasterPro.Tests
{
    public class ProcessManagerTests
    {
        private readonly ProcessManager _processManager = new ProcessManager();

        [Fact]
        public void GetProcessList_ReturnsNonEmptyList()
        {
            var processes = _processManager.GetProcessList();
            Assert.NotEmpty(processes);
            Assert.All(processes, p => Assert.True(p.CpuUsage >= 0));
            Assert.All(processes, p => Assert.True(p.MemoryUsage > 0));
        }

        [Fact]
        public void GetProcessDetails_ReturnsValidDetails()
        {
            // 获取当前进程ID进行测试
            var currentProcess = Process.GetCurrentProcess();
            var details = _processManager.GetProcessDetails(currentProcess.Id);
            
            Assert.NotNull(details);
            Assert.Equal(currentProcess.Id, details.Id);
            Assert.Equal(currentProcess.ProcessName, details.Name);
            Assert.True(details.CpuUsage >= 0);
            Assert.True(details.MemoryUsage > 0);
            Assert.True(details.ThreadCount > 0);
            Assert.True(details.HandleCount > 0);
            Assert.NotEqual(default(DateTime), details.StartTime);
        }

        [Fact]
        public void CalculateCpuUsage_ReturnsValidPercentage()
        {
            var currentProcess = Process.GetCurrentProcess();
            double cpuUsage = _processManager.GetProcessDetails(currentProcess.Id).CpuUsage;
            
            Assert.InRange(cpuUsage, 0, 100);
        }

        [Fact]
        public void KillProcess_CanKillNewProcess()
        {
            var process = Process.Start("notepad.exe");
            Assert.True(_processManager.KillProcess(process.Id));
            process.WaitForExit(1000);
            Assert.True(process.HasExited);
        }
    }
}