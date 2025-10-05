using System;
using System.IO;
using System.Text.Json;
using Microsoft.Win32;
using SysMasterPro.Modules;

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
        private static readonly string ConfigBackupPath = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "SysMasterPro", "config_backup.json");
        private static AppConfig? cachedConfig = null;

        /// <summary>
        /// 获取配置文件路径
        /// </summary>
        public static string GetConfigFilePath()
        {
            return ConfigFilePath;
        }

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
                    
                    // 如果反序列化返回null，尝试从备份文件恢复
                    if (deserializedConfig == null)
                    {
                        Modules.LogManager.LogWarning("配置文件格式错误，尝试从备份文件恢复");
                        if (File.Exists(ConfigBackupPath))
                        {
                            string backupJson = File.ReadAllText(ConfigBackupPath);
                            deserializedConfig = JsonSerializer.Deserialize<AppConfig>(backupJson);
                        }
                    }
                    
                    // 如果反序列化返回null，创建默认配置
                    cachedConfig = deserializedConfig ?? new AppConfig();
                    return cachedConfig;
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("读取配置文件失败: " + ex.Message);
                // 尝试从备份文件恢复
                try
                {
                    if (File.Exists(ConfigBackupPath))
                    {
                        string backupJson = File.ReadAllText(ConfigBackupPath);
                        AppConfig? backupConfig = JsonSerializer.Deserialize<AppConfig>(backupJson);
                        if (backupConfig != null)
                        {
                            cachedConfig = backupConfig;
                            return cachedConfig;
                        }
                    }
                }
                catch (Exception backupEx)
                {
                    Modules.LogManager.LogError("从备份文件恢复配置失败: " + backupEx.Message);
                }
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
                    Modules.LogManager.LogError("保存配置失败: 配置对象为null");
                    return false;
                }
                
                // 确保配置目录存在
                string? configDir = Path.GetDirectoryName(ConfigFilePath);
                if (!string.IsNullOrEmpty(configDir) && !Directory.Exists(configDir))
                {
                    Directory.CreateDirectory(configDir);
                }

                // 创建配置备份
                if (File.Exists(ConfigFilePath))
                {
                    File.Copy(ConfigFilePath, ConfigBackupPath, true);
                    Modules.LogManager.LogInfo("配置文件备份已创建");
                }

                // 更新最后保存时间
                config.General.LastConfigSaveTime = DateTime.Now;

                string json = JsonSerializer.Serialize(config, new JsonSerializerOptions { WriteIndented = true });
                File.WriteAllText(ConfigFilePath, json);
                
                // 更新缓存
                cachedConfig = config;
                Modules.LogManager.LogInfo("配置文件保存成功");
                return true;
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("保存配置文件失败: " + ex.Message);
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
                // 创建配置备份
                if (File.Exists(ConfigFilePath))
                {
                    string backupPath = Path.Combine(
                        Path.GetDirectoryName(ConfigFilePath) ?? string.Empty,
                        "config_backup_" + DateTime.Now.ToString("yyyyMMdd_HHmmss") + ".json"
                    );
                    File.Copy(ConfigFilePath, backupPath);
                    Modules.LogManager.LogInfo("配置重置前备份已创建: " + backupPath);
                }
                
                if (File.Exists(ConfigFilePath))
                {
                    File.Delete(ConfigFilePath);
                }
                cachedConfig = null;
                Modules.LogManager.LogInfo("配置已重置为默认值");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("重置配置文件失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 导出配置到指定文件
        /// </summary>
        /// <param name="exportPath">导出路径</param>
        /// <returns>导出是否成功</returns>
        public static bool ExportConfig(string exportPath)
        {
            try
            {
                if (!File.Exists(ConfigFilePath))
                {
                    Modules.LogManager.LogError("配置文件不存在，无法导出");
                    return false;
                }

                File.Copy(ConfigFilePath, exportPath, true);
                Modules.LogManager.LogInfo("配置已导出到: " + exportPath);
                return true;
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("导出配置文件失败: " + ex.Message);
                return false;
            }
        }

        /// <summary>
        /// 从指定文件导入配置
        /// </summary>
        /// <param name="importPath">导入路径</param>
        /// <returns>导入是否成功</returns>
        public static bool ImportConfig(string importPath)
        {
            try
            {
                if (!File.Exists(importPath))
                {
                    Modules.LogManager.LogError("导入文件不存在");
                    return false;
                }

                // 验证导入文件格式
                string importJson = File.ReadAllText(importPath);
                AppConfig? importedConfig = JsonSerializer.Deserialize<AppConfig>(importJson);
                if (importedConfig == null)
                {
                    Modules.LogManager.LogError("导入文件格式错误，无法解析配置");
                    return false;
                }

                // 创建当前配置的备份
                if (File.Exists(ConfigFilePath))
                {
                    string backupPath = Path.Combine(
                        Path.GetDirectoryName(ConfigFilePath) ?? string.Empty,
                        "config_import_backup_" + DateTime.Now.ToString("yyyyMMdd_HHmmss") + ".json"
                    );
                    File.Copy(ConfigFilePath, backupPath);
                    Modules.LogManager.LogInfo("配置导入前备份已创建: " + backupPath);
                }

                // 导入配置
                File.Copy(importPath, ConfigFilePath, true);
                cachedConfig = importedConfig;
                Modules.LogManager.LogInfo("配置已从导入成功: " + importPath);
                return true;
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("导入配置文件失败: " + ex.Message);
                return false;
            }
        }

        /// <summary>
        /// 获取配置文件大小（字节）
        /// </summary>
        /// <returns>配置文件大小</returns>
        public static long GetConfigFileSize()
        {
            try
            {
                if (File.Exists(ConfigFilePath))
                {
                    FileInfo fileInfo = new FileInfo(ConfigFilePath);
                    return fileInfo.Length;
                }
                return 0;
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("获取配置文件大小失败: " + ex.Message);
                return 0;
            }
        }

        /// <summary>
        /// 设置应用程序随系统启动
        /// </summary>
        /// <param name="enable">是否启用</param>
        /// <returns>操作是否成功</returns>
        public static bool SetStartupWithWindows(bool enable)
        {
            try
            {
                string appName = Application.ProductName;
                string appPath = Application.ExecutablePath;
                string registryPath = @"Software\Microsoft\Windows\CurrentVersion\Run";

                using (RegistryKey key = Registry.CurrentUser.OpenSubKey(registryPath, true))
                {
                    if (key == null)
                    {
                        Modules.LogManager.LogError("无法打开注册表项");
                        return false;
                    }

                    if (enable)
                    {
                        key.SetValue(appName, appPath);
                        Modules.LogManager.LogInfo("已设置应用程序随系统启动");
                    }
                    else
                    {
                        if (key.GetValue(appName) != null)
                        {
                            key.DeleteValue(appName, false);
                            Modules.LogManager.LogInfo("已取消应用程序随系统启动");
                        }
                    }
                }

                // 更新配置
                AppConfig config = GetConfig();
                config.General.StartWithWindows = enable;
                SaveConfig(config);

                return true;
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("设置应用程序随系统启动失败: " + ex.Message);
                return false;
            }
        }
    }
}