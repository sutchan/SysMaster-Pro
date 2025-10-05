using System;
using System.Collections.Generic;
using System.Net;
using System.Net.Http;
using System.Threading.Tasks;
using Microsoft.Win32;

namespace SysMasterPro.Modules
{
    /// <summary>
    /// 代理设置类，包含代理的详细配置
    /// </summary>
    public class ProxySettings
    {
        /// <summary>
        /// 代理名称
        /// </summary>
        public string Name { get; set; }

        /// <summary>
        /// 代理服务器地址
        /// </summary>
        public string Address { get; set; }

        /// <summary>
        /// 代理端口
        /// </summary>
        public int Port { get; set; }

        /// <summary>
        /// 是否启用代理
        /// </summary>
        public bool IsEnabled { get; set; }

        /// <summary>
        /// 例外地址列表（不使用代理的地址）
        /// </summary>
        public string BypassList { get; set; }

        /// <summary>
        /// 是否对本地地址使用代理
        /// </summary>
        public bool BypassLocal { get; set; }

        /// <summary>
        /// 代理类型（HTTP、SOCKS等）
        /// </summary>
        public string ProxyType { get; set; }
        
        /// <summary>
        /// 代理类型（与ProxyType相同，用于兼容代码）
        /// </summary>
        public string Type { get { return ProxyType; } set { ProxyType = value; } }
        
        /// <summary>
        /// 是否使用认证
        /// </summary>
        public bool UseAuthentication { get; set; }
        
        /// <summary>
        /// 用户名
        /// </summary>
        public string Username { get; set; }
        
        /// <summary>
        /// 密码
        /// </summary>
        public string Password { get; set; }

        /// <summary>
        /// 构造函数
        /// </summary>
        public ProxySettings()
        {
            Name = "默认代理";
            Address = string.Empty;
            Port = 8080;
            IsEnabled = false;
            BypassList = "localhost;127.*;10.*;192.168.*";
            BypassLocal = true;
            ProxyType = "HTTP";
            Username = string.Empty;
            Password = string.Empty;
        }

        /// <summary>
        /// 重写ToString方法，返回代理的字符串表示
        /// </summary>
        /// <returns>代理的字符串表示</returns>
        public override string ToString()
        {
            if (string.IsNullOrEmpty(Address))
                return "未配置代理";
            
            return $"{Name}: {Address}:{Port} {(IsEnabled ? "(已启用)" : "(已禁用)")}";
        }
    }

    /// <summary>
    /// 代理管理类，负责管理系统网络代理设置
    /// </summary>
    public class ProxyManager
    {
        // 代理配置的注册表路径
        private const string InternetSettingsKey = @"Software\Microsoft\Windows\CurrentVersion\Internet Settings";

        // 代理历史记录
        private List<ProxySettings> proxyHistory = new List<ProxySettings>();

        /// <summary>
        /// 构造函数
        /// </summary>
        public ProxyManager()
        {
            Modules.LogManager.LogInfo("代理管理模块已初始化");
            LoadProxyHistory();
        }

        /// <summary>
        /// 代理管理器配置
        /// </summary>
        public ProxyManagerConfig Config
        {
            get { return ConfigManager.GetConfig().ProxyManager; }
            set { ConfigManager.GetConfig().ProxyManager = value; }
        }

        /// <summary>
        /// 获取当前系统代理设置
        /// </summary>
        /// <returns>代理设置对象</returns>
        public ProxySettings GetCurrentProxySettings()
        {
            ProxySettings settings = new ProxySettings();
            try
            {
                using (RegistryKey? key = Registry.CurrentUser.OpenSubKey(InternetSettingsKey, false))
                {
                    if (key != null)
                    {
                        // 获取代理服务器地址和端口
                        object? proxyServerObj = key.GetValue("ProxyServer", "");
                        string proxyServer = proxyServerObj?.ToString() ?? string.Empty;
                        if (!string.IsNullOrEmpty(proxyServer))
                        {
                            // 解析代理服务器地址和端口
                            string[] parts = proxyServer.Split(':');
                            if (parts.Length >= 2 && !string.IsNullOrEmpty(parts[0]))
                            {
                                settings.Address = parts[0];
                                if (parts.Length >= 2 && !string.IsNullOrEmpty(parts[1]) && int.TryParse(parts[1], out int port))
                                {
                                    settings.Port = port;
                                }
                            }
                        }

                        // 检查代理是否启用
                        object? proxyEnableObj = key.GetValue("ProxyEnable", 0);
                        int proxyEnable = proxyEnableObj is int ? (int)proxyEnableObj : 0;
                        settings.IsEnabled = proxyEnable == 1;

                        // 获取例外列表
                        object? bypassListObj = key.GetValue("ProxyOverride", "localhost;127.*;10.*;192.168.*");
                        string bypassList = bypassListObj?.ToString() ?? "localhost;127.*;10.*;192.168.*";
                        settings.BypassList = bypassList;

                        // 检查是否绕过本地地址
                        if (!string.IsNullOrEmpty(bypassList))
                        {
                            settings.BypassLocal = bypassList.Contains("<local>");
                        }
                    }
                }
                Modules.LogManager.LogInfo("已获取当前代理设置");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("获取代理设置失败: " + ex.Message);
            }
            return settings;
        }

        /// <summary>
        /// 设置系统代理
        /// </summary>
        /// <param name="settings">代理设置对象</param>
        /// <returns>操作是否成功</returns>
        public bool SetSystemProxy(ProxySettings settings)
        {
            try
            {
                using (RegistryKey? key = Registry.CurrentUser.OpenSubKey(InternetSettingsKey, true))
                {
                    if (key != null)
                    {
                        // 设置代理服务器
                        if (settings.IsEnabled && !string.IsNullOrEmpty(settings.Address) && settings.Port > 0)
                        {
                            key.SetValue("ProxyServer", $"{settings.Address}:{settings.Port}");
                            key.SetValue("ProxyEnable", 1, RegistryValueKind.DWord);
                            
                            // 设置例外列表
                            string bypassList = settings.BypassList;
                            if (settings.BypassLocal && !bypassList.Contains("<local>"))
                            {
                                bypassList += ";<local>";
                            }
                            key.SetValue("ProxyOverride", bypassList);
                        }
                        else
                        {
                            // 禁用代理
                            key.SetValue("ProxyEnable", 0, RegistryValueKind.DWord);
                        }

                        // 刷新系统代理设置
                        RefreshSystemProxySettings();

                        // 保存到历史记录
                        SaveProxyToHistory(settings);

                        Modules.LogManager.LogInfo(settings.IsEnabled ? 
                            $"已启用代理: {settings.Address}:{settings.Port}" : 
                            "已禁用代理");
                        return true;
                    }
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("设置代理失败: " + ex.Message);
            }
            return false;
        }

        /// <summary>
        /// 刷新系统代理设置
        /// </summary>
        private void RefreshSystemProxySettings()
        {
            try
            {
                // 发送WM_SETTINGCHANGE消息通知系统设置已更改
                const int WM_SETTINGCHANGE = 0x001A;
                const int SMTO_ABORTIFHUNG = 0x0002;
                IntPtr result;

                Win32.SendMessageTimeout(
                    Win32.HWND_BROADCAST,
                    WM_SETTINGCHANGE,
                    IntPtr.Zero,
                    "Internet Settings",
                    SMTO_ABORTIFHUNG,
                    5000,
                    out result);
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("刷新代理设置失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 测试代理连接
        /// </summary>
        /// <param name="settings">要测试的代理设置</param>
        /// <param name="testUrl">测试URL</param>
        /// <returns>测试结果</returns>
        public async Task<(bool success, string message)> TestProxyConnectionAsync(ProxySettings settings, string testUrl = "https://www.google.com")
        {
            try
            {
                if (!settings.IsEnabled || string.IsNullOrEmpty(settings.Address) || settings.Port <= 0)
                {
                    return (false, "代理未启用或配置不正确");
                }

                using (HttpClientHandler handler = new HttpClientHandler())
                {
                    handler.Proxy = new WebProxy($"{settings.Address}:{settings.Port}", true);
                    handler.UseProxy = true;
                    
                    using (HttpClient client = new HttpClient(handler))
                    {
                        client.Timeout = TimeSpan.FromSeconds(10);
                        
                        Modules.LogManager.LogInfo($"正在测试代理连接: {settings.Address}:{settings.Port} 到 {testUrl}");
                        HttpResponseMessage response = await client.GetAsync(testUrl);
                        
                        if (response.IsSuccessStatusCode)
                        {
                            Modules.LogManager.LogInfo("代理连接测试成功");
                            return (true, $"代理连接成功! 状态码: {response.StatusCode}");
                        }
                        else
                        {
                            Modules.LogManager.LogWarning($"代理连接测试失败，状态码: {response.StatusCode}");
                            return (false, $"代理连接失败，状态码: {response.StatusCode}");
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("代理连接测试异常: " + ex.Message);
                return (false, "代理连接测试异常: " + ex.Message);
            }
        }

        /// <summary>
        /// 保存代理设置到历史记录
        /// </summary>
        /// <param name="settings">要保存的代理设置</param>
        private void SaveProxyToHistory(ProxySettings settings)
        {
            try
            {
                if (string.IsNullOrEmpty(settings.Address))
                    return;

                // 移除相同的代理配置
                proxyHistory.RemoveAll(p => p.Address == settings.Address && p.Port == settings.Port);

                // 添加到历史记录开头
                proxyHistory.Insert(0, new ProxySettings
                {
                    Name = settings.Name,
                    Address = settings.Address,
                    Port = settings.Port,
                    BypassList = settings.BypassList,
                    BypassLocal = settings.BypassLocal,
                    ProxyType = settings.ProxyType
                });

                // 限制历史记录数量
                AppConfig config = ConfigManager.GetConfig();
                int maxHistorySize = config.Proxy.MaxHistorySize > 0 ? config.Proxy.MaxHistorySize : 10;
                if (proxyHistory.Count > maxHistorySize)
                {
                    proxyHistory.RemoveRange(maxHistorySize, proxyHistory.Count - maxHistorySize);
                }

                // 保存历史记录
                SaveProxyHistory();
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("保存代理历史记录失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 保存代理历史记录到配置文件
        /// </summary>
        private void SaveProxyHistory()
        {
            try
            {
                AppConfig config = ConfigManager.GetConfig();
                if (config.Proxy.SaveProxyHistory)
                {
                    // 这里可以实现将代理历史保存到配置文件的逻辑
                    // 简化版实现：只保存最近使用的代理
                    if (proxyHistory.Count > 0)
                    {
                        config.Proxy.LastUsedProxy = $"{proxyHistory[0].Address}:{proxyHistory[0].Port}";
                        ConfigManager.SaveConfig(config);
                    }
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("保存代理历史记录失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 加载代理历史记录
        /// </summary>
        private void LoadProxyHistory()
        {
            try
            {
                // 简化版实现：只加载最近使用的代理
                AppConfig config = ConfigManager.GetConfig();
                if (!string.IsNullOrEmpty(config.Proxy.LastUsedProxy))
                {
                    string[] parts = config.Proxy.LastUsedProxy.Split(':');
                    if (parts.Length >= 2 && int.TryParse(parts[1], out int port))
                    {
                        proxyHistory.Add(new ProxySettings
                        {
                            Name = "最近使用",
                            Address = parts[0],
                            Port = port,
                            BypassList = config.Proxy.SaveProxyHistory ? 
                                "localhost;127.*;10.*;192.168.*" : ""
                        });
                    }
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("加载代理历史记录失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 获取代理历史记录
        /// </summary>
        /// <returns>代理历史记录列表</returns>
        public List<ProxySettings> GetProxyHistory()
        {
            return new List<ProxySettings>(proxyHistory);
        }

        /// <summary>
        /// 清除代理历史记录
        /// </summary>
        public void ClearProxyHistory()
        {
            try
            {
                proxyHistory.Clear();
                SaveProxyHistory();
                Modules.LogManager.LogInfo("代理历史记录已清除");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("清除代理历史记录失败: " + ex.Message);
            }
        }
    }

    /// <summary>
    /// Win32 API 封装类
    /// </summary>
    internal static class Win32
    {
        public static readonly IntPtr HWND_BROADCAST = new IntPtr(0xffff);

        [System.Runtime.InteropServices.DllImport("user32.dll", SetLastError = true, CharSet = System.Runtime.InteropServices.CharSet.Auto)]
        public static extern IntPtr SendMessageTimeout(
            IntPtr hWnd,
            uint Msg,
            IntPtr wParam,
            string lParam,
            uint fuFlags,
            uint uTimeout,
            out IntPtr lpdwResult);
    }
}