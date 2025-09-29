/////////////////////////////////////////////////////////////////////////////
// 版权所有 (C) 2025 SysMasterPro 开发团队
// 文件名称：ProxyManager.cs
// 文件功能：代理管理模块，负责系统代理设置的管理
// 创建日期：2025-01-15
// 最后修改：2025-09-29
/////////////////////////////////////////////////////////////////////////////
using System;
using System.Net;
using System.Net.Http;
using System.Runtime.InteropServices;
using System.Threading.Tasks;
using Microsoft.Win32;

namespace SysMasterPro.Modules
{
    /// <summary>
    /// 代理设置类，用于存储代理配置信息
    /// </summary>
    public class ProxySettings
    {
        /// <summary>
        /// 是否启用代理
        /// </summary>
        public bool Enabled { get; set; }
        
        /// <summary>
        /// 代理服务器地址
        /// </summary>
        public string? ServerAddress { get; set; }
        
        /// <summary>
        /// 代理服务器端口
        /// </summary>
        public int Port { get; set; }
        
        /// <summary>
        /// 不使用代理的地址列表
        /// </summary>
        public string? Exceptions { get; set; }
    }

    /// <summary>
    /// 代理管理类，用于设置和管理系统代理
    /// </summary>
    public class ProxyManager
    {
        private const string InternetSettingsKeyPath = @"Software\Microsoft\Windows\CurrentVersion\Internet Settings";

        [DllImport("wininet.dll")]
        private static extern bool InternetSetOption(IntPtr hInternet, int dwOption, IntPtr lpBuffer, int dwBufferLength);

        /// <summary>
        /// 获取当前系统代理设置
        /// </summary>
        public ProxySettings GetCurrentSettings()
        {
            var settings = new ProxySettings();

            try
            {
                using (var key = Registry.CurrentUser.OpenSubKey(InternetSettingsKeyPath))
                {
                    if (key != null)
                    {
                        // 读取代理启用状态
                        var proxyEnable = key.GetValue("ProxyEnable");
                        settings.Enabled = proxyEnable != null && (int)proxyEnable == 1;

                        // 读取代理服务器地址和端口
                        var proxyServer = key.GetValue("ProxyServer") as string;
                        if (!string.IsNullOrEmpty(proxyServer))
                        {
                            var parts = proxyServer.Split(':');
                            settings.ServerAddress = parts[0];
                            if (parts.Length > 1 && int.TryParse(parts[1], out int port))
                            {
                                settings.Port = port;
                            }
                            else
                            {
                                settings.Port = 8080; // 默认端口
                            }
                        }

                        // 读取例外地址
                        var proxyOverride = key.GetValue("ProxyOverride") as string;
                        settings.Exceptions = proxyOverride ?? "<local>";
                    }
                }
            }
            catch (Exception ex)
            {
                Console.WriteLine($"获取代理设置时出错: {ex.Message}");
            }

            return settings;
        }

        /// <summary>
        /// 应用代理设置
        /// </summary>
        /// <param name="settings">代理设置</param>
        public bool ApplySettings(ProxySettings settings)
        {
            try
            {
                using (var key = Registry.CurrentUser.OpenSubKey(InternetSettingsKeyPath, true))
                {
                    if (key == null)
                        return false;

                    // 设置代理启用状态
                    key.SetValue("ProxyEnable", settings.Enabled ? 1 : 0, RegistryValueKind.DWord);

                    if (settings.Enabled)
                    {
                        // 设置代理服务器地址和端口
                        key.SetValue("ProxyServer", $"{settings.ServerAddress}:{settings.Port}");
                        
                        // 设置例外地址
                        key.SetValue("ProxyOverride", settings.Exceptions ?? "<local>");
                    }
                }

                // 刷新系统设置
                RefreshInternetSettings();
                return true;
            }
            catch (Exception ex)
            {
                Console.WriteLine($"应用代理设置时出错: {ex.Message}");
                return false;
            }
        }

        /// <summary>
        /// 禁用系统代理
        /// </summary>
        public bool DisableProxy()
        {
            try
            {
                using (var key = Registry.CurrentUser.OpenSubKey(InternetSettingsKeyPath, true))
                {
                    if (key == null)
                        return false;

                    key.SetValue("ProxyEnable", 0, RegistryValueKind.DWord);
                }

                // 刷新系统设置
                RefreshInternetSettings();
                return true;
            }
            catch (Exception ex)
            {
                Console.WriteLine($"禁用代理时出错: {ex.Message}");
                return false;
            }
        }

        /// <summary>
        /// 测试代理连接
        /// </summary>
        /// <param name="url">测试URL</param>
        /// <param name="timeoutMs">超时时间（毫秒）</param>
        public bool TestConnection(string url, int timeoutMs = 5000)
        {
            try
            {
                using (var client = new HttpClient())
                {
                    client.Timeout = TimeSpan.FromMilliseconds(timeoutMs);
                    var response = client.GetAsync(url).Result;
                    return response.IsSuccessStatusCode;
                }
            }
            catch
            {
                return false;
            }
        }

        /// <summary>
        /// 刷新系统Internet设置
        /// </summary>
        private void RefreshInternetSettings()
        {
            // 这些常量定义在 wininet.h 中
            const int INTERNET_OPTION_SETTINGS_CHANGED = 39;
            const int INTERNET_OPTION_REFRESH = 37;

            InternetSetOption(IntPtr.Zero, INTERNET_OPTION_SETTINGS_CHANGED, IntPtr.Zero, 0);
            InternetSetOption(IntPtr.Zero, INTERNET_OPTION_REFRESH, IntPtr.Zero, 0);
        }
    }
}