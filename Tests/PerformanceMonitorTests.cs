using System;
using System.Linq;
using SysMasterPro.Modules;
using Xunit;

namespace SysMasterPro.Tests
{
    public class PerformanceMonitorTests : IDisposable
    {
        private readonly PerformanceMonitor _monitor = new PerformanceMonitor();
        private readonly ProcessManager _processManager = new ProcessManager();

        [Fact]
        public void RecordProcessData_StoresDataInDatabase()
        {
            var process = _processManager.GetProcessList().First();
            _monitor.RecordProcessData(process);
            
            var history = _monitor.GetProcessHistory(process.Id, DateTime.Now.AddMinutes(-5), DateTime.Now);
            Assert.NotEmpty(history);
            Assert.Contains(history, h => h.CpuUsage == process.CpuUsage);
        }

        [Fact]
        public void GetProcessHistory_ReturnsDataForTimeRange()
        {
            var process = _processManager.GetProcessList().First();
            var startTime = DateTime.Now;
            
            _monitor.RecordProcessData(process);
            
            var history = _monitor.GetProcessHistory(process.Id, startTime.AddSeconds(-1), DateTime.Now.AddSeconds(1));
            Assert.NotEmpty(history);
            Assert.All(history, h => Assert.True(h.Timestamp >= startTime.AddSeconds(-1)));
            Assert.All(history, h => Assert.True(h.Timestamp <= DateTime.Now.AddSeconds(1)));
        }

        public void Dispose()
        {
            // 清理测试数据库
            if (System.IO.File.Exists("Data/performance.db"))
            {
                System.IO.File.Delete("Data/performance.db");
            }
        }
    }
}