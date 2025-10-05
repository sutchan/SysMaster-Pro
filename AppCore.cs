using System;
using System.Threading.Tasks;
using System.Text;
using System.Timers;
using SysMasterPro.Modules;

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

        #region 自动内存清理定时器
        /// <summary>
        /// 自动内存清理定时器
        /// </summary>
        private System.Timers.Timer? autoMemoryCleanupTimer;
        
        /// <summary>
        /// 当前应用程序配置
        /// </summary>
        private SysMasterPro.AppConfig? currentAppConfig;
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
        public bool Initialize()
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
                LoadUserSettings();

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

                // 停止自动内存清理定时器
                StopAutoMemoryCleanupTimer();
                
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
        public void LoadUserSettings()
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
                    
                    // 保存当前应用配置
                    currentAppConfig = config;
                    
                    // 初始化自动内存清理定时器
                    InitializeAutoMemoryCleanupTimer();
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
        public void SaveUserSettings()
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

        #region 自动内存清理定时器管理
        /// <summary>
        /// 初始化自动内存清理定时器
        /// </summary>
        private void InitializeAutoMemoryCleanupTimer()
        {
            try
            {
                // 停止并释放现有的定时器
                StopAutoMemoryCleanupTimer();
                
                // 检查是否启用自动清理
                if (currentAppConfig != null && currentAppConfig.Memory.EnableAutoClean)
                {
                    // 创建新的定时器
                    autoMemoryCleanupTimer = new System.Timers.Timer();
                    
                    // 设置定时器间隔（分钟转换为毫秒）
                    autoMemoryCleanupTimer.Interval = currentAppConfig.Memory.AutoCleanInterval * 60 * 1000;
                    
                    // 绑定Elapsed事件处理器
                    autoMemoryCleanupTimer.Elapsed += AutoMemoryCleanupTimer_Elapsed;
                    
                    // 设置为自动重置
                    autoMemoryCleanupTimer.AutoReset = true;
                    
                    // 启动定时器
                    autoMemoryCleanupTimer.Start();
                    
                    Modules.LogManager.LogInfo("自动内存清理定时器已启动，间隔: " + currentAppConfig.Memory.AutoCleanInterval + "分钟，阈值: " + currentAppConfig.Memory.AutoCleanThreshold + "%", "AppCore");
                }
                else
                {
                    Modules.LogManager.LogInfo("自动内存清理功能已禁用", "AppCore");
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("初始化自动内存清理定时器失败", ex.ToString(), "AppCore");
            }
        }
        
        /// <summary>
        /// 停止自动内存清理定时器
        /// </summary>
        private void StopAutoMemoryCleanupTimer()
        {
            try
            {
                if (autoMemoryCleanupTimer != null)
                {
                    autoMemoryCleanupTimer.Stop();
                    autoMemoryCleanupTimer.Elapsed -= AutoMemoryCleanupTimer_Elapsed;
                    autoMemoryCleanupTimer.Dispose();
                    autoMemoryCleanupTimer = null;
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("停止自动内存清理定时器失败", ex.ToString(), "AppCore");
            }
        }
        
        /// <summary>
        /// 自动内存清理定时器触发事件
        /// </summary>
        /// <param name="sender">事件发送者</param>
        /// <param name="e">事件参数</param>
        private async void AutoMemoryCleanupTimer_Elapsed(object sender, ElapsedEventArgs e)
        {
            try
            {
                // 确保性能监控模块和内存清理模块已初始化
                if (PerformanceMonitor == null || MemoryCleaner == null || currentAppConfig == null)
                {
                    return;
                }
                
                // 获取当前内存使用率
                SystemPerformanceData performanceData = PerformanceMonitor.GetCurrentPerformanceData();
                double currentMemoryUsage = performanceData.MemoryUsage;
                
                // 检查内存使用率是否达到阈值
                if (currentMemoryUsage >= currentAppConfig.Memory.AutoCleanThreshold)
                {
                    Modules.LogManager.LogInfo("触发自动内存清理：当前内存使用率 " + currentMemoryUsage.ToString("F2") + "% 超过阈值 " + currentAppConfig.Memory.AutoCleanThreshold + "%", "AppCore");
                    
                    // 执行内存清理
                    MemoryCleanupResult result = await MemoryCleaner.CleanMemoryAsync(CleanupType.Basic);
                    
                    if (result.Success)
                    {
                        Modules.LogManager.LogInfo("自动内存清理完成，释放了 " + result.FreedMemoryMB.ToString("F2") + " MB 内存，内存使用率从 " + result.BeforeCleanupUsage.ToString("F2") + "% 降至 " + result.AfterCleanupUsage.ToString("F2") + "%", "AppCore");
                    }
                    else
                    {
                        Modules.LogManager.LogError("自动内存清理失败: " + result.ErrorMessage, "AppCore");
                    }
                }
                else
                {
                    Modules.LogManager.LogDebug("自动内存清理检查：当前内存使用率 " + currentMemoryUsage.ToString("F2") + "% 低于阈值 " + currentAppConfig.Memory.AutoCleanThreshold + "%，无需清理", "AppCore");
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("自动内存清理定时器事件处理失败", ex.ToString(), "AppCore");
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
                Modules.LogManager.LogInfo("开始执行系统全面优化", "AppCore");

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

                Modules.LogManager.LogInfo("系统全面优化完成", "AppCore");
                return result.ToString();
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("执行系统全面优化失败", ex.ToString(), "AppCore");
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
                Modules.LogManager.LogInfo("开始生成系统状态报告", "AppCore");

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