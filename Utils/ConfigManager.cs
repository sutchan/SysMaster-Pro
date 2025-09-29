/////////////////////////////////////////////////////////////////////////////
// 版权所有 (C) 2025 SysMasterPro 开发团队
// 文件名称：ConfigManager.cs
// 文件功能：配置管理模块，负责配置文件的读取、保存和管理
// 创建日期：2025-01-15
// 最后修改：2025-09-29
/////////////////////////////////////////////////////////////////////////////
using System;
using System.IO;
using System.Text.Json;

namespace SysMasterPro.Utils
{
    // TranslationManager已经在当前命名空间中，无需额外引用
    /// <summary>
    /// 应用程序配置类
    /// </summary>
    public class AppConfig
    {
        public GeneralConfig General { get; set; } = new GeneralConfig();
        public PerformanceConfig Performance { get; set; } = new PerformanceConfig();
        public ProxyConfig Proxy { get; set; } = new ProxyConfig();
        public MemoryConfig Memory { get; set; } = new MemoryConfig();
    }

    /// <summary>
    /// 通用配置
    /// </summary>
    public class GeneralConfig
    {
        public bool MinimizeToTray { get; set; } = true;
        public bool StartWithWindows { get; set; } = false;
        public bool CheckUpdatesAutomatically { get; set; } = true;
        public string Theme { get; set; } = "light";
        public string Language { get; set; } = "en"; // 默认使用英语
    }

    /// <summary>
    /// 性能监控配置
    /// </summary>
    public class PerformanceConfig
    {
        public int UpdateIntervalMs { get; set; } = 1000;
        public int HistoryLengthMinutes { get; set; } = 10;
        public bool ShowCpuGraph { get; set; } = true;
        public bool ShowMemoryGraph { get; set; } = true;
        public bool ShowDiskGraph { get; set; } = true;
        public bool ShowNetworkGraph { get; set; } = true;
    }

    /// <summary>
    /// 代理配置
    /// </summary>
    public class ProxyConfig
    {
        public ProxySettingItem[] LastUsedSettings { get; set; } = new ProxySettingItem[0];
    }

    /// <summary>
    /// 代理设置项
    /// </summary>
    public class ProxySettingItem
        {
            public string Name { get; set; } = "默认代理";
            public string Address { get; set; } = "127.0.0.1";
            public int Port { get; set; } = 8080;
            public string Exceptions { get; set; } = "<local>";
        }

    /// <summary>
    /// 内存优化配置
    /// </summary>
    public class MemoryConfig
    {
        public int AutoCleanThresholdPercent { get; set; } = 80;
        public int AutoCleanIntervalMinutes { get; set; } = 0;
        public bool ShowNotificationAfterClean { get; set; } = true;
    }

    /// <summary>
    /// 配置管理类，用于读取和保存应用程序配置
    /// </summary>
    public static class ConfigManager
    {
        private static readonly string ConfigFilePath = Path.Combine(
            AppDomain.CurrentDomain.BaseDirectory, "config.json");
        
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
                    var config = JsonSerializer.Deserialize<AppConfig>(json);
                    cachedConfig = config ?? CreateDefaultConfig();
                    return cachedConfig;
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine(TranslationManager.Instance.GetString("读取配置文件时出错: {0}", ex.Message));
            }

            // 如果配置文件不存在或读取失败，创建默认配置
            cachedConfig = CreateDefaultConfig();
            SaveConfig(cachedConfig);
            return cachedConfig;
        }

        /// <summary>
        /// 保存应用程序配置
        /// </summary>
        /// <param name="config">配置对象</param>
        public static void SaveConfig(AppConfig config)
        {
            try
            {
                var options = new JsonSerializerOptions
                {
                    WriteIndented = true
                };
                string json = JsonSerializer.Serialize(config, options);
                File.WriteAllText(ConfigFilePath, json);
                cachedConfig = config;
            }
            catch (Exception ex)
            {
                Console.WriteLine(TranslationManager.Instance.GetString("保存配置文件时出错: {0}", ex.Message));
            }
        }

        /// <summary>
        /// 创建默认配置
        /// </summary>
        private static AppConfig CreateDefaultConfig()
        {
            return new AppConfig
            {
                General = new GeneralConfig(),
                Performance = new PerformanceConfig(),
                Proxy = new ProxyConfig
                {
                    LastUsedSettings = new[]
                    {
                        new ProxySettingItem
                        {
                            Name = "默认代理",
                            Address = "127.0.0.1",
                            Port = 8080,
                            Exceptions = "<local>"
                        }
                    }
                },
                Memory = new MemoryConfig()
            };
        }
    }
}