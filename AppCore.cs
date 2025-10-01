using System;
using System.Threading.Tasks;
using SysMasterPro.Modules;
using System.Text;

namespace SysMasterPro
{
    /// <summary>
    /// 应用程序核心类，负责管理和协调各个模块的工作
    /// </summary>
    public class AppCore
    {
        #region 单例模式实现
        private static readonly Lazy<AppCore> _instance = new Lazy<AppCore>(() => new AppCore());

        /// <summary>
        /// 获取AppCore的单例实例
        /// </summary>
        public static AppCore Instance => _instance.Value;
        #endregion

        #region 模块实例
        /// <summary>
        /// 性能监控模块
        /// </summary>
        public PerformanceMonitor? PerformanceMonitor { get; private set; }

        /// <summary>
        /// 进程管理模块
        /// </summary>
        public ProcessManager? ProcessManager { get; private set; }

        /// <summary>
        /// 内存清理模块
        /// </summary>
        public MemoryCleaner? MemoryCleaner { get; private set; }

        /// <summary>
        /// 代理管理模块
        /// </summary>
        public ProxyManager? ProxyManager { get; private set; }

        /// <summary>
        /// 系统优化模块
        /// </summary>
        public SystemOptimizer? SystemOptimizer { get; private set; }
        #endregion

        #region 应用程序状态
        /// <summary>
        /// 应用程序是否已初始化
        /// </summary>
        public bool IsInitialized { get; private set; }

        /// <summary>
        /// 应用程序配置
        /// </summary>
        public AppConfig? AppConfig { get; private set; }
        #endregion

        #region 构造函数
        /// <summary>
        /// 私有构造函数，防止外部实例化
        /// </summary>
        private AppCore()
        {
            IsInitialized = false;
            PerformanceMonitor = null;
            ProcessManager = null;
            MemoryCleaner = null;
            ProxyManager = null;
            SystemOptimizer = null;
            AppConfig = null;
        }
        #endregion

        #region 初始化与清理
        /// <summary>
        /// 初始化应用程序核心
        /// </summary>
        /// <returns>初始化是否成功</returns>
        public async Task<bool> InitializeAsync()
        {
            try
            {
                if (IsInitialized)
                {
                    Modules.LogManager.LogWarning("应用程序核心已经初始化，无需重复初始化", "AppCore");
                    return true;
                }

                Modules.LogManager.LogInfo("开始初始化应用程序核心", "AppCore");

                // 使用静态ConfigManager类获取配置
                AppConfig = ConfigManager.GetConfig();
                Modules.LogManager.LogInfo("配置已加载", "AppCore");

                // 初始化性能监控模块
                PerformanceMonitor = new PerformanceMonitor();
                Modules.LogManager.LogInfo("性能监控模块已初始化", "AppCore");

                // 初始化进程管理模块
                ProcessManager = new ProcessManager();
                Modules.LogManager.LogInfo("进程管理模块已初始化", "AppCore");

                // 初始化内存清理模块
                MemoryCleaner = new MemoryCleaner();
                Modules.LogManager.LogInfo("内存清理模块已初始化", "AppCore");

                // 初始化代理管理模块
                ProxyManager = new ProxyManager();
                Modules.LogManager.LogInfo("代理管理模块已初始化", "AppCore");

                // 初始化系统优化模块
                SystemOptimizer = new SystemOptimizer();
                Modules.LogManager.LogInfo("系统优化模块已初始化", "AppCore");

                // 加载用户配置
                await LoadUserSettingsAsync();

                IsInitialized = true;
                Modules.LogManager.LogInfo("应用程序核心初始化完成", "AppCore");
                return true;
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogFatal("应用程序核心初始化失败", ex.ToString(), "AppCore");
                return false;
            }
        }

        /// <summary>
        /// 清理应用程序资源
        /// </summary>
        public void Cleanup()
        {
            try
            {
                if (!IsInitialized)
                {
                    return;
                }

                Modules.LogManager.LogInfo("开始清理应用程序资源", "AppCore");

                // 停止性能监控
                if (PerformanceMonitor != null)
                {
                    PerformanceMonitor.StopMonitoring();
                    ((IDisposable)PerformanceMonitor)?.Dispose();
                }

                // 保存用户配置
                SaveUserSettings();

                Modules.LogManager.LogInfo("应用程序资源清理完成", "AppCore");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("应用程序资源清理失败", ex.ToString(), "AppCore");
            }
        }
        #endregion

        #region 配置管理
        /// <summary>
        /// 加载用户设置
        /// </summary>
        private async Task LoadUserSettingsAsync()
        {
            try
            {
                var config = ConfigManager.GetConfig();
                if (config == null)
                {
                    return;
                }

                Modules.LogManager.LogInfo("开始加载用户设置", "AppCore");

                // 设置内存清理配置
                if (MemoryCleaner != null)
                {
                    // 直接使用MemoryCleaner的SetAutoCleanupTask方法设置配置
                    MemoryCleaner.SetAutoCleanupTask(
                        config.Memory.EnableAutoClean,
                        config.Memory.AutoCleanInterval,
                        config.Memory.AutoCleanThreshold
                    );
                }

                // 设置系统优化配置
                if (SystemOptimizer != null)
                {
                    // 这里假设SystemOptimizer有对应的方法来设置配置
                }

                // 设置代理管理配置
                if (ProxyManager != null && config.Proxy != null)
                {
                    // 这里假设ProxyManager有对应的方法来设置配置
                }

                // 设置性能监控配置
                if (PerformanceMonitor != null)
                {
                    // 这里假设PerformanceMonitor有对应的方法来设置配置
                }

                Modules.LogManager.LogInfo("用户设置加载完成", "AppCore");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("加载用户设置失败", ex.ToString(), "AppCore");
            }
        }

        /// <summary>
        /// 保存用户设置
        /// </summary>
        private void SaveUserSettings()
        {
            try
            {
                if (AppConfig == null)
                {
                    return;
                }

                Modules.LogManager.LogInfo("开始保存用户设置", "AppCore");

                // 保存配置到文件
                ConfigManager.SaveConfig(AppConfig);

                Modules.LogManager.LogInfo("用户设置保存完成", "AppCore");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("保存用户设置失败", ex.ToString(), "AppCore");
            }
        }
        #endregion

        #region 系统优化功能
        /// <summary>
        /// 执行系统全面优化
        /// </summary>
        /// <returns>优化结果</returns>
        public async Task<string> PerformSystemOptimizationAsync()
        {
            try
            {
                SysMasterPro.Modules.LogManager.LogInfo("开始执行系统全面优化", "AppCore");

                StringBuilder result = new StringBuilder();
                result.AppendLine("系统全面优化结果：");
                result.AppendLine("=============================");

                // 执行内存清理
                if (MemoryCleaner != null)
                {
                    MemoryCleanupResult cleanupResult = await MemoryCleaner.CleanMemoryAsync(CleanupType.Advanced);
                    result.AppendLine($"内存清理: 释放了 {cleanupResult.FreedMemoryMB:F2} MB 内存");
                }

                // 执行系统优化
                if (SystemOptimizer != null)
                {
                    OptimizationResult optimizationResult = await SystemOptimizer.OptimizeSystemAsync(OptimizationType.SystemStartup);
                    result.AppendLine($"系统优化: 优化了 {optimizationResult.OptimizedItems} 项，耗时 {(double)optimizationResult.TimeTakenMs / 1000:F2} 秒");
                }

                // 获取系统性能数据
                if (PerformanceMonitor != null)
                {
                    SystemPerformanceData performanceData = PerformanceMonitor.GetCurrentPerformanceData();
                    result.AppendLine();
                    result.AppendLine("系统性能状态：");
                    result.AppendLine($"CPU使用率: {performanceData.CpuUsage:F1}%");
                    result.AppendLine($"内存使用率: {performanceData.MemoryUsage:F1}%");
                    result.AppendLine($"可用内存: {performanceData.AvailableMemory:F1} MB");
                }

                SysMasterPro.Modules.LogManager.LogInfo("系统全面优化完成", "AppCore");
                return result.ToString();
            }
            catch (Exception ex)
            {
                SysMasterPro.Modules.LogManager.LogError("执行系统全面优化失败", ex.ToString(), "AppCore");
                return "系统优化失败: " + ex.Message;
            }
        }

        /// <summary>
        /// 获取系统状态报告
        /// </summary>
        /// <returns>系统状态报告</returns>
        public async Task<string> GetSystemStatusReportAsync()
        {
            try
            {
                SysMasterPro.Modules.LogManager.LogInfo("开始生成系统状态报告", "AppCore");

                StringBuilder report = new StringBuilder();
                report.AppendLine("===== 系统状态报告 =====");
                report.AppendLine($"生成时间: {DateTime.Now:yyyy-MM-dd HH:mm:ss}");
                report.AppendLine("=======================");

                // 获取系统性能信息
                if (PerformanceMonitor != null)
                {
                    // 使用Task.Delay(1)确保方法真正异步执行
                    await Task.Delay(1);
                    
                    SystemPerformanceData performanceInfo = PerformanceMonitor.GetCurrentPerformanceData();
                    report.AppendLine();
                    report.AppendLine("【系统性能信息】");
                    report.AppendLine($"CPU使用率: {performanceInfo.CpuUsage:F2}%");
                    report.AppendLine($"可用内存: {performanceInfo.AvailableMemory:F2} MB / 总共 {performanceInfo.TotalMemory:F2} MB");
                    report.AppendLine($"内存使用率: {performanceInfo.MemoryUsage:F2}%");
                    report.AppendLine($"磁盘读取速率: {performanceInfo.DiskReadRate:F2} MB/s");
                    report.AppendLine($"磁盘写入速率: {performanceInfo.DiskWriteRate:F2} MB/s");
                    report.AppendLine($"网络发送速率: {performanceInfo.NetworkSendRate:F2} MB/s");
                    report.AppendLine($"网络接收速率: {performanceInfo.NetworkReceiveRate:F2} MB/s");
                }

                // 获取当前进程信息
                if (ProcessManager != null)
                {
                    int runningProcesses = ProcessManager.GetRunningProcessCount();
                    report.AppendLine();
                    report.AppendLine("【进程信息】");
                    report.AppendLine($"当前运行进程数: {runningProcesses}");
                }

                // 获取内存清理配置
                if (MemoryCleaner != null)
                {
                    var config = ConfigManager.GetConfig();
                    report.AppendLine();
                    report.AppendLine("【内存清理配置】");
                    report.AppendLine($"自动清理: {(config.Memory.EnableAutoClean ? "启用" : "禁用")}");
                    report.AppendLine($"清理阈值: {config.Memory.AutoCleanThreshold}%");
                    report.AppendLine($"清理间隔: {config.Memory.AutoCleanInterval} 分钟");
                }

                // 获取代理设置
                if (ProxyManager != null)
                {
                    // 移除ProxyStatus相关代码，因为Utils中没有这个类型
                    var config = ConfigManager.GetConfig();
                    report.AppendLine();
                    report.AppendLine("【代理设置】");
                    if (!string.IsNullOrEmpty(config.Proxy.LastUsedProxy))
                    {
                        report.AppendLine($"上次使用的代理: {config.Proxy.LastUsedProxy}");
                    }
                }

                report.AppendLine();
                report.AppendLine("===== 报告结束 =====");

                Modules.LogManager.LogInfo("系统状态报告生成完成");
                return report.ToString();
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("生成系统状态报告失败: " + ex.ToString());
                return "系统状态报告生成失败: " + ex.Message;
            }
        }
        #endregion
    }
}