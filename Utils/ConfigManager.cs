using System;
using System.IO;
using System.Text.Json;

namespace SysMasterPro
{
    /// <summary>
    /// 应用程序配置类
    /// </summary>
    public class AppConfig
    {
        /// <summary>
        /// 通用配置
        /// </summary>
        public GeneralConfig General { get; set; } = new GeneralConfig();

        /// <summary>
        /// 性能监控配置
        /// </summary>
        public PerformanceConfig Performance { get; set; } = new PerformanceConfig();

        /// <summary>
        /// 代理配置
        /// </summary>
        public ProxyConfig Proxy { get; set; } = new ProxyConfig();

        /// <summary>
        /// 内存优化配置
        /// </summary>
        public MemoryConfig Memory { get; set; } = new MemoryConfig();

        /// <summary>
        /// 系统优化器配置
        /// </summary>
        public SystemOptimizerConfig SystemOptimizer { get; set; } = new SystemOptimizerConfig();

        /// <summary>
        /// 代理管理器配置
        /// </summary>
        public ProxyManagerConfig ProxyManager { get; set; } = new ProxyManagerConfig();
    }

    /// <summary>
    /// 通用配置类
    /// </summary>
    public class GeneralConfig
    {
        /// <summary>
        /// 是否最小化到托盘
        /// </summary>
        public bool MinimizeToTray { get; set; } = true;

        /// <summary>
        /// 是否随系统启动
        /// </summary>
        public bool StartWithWindows { get; set; } = false;

        /// <summary>
        /// 是否自动检查更新
        /// </summary>
        public bool CheckUpdatesAutomatically { get; set; } = true;

        /// <summary>
        /// 主题设置
        /// </summary>
        public string Theme { get; set; } = "Light";
        
        /// <summary>
        /// 颜色方案
        /// </summary>
        public string ColorScheme { get; set; } = "Default";
        
        /// <summary>
        /// 字体大小
        /// </summary>
        public float FontSize { get; set; } = 9.75f;
        
        /// <summary>
        /// 是否开启高级模式
        /// </summary>
        public bool AdvancedMode { get; set; } = false;
        
        /// <summary>
        /// 启动项优化例外列表
        /// </summary>
        public List<string> StartupExceptions { get; set; } = new List<string>();
        
        /// <summary>
        /// 服务优化例外列表
        /// </summary>
        public List<string> ServiceExceptions { get; set; } = new List<string>();

        /// <summary>
        /// 日志级别
        /// </summary>
        public string LogLevel { get; set; } = "Info"; // 默认Info级别
        
        /// <summary>
        /// 是否显示详细信息
        /// </summary>
        
        /// <summary>
        /// 最后配置保存时间
        /// </summary>
        public DateTime LastConfigSaveTime { get; set; } = DateTime.MinValue;
        public bool ShowDetailedInfo { get; set; } = false;
        
        /// <summary>
        /// 日志文件大小限制（MB）
        /// </summary>
        public int LogFileSizeLimit { get; set; } = 10; // 默认10MB
    }

    /// <summary>
    /// 性能监控配置类
    /// </summary>
    public class PerformanceConfig
    {
        /// <summary>
        /// 数据更新间隔（毫秒）
        /// </summary>
        public int UpdateInterval { get; set; } = 1000;

        /// <summary>
        /// 历史数据存储时长（分钟）
        /// </summary>
        public int HistoryLength { get; set; } = 60;

        /// <summary>
        /// 是否显示所有性能指标
        /// </summary>
        public bool ShowAllMetrics { get; set; } = true;

        /// <summary>
        /// CPU使用率警报阈值（百分比）
        /// </summary>
        public int CpuAlertThreshold { get; set; } = 90;

        /// <summary>
        /// 内存使用率警报阈值（百分比）
        /// </summary>
        public int MemoryAlertThreshold { get; set; } = 85;
    }

    /// <summary>
    /// 代理配置类
    /// </summary>
    public class ProxyConfig
    {
        /// <summary>
        /// 最近使用的代理设置
        /// </summary>
        public string LastUsedProxy { get; set; } = string.Empty;

        /// <summary>
        /// 是否保存代理历史
        /// </summary>
        public bool SaveProxyHistory { get; set; } = true;

        /// <summary>
        /// 历史代理列表的最大数量
        /// </summary>
        public int MaxHistorySize { get; set; } = 10;
    }

    /// <summary>
    /// 内存优化配置类
    /// </summary>
    public class MemoryConfig
    {
        /// <summary>
        /// 自动清理内存的阈值（百分比）
        /// </summary>
        public int AutoCleanThreshold { get; set; } = 80;

        /// <summary>
        /// 是否启用自动内存清理
        /// </summary>
        public bool EnableAutoClean { get; set; } = false;

        /// <summary>
        /// 自动清理间隔（分钟）
        /// </summary>
        public int AutoCleanInterval { get; set; } = 30;
    }

    /// <summary>
    /// 系统优化器配置类
    /// </summary>
    public class SystemOptimizerConfig
    {
        /// <summary>
        /// 是否优化启动项
        /// </summary>
        public bool OptimizeStartupItems { get; set; } = true;

        /// <summary>
        /// 是否优化系统服务
        /// </summary>
        public bool OptimizeSystemServices { get; set; } = true;

        /// <summary>
        /// 是否清理临时文件
        /// </summary>
        public bool CleanTempFiles { get; set; } = true;

        /// <summary>
        /// 是否优化网络设置
        /// </summary>
        public bool OptimizeNetworkSettings { get; set; } = true;
    }

    /// <summary>
    /// 代理管理器配置类
    /// </summary>
    public class ProxyManagerConfig
    {
        /// <summary>
        /// 默认代理类型
        /// </summary>
        public string DefaultProxyType { get; set; } = "HTTP";

        /// <summary>
        /// 代理服务器超时时间（毫秒）
        /// </summary>
        public int ProxyTimeout { get; set; } = 5000;

        /// <summary>
        /// 是否自动检测代理设置
        /// </summary>
        public bool AutoDetectProxySettings { get; set; } = false;
    }

    /// <summary>
    /// 配置管理器类，负责读写和管理应用程序配置
    /// </summary>
    public static class ConfigManager
    {
        private static readonly string ConfigFilePath = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "SysMasterPro", "config.json");
        private static AppConfig? cachedConfig = null;

        /// <summary>
        /// 获取应用程序配置
        /// </summary>
        public static AppConfig GetConfig()
        {
            if (cachedConfig != null)
                return cachedConfig;

            try
            {
                if (File.Exists(ConfigFilePath))
                {
                    string json = File.ReadAllText(ConfigFilePath);
                    AppConfig? deserializedConfig = JsonSerializer.Deserialize<AppConfig>(json);
                    
                    // 如果反序列化返回null，创建默认配置
                    cachedConfig = deserializedConfig ?? new AppConfig();
                    return cachedConfig;
                }
            }
            catch (Exception ex)
            {
                LogManager.LogError("读取配置文件失败: " + ex.Message);
            }
            
            // 返回默认配置
            cachedConfig = new AppConfig();
            return cachedConfig;
        }

        /// <summary>
        /// 保存应用程序配置
        /// </summary>
        /// <param name="config">要保存的配置对象</param>
        /// <returns>保存是否成功</returns>
        public static bool SaveConfig(AppConfig? config)        
        { 
            try
            {
                if (config == null)
                {
                    LogManager.LogError("保存配置失败: 配置对象为null");
                    return false;
                }
                
                // 确保配置目录存在
                string? configDir = Path.GetDirectoryName(ConfigFilePath);
                if (!string.IsNullOrEmpty(configDir) && !Directory.Exists(configDir))
                {
                    Directory.CreateDirectory(configDir);
                }

                string json = JsonSerializer.Serialize(config, new JsonSerializerOptions { WriteIndented = true });
                File.WriteAllText(ConfigFilePath, json);
                
                // 更新缓存
                cachedConfig = config;
                return true;
            }
            catch (Exception ex)
            {
                LogManager.LogError("保存配置文件失败: " + ex.Message);
                return false;
            }
        }

        /// <summary>
        /// 重置配置为默认值
        /// </summary>
        public static void ResetConfig()
        {
            try
            {
                if (File.Exists(ConfigFilePath))
                {
                    File.Delete(ConfigFilePath);
                }
                cachedConfig = null;
                LogManager.LogInfo("配置已重置为默认值");
            }
            catch (Exception ex)
            {
                LogManager.LogError("重置配置文件失败: " + ex.Message);
            }
        }
    }
}