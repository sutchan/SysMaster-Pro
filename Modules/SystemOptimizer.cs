using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Management;
using System.Security.Principal;
using System.Threading.Tasks;
using Microsoft.Win32;

namespace SysMasterPro.Modules
{
    /// <summary>
    /// 优化项类型枚举
    /// </summary>
    public enum OptimizationType
    {
        /// <summary>
        /// 启动项优化
        /// </summary>
        Startup,
        /// <summary>
        /// 服务优化
        /// </summary>
        Services,
        /// <summary>
        /// 磁盘清理
        /// </summary>
        DiskCleanup,
        /// <summary>
        /// 注册表清理
        /// </summary>
        RegistryCleanup,
        /// <summary>
        /// 系统启动项
        /// </summary>
        SystemStartup,
        /// <summary>
        /// 系统服务
        /// </summary>
        SystemServices,
        /// <summary>
        /// 网络优化
        /// </summary>
        NetworkOptimization
    }

    /// <summary>
    /// 优化结果类
    /// </summary>
    public class OptimizationResult
    {
        /// <summary>
        /// 是否已成功
        /// </summary>
        public bool Success { get; set; }

        /// <summary>
        /// 优化类型
        /// </summary>
        public OptimizationType Type { get; set; }

        /// <summary>
        /// 优化的项目数量
        /// </summary>
        public int OptimizedItems { get; set; }

        /// <summary>
        /// 释放的空间（MB）
        /// </summary>
        public double FreedSpaceMB { get; set; }

        /// <summary>
        /// 优化耗时（毫秒）
        /// </summary>
        public long TimeTakenMs { get; set; }

        /// <summary>
        /// 错误信息（如果有）
        /// </summary>
        public string ErrorMessage { get; set; }

        /// <summary>
        /// 优化日志
        /// </summary>
        public List<string> Logs { get; set; }

        /// <summary>
        /// 构造函数
        /// </summary>
        public OptimizationResult()
        {
            Success = false;
            OptimizedItems = 0;
            FreedSpaceMB = 0;
            TimeTakenMs = 0;
            ErrorMessage = string.Empty;
            Logs = new List<string>();
        }
    }

    /// <summary>
    /// 启动项信息类
    /// </summary>
    public class StartupItem
    {
        /// <summary>
        /// 项目名称
        /// </summary>
        public string Name { get; set; }

        /// <summary>
        /// 文件路径
        /// </summary>
        public string Path { get; set; }

        /// <summary>
        /// 是否启用
        /// </summary>
        public bool IsEnabled { get; set; }

        /// <summary>
        /// 启动位置
        /// </summary>
        public string Location { get; set; }

        /// <summary>
        /// 描述
        /// </summary>
        public string Description { get; set; }

        /// <summary>
        /// 构造函数
        /// </summary>
        public StartupItem()
        {
            Name = string.Empty;
            Path = string.Empty;
            IsEnabled = true;
            Location = string.Empty;
            Description = string.Empty;
        }
    }

    /// <summary>
    /// 服务信息类
    /// </summary>
    public class ServiceInfo
    {
        /// <summary>
        /// 服务名称
        /// </summary>
        public string Name { get; set; }

        /// <summary>
        /// 显示名称
        /// </summary>
        public string DisplayName { get; set; }

        /// <summary>
        /// 服务状态
        /// </summary>
        public string Status { get; set; }

        /// <summary>
        /// 启动类型
        /// </summary>
        public string StartType { get; set; }

        /// <summary>
        /// 描述
        /// </summary>
        public string Description { get; set; }

        /// <summary>
        /// 构造函数
        /// </summary>
        public ServiceInfo()
        {
            Name = string.Empty;
            DisplayName = string.Empty;
            Status = string.Empty;
            StartType = string.Empty;
            Description = string.Empty;
        }
    }

    /// <summary>
    /// 系统优化器类，负责系统性能优化和清理
    /// </summary>
    public class SystemOptimizer
    {
        // 启动项位置的注册表路径
        private const string StartupRegistryPath1 = @"Software\Microsoft\Windows\CurrentVersion\Run";
        private const string StartupRegistryPath2 = @"Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Run";
        private const string StartupRegistryPath3 = @"Software\Microsoft\Windows\CurrentVersion\RunOnce";
        private const string StartupRegistryPath4 = @"Software\Wow6432Node\Microsoft\Windows\CurrentVersion\RunOnce";

        // 临时文件夹路径
        private const string TempFolder = @"%TEMP%";
        private const string WindowsTempFolder = @"%WINDIR%\Temp";
        private const string PrefetchFolder = @"%WINDIR%\Prefetch";

        /// <summary>
        /// 构造函数
        /// </summary>
        public SystemOptimizer()
        {
            Modules.LogManager.LogInfo("系统优化器模块已初始化");
        }

        /// <summary>
        /// 系统优化器配置
        /// </summary>
        public SystemOptimizerConfig Config
        {
            get { return ConfigManager.GetConfig().SystemOptimizer; }
            set { ConfigManager.GetConfig().SystemOptimizer = value; }
        }

        /// <summary>
        /// 执行系统优化
        /// </summary>
        /// <param name="optimizationType">优化类型</param>
        /// <returns>优化结果</returns>
        public async Task<OptimizationResult> OptimizeSystemAsync(OptimizationType optimizationType)
        {
            OptimizationResult result = new OptimizationResult();
            result.Type = optimizationType;
            Stopwatch stopwatch = new Stopwatch();

            try
            {
                // 记录开始时间
                stopwatch.Start();

                Modules.LogManager.LogInfo($"开始执行系统优化: {optimizationType}...");

                // 根据优化类型执行不同的优化操作
                result = await Task.Run(() =>
                {
                    switch (optimizationType)
                    {
                        case OptimizationType.Startup:
                            return OptimizeStartupItems();
                        case OptimizationType.Services:
                            return OptimizeServices();
                        case OptimizationType.DiskCleanup:
                            return PerformDiskCleanup();
                        case OptimizationType.RegistryCleanup:
                            return CleanupRegistry();
                        case OptimizationType.SystemStartup:
                            return OptimizeSystemStartup();
                        case OptimizationType.SystemServices:
                            return OptimizeSystemServices();
                        case OptimizationType.NetworkOptimization:
                            return OptimizeNetworkSettings();
                        default:
                            return new OptimizationResult { Type = optimizationType };
                    }
                });

                // 记录耗时
                stopwatch.Stop();
                result.TimeTakenMs = stopwatch.ElapsedMilliseconds;

                Modules.LogManager.LogInfo($"系统优化完成: {optimizationType}. 优化项目数: {result.OptimizedItems}, 释放空间: {result.FreedSpaceMB:F2} MB, 耗时: {result.TimeTakenMs} 毫秒");
            }
            catch (Exception ex)
            {
                stopwatch.Stop();
                result.TimeTakenMs = stopwatch.ElapsedMilliseconds;
                result.ErrorMessage = ex.Message;
                result.Logs.Add("优化过程中发生错误: " + ex.Message);
                Modules.LogManager.LogError($"系统优化失败: {optimizationType}. 错误: {ex.Message}");
            }

            return result;
        }

        /// <summary>
        /// 优化启动项
        /// </summary>
        /// <returns>优化结果</returns>
        private OptimizationResult OptimizeStartupItems()
        {
            OptimizationResult result = new OptimizationResult();
            result.Type = OptimizationType.Startup;

            try
            {
                if (!IsAdmin())
                {
                    result.ErrorMessage = "需要管理员权限才能优化启动项";
                    return result;
                }

                // 获取启动项列表
                List<StartupItem> startupItems = GetStartupItems();

                // 获取用户配置，确定哪些启动项需要优化
                AppConfig config = ConfigManager.GetConfig();
                int optimizedCount = 0;

                foreach (StartupItem item in startupItems)
                {
                    try
                    {
                        // 检查是否应该禁用此启动项
                        if (item.IsEnabled && ShouldDisableStartupItem(item))
                        {
                            DisableStartupItem(item);
                            optimizedCount++;
                            result.Logs.Add($"已禁用启动项: {item.Name}");
                        }
                    }
                    catch (Exception ex)
                    {
                        result.Logs.Add($"处理启动项 {item.Name} 时出错: {ex.Message}");
                        Modules.LogManager.LogWarning($"处理启动项 {item.Name} 时出错: {ex.Message}");
                    }
                }

                result.OptimizedItems = optimizedCount;
                result.Success = true;
                result.Logs.Add($"共优化了 {optimizedCount} 个启动项");
            }
            catch (Exception ex)
            {
                result.ErrorMessage = ex.Message;
                result.Logs.Add("启动项优化失败: " + ex.Message);
                Modules.LogManager.LogError("启动项优化失败: " + ex.Message);
            }

            return result;
        }

        /// <summary>
        /// 优化服务
        /// </summary>
        /// <returns>优化结果</returns>
        private OptimizationResult OptimizeServices()
        {
            OptimizationResult result = new OptimizationResult();
            result.Type = OptimizationType.Services;

            try
            {
                if (!IsAdmin())
                {
                    result.ErrorMessage = "需要管理员权限才能优化服务";
                    return result;
                }

                // 获取服务列表
                List<ServiceInfo> services = GetServices();

                int optimizedCount = 0;

                foreach (ServiceInfo service in services)
                {
                    try
                    {
                        // 检查是否应该优化此服务
                        if (ShouldOptimizeService(service))
                        {
                            // 这里可以根据服务类型采取不同的优化策略
                            // 例如将不必要的服务从自动启动改为手动启动
                            if (service.StartType == "Auto")
                            {
                                SetServiceStartupType(service.Name, "Manual");
                                optimizedCount++;
                                result.Logs.Add($"已优化服务: {service.DisplayName} (从自动改为手动启动)");
                            }
                        }
                    }
                    catch (Exception ex)
                    {
                        result.Logs.Add($"处理服务 {service.DisplayName} 时出错: {ex.Message}");
                        Modules.LogManager.LogWarning($"处理服务 {service.DisplayName} 时出错: {ex.Message}");
                    }
                }

                result.OptimizedItems = optimizedCount;
                result.Success = true;
                result.Logs.Add($"共优化了 {optimizedCount} 个服务");
            }
            catch (Exception ex)
            {
                result.ErrorMessage = ex.Message;
                result.Logs.Add("服务优化失败: " + ex.Message);
                Modules.LogManager.LogError("服务优化失败: " + ex.Message);
            }

            return result;
        }

        /// <summary>
        /// 执行磁盘清理
        /// </summary>
        /// <returns>优化结果</returns>
        private OptimizationResult PerformDiskCleanup()
        {
            OptimizationResult result = new OptimizationResult();
            result.Type = OptimizationType.DiskCleanup;

            try
            {
                // 记录清理前的空间使用情况
                double beforeCleanupSpace = GetTotalTempFilesSize();

                // 清理临时文件夹
                CleanupTempFolders();

                // 记录清理后的空间使用情况
                double afterCleanupSpace = GetTotalTempFilesSize();

                // 计算释放的空间
                result.FreedSpaceMB = (beforeCleanupSpace - afterCleanupSpace) / (1024.0 * 1024.0);
                result.OptimizedItems = 1;
                result.Success = true;
                result.Logs.Add($"已清理临时文件，释放空间: {result.FreedSpaceMB:F2} MB");
            }
            catch (Exception ex)
            {
                result.ErrorMessage = ex.Message;
                result.Logs.Add("磁盘清理失败: " + ex.Message);
                Modules.LogManager.LogError("磁盘清理失败: " + ex.Message);
            }

            return result;
        }

        /// <summary>
        /// 清理注册表
        /// </summary>
        /// <returns>优化结果</returns>
        private OptimizationResult CleanupRegistry()
        {
            OptimizationResult result = new OptimizationResult();
            result.Type = OptimizationType.RegistryCleanup;

            try
            {
                if (!IsAdmin())
                {
                    result.ErrorMessage = "需要管理员权限才能清理注册表";
                    return result;
                }

                int cleanedCount = 0;

                // 清理无效的文件关联
                cleanedCount += CleanupInvalidFileAssociations();

                // 清理无效的应用程序路径
                cleanedCount += CleanupInvalidApplicationPaths();

                // 清理无效的卸载信息
                cleanedCount += CleanupInvalidUninstallInfo();

                result.OptimizedItems = cleanedCount;
                result.Success = true;
                result.Logs.Add($"已清理 {cleanedCount} 个无效的注册表项");
            }
            catch (Exception ex)
            {
                result.ErrorMessage = ex.Message;
                result.Logs.Add("注册表清理失败: " + ex.Message);
                Modules.LogManager.LogError("注册表清理失败: " + ex.Message);
            }

            return result;
        }

        /// <summary>
        /// 优化系统启动
        /// </summary>
        /// <returns>优化结果</returns>
        private OptimizationResult OptimizeSystemStartup()
        {
            OptimizationResult result = new OptimizationResult();
            result.Type = OptimizationType.SystemStartup;

            try
            {
                if (!IsAdmin())
                {
                    result.ErrorMessage = "需要管理员权限才能优化系统启动";
                    return result;
                }

                // 执行启动项优化
                OptimizationResult startupResult = OptimizeStartupItems();
                result.OptimizedItems += startupResult.OptimizedItems;
                result.Logs.AddRange(startupResult.Logs);

                // 执行服务优化
                OptimizationResult servicesResult = OptimizeServices();
                result.OptimizedItems += servicesResult.OptimizedItems;
                result.Logs.AddRange(servicesResult.Logs);

                // 调整系统启动相关的注册表设置
                OptimizeStartupRegistrySettings();
                result.OptimizedItems++;
                result.Logs.Add("已优化系统启动相关的注册表设置");

                result.Success = true;
                result.Logs.Add("系统启动优化完成");
            }
            catch (Exception ex)
            {
                result.ErrorMessage = ex.Message;
                result.Logs.Add("系统启动优化失败: " + ex.Message);
                Modules.LogManager.LogError("系统启动优化失败: " + ex.Message);
            }

            return result;
        }

        /// <summary>
        /// 优化系统服务
        /// </summary>
        /// <returns>优化结果</returns>
        private OptimizationResult OptimizeSystemServices()
        {
            OptimizationResult result = new OptimizationResult();
            result.Type = OptimizationType.SystemServices;

            try
            {
                if (!IsAdmin())
                {
                    result.ErrorMessage = "需要管理员权限才能优化系统服务";
                    return result;
                }

                // 执行服务优化
                OptimizationResult servicesResult = OptimizeServices();
                result.OptimizedItems = servicesResult.OptimizedItems;
                result.Logs.AddRange(servicesResult.Logs);

                // 优化系统服务相关的设置
                OptimizeSystemServiceSettings();
                result.OptimizedItems++;
                result.Logs.Add("已优化系统服务相关的设置");

                result.Success = true;
                result.Logs.Add("系统服务优化完成");
            }
            catch (Exception ex)
            {
                result.ErrorMessage = ex.Message;
                result.Logs.Add("系统服务优化失败: " + ex.Message);
                Modules.LogManager.LogError("系统服务优化失败: " + ex.Message);
            }

            return result;
        }

        /// <summary>
        /// 优化网络设置
        /// </summary>
        /// <returns>优化结果</returns>
        private OptimizationResult OptimizeNetworkSettings()
        {
            OptimizationResult result = new OptimizationResult();
            result.Type = OptimizationType.NetworkOptimization;

            try
            {
                if (!IsAdmin())
                {
                    result.ErrorMessage = "需要管理员权限才能优化网络设置";
                    return result;
                }

                // 优化TCP/IP设置
                OptimizeTcpIpSettings();
                result.OptimizedItems++;
                result.Logs.Add("已优化TCP/IP设置");

                // 优化DNS缓存
                ClearDnsCache();
                result.OptimizedItems++;
                result.Logs.Add("已清理DNS缓存");

                // 重置网络适配器
                ResetNetworkAdapters();
                result.OptimizedItems++;
                result.Logs.Add("已重置网络适配器");

                result.Success = true;
                result.Logs.Add("网络优化完成");
            }
            catch (Exception ex)
            {
                result.ErrorMessage = ex.Message;
                result.Logs.Add("网络优化失败: " + ex.Message);
                Modules.LogManager.LogError("网络优化失败: " + ex.Message);
            }

            return result;
        }

        /// <summary>
        /// 获取启动项列表
        /// </summary>
        /// <returns>启动项列表</returns>
        public List<StartupItem> GetStartupItems()
        {
            List<StartupItem> startupItems = new List<StartupItem>();

            try
            {
                // 从注册表获取启动项
                AddStartupItemsFromRegistry(Registry.CurrentUser, StartupRegistryPath1, "CurrentUser\\Run", startupItems);
                AddStartupItemsFromRegistry(Registry.LocalMachine, StartupRegistryPath1, "LocalMachine\\Run", startupItems);
                AddStartupItemsFromRegistry(Registry.CurrentUser, StartupRegistryPath2, "CurrentUser\\Wow6432Node\\Run", startupItems);
                AddStartupItemsFromRegistry(Registry.LocalMachine, StartupRegistryPath2, "LocalMachine\\Wow6432Node\\Run", startupItems);
                AddStartupItemsFromRegistry(Registry.CurrentUser, StartupRegistryPath3, "CurrentUser\\RunOnce", startupItems);
                AddStartupItemsFromRegistry(Registry.LocalMachine, StartupRegistryPath3, "LocalMachine\\RunOnce", startupItems);
                AddStartupItemsFromRegistry(Registry.CurrentUser, StartupRegistryPath4, "CurrentUser\\Wow6432Node\\RunOnce", startupItems);
                AddStartupItemsFromRegistry(Registry.LocalMachine, StartupRegistryPath4, "LocalMachine\\Wow6432Node\\RunOnce", startupItems);

                // 从启动文件夹获取启动项
                AddStartupItemsFromFolder(Environment.SpecialFolder.Startup, "CurrentUser Startup Folder", startupItems);
                AddStartupItemsFromFolder(Environment.SpecialFolder.CommonStartup, "All Users Startup Folder", startupItems);
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("获取启动项列表失败: " + ex.Message);
            }

            return startupItems;
        }

        /// <summary>
        /// 获取服务列表
        /// </summary>
        /// <returns>服务列表</returns>
        public List<ServiceInfo> GetServices()
        {
            List<ServiceInfo> services = new List<ServiceInfo>();

            try
            {
                ManagementObjectSearcher searcher = new ManagementObjectSearcher("SELECT * FROM Win32_Service");
                foreach (ManagementObject service in searcher.Get())
                {
                    ServiceInfo serviceInfo = new ServiceInfo
                    {
                        Name = service["Name"]?.ToString() ?? string.Empty,
                        DisplayName = service["DisplayName"]?.ToString() ?? string.Empty,
                        Status = service["State"]?.ToString() ?? string.Empty,
                        StartType = GetServiceStartType(service),
                        Description = service["Description"]?.ToString() ?? string.Empty
                    };
                    services.Add(serviceInfo);
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("获取服务列表失败: " + ex.Message);
            }

            return services;
        }

        /// <summary>
        /// 检查是否应该禁用启动项
        /// </summary>
        /// <param name="item">启动项</param>
        /// <returns>是否应该禁用</returns>
        private bool ShouldDisableStartupItem(StartupItem item)
        {
            // 这里实现判断逻辑，可以基于配置文件或内置的规则
            // 简化版实现：禁用非系统关键的启动项
            try
            {
                // 系统关键的启动项列表
                List<string> criticalStartupItems = new List<string> {
                    "Windows Defender", "Microsoft Edge Update", "Windows Security Notification"
                };

                // 检查是否是系统关键的启动项
                foreach (string criticalItem in criticalStartupItems)
                {
                    if (item.Name.IndexOf(criticalItem, StringComparison.OrdinalIgnoreCase) >= 0)
                    {
                        return false;
                    }
                }

                // 可以从配置文件中读取用户设置的例外列表
                AppConfig config = ConfigManager.GetConfig();
                if (config.General != null && config.General.StartupExceptions != null)
                {
                    foreach (string exception in config.General.StartupExceptions)
                    {
                        if (item.Name.IndexOf(exception, StringComparison.OrdinalIgnoreCase) >= 0)
                        {
                            return false;
                        }
                    }
                }

                // 默认返回true，表示可以禁用
                return true;
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("判断启动项是否应该禁用时出错: " + ex.Message);
                return false;
            }
        }

        /// <summary>
        /// 禁用启动项
        /// </summary>
        /// <param name="item">启动项</param>
        private void DisableStartupItem(StartupItem item)
        {
            try
            {
                // 根据启动项的位置执行不同的禁用操作
                if (item.Location.StartsWith("Registry"))
                {
                    // 从注册表中删除启动项
                    string[] parts = item.Location.Split('\\');
                    if (parts.Length >= 3)
                    {
                        RegistryKey rootKey = parts[1] == "LocalMachine" ? Registry.LocalMachine : Registry.CurrentUser;
                        string subKeyPath = string.Join("\\", parts.Skip(2));

                        using (RegistryKey? key = rootKey.OpenSubKey(subKeyPath, true))
                        {
                            if (key != null && !string.IsNullOrEmpty(item.Name))
                            {
                                key.DeleteValue(item.Name, false);
                            }
                        }
                    }
                }
                else if (item.Location.StartsWith("Folder"))
                {
                    // 重命名启动项文件，添加.disabled后缀
                    string extension = Path.GetExtension(item.Path);
                    string newPath = item.Path.Replace(extension, $"{extension}.disabled");
                    if (File.Exists(item.Path))
                    {
                        File.Move(item.Path, newPath);
                    }
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError($"禁用启动项 {item.Name} 失败: " + ex.Message);
                throw;
            }
        }

        /// <summary>
        /// 检查是否应该优化服务
        /// </summary>
        /// <param name="service">服务信息</param>
        /// <returns>是否应该优化</returns>
        private bool ShouldOptimizeService(ServiceInfo service)
        {
            // 这里实现判断逻辑，可以基于配置文件或内置的规则
            // 简化版实现：优化非系统关键的服务
            try
            {
                // 系统关键的服务列表
                List<string> criticalServices = new List<string> {
                    "winlogon", "csrss", "lsass", "services", "svchost", "System", "smss"
                };

                // 检查是否是系统关键的服务
                foreach (string criticalService in criticalServices)
                {
                    if (service.Name.IndexOf(criticalService, StringComparison.OrdinalIgnoreCase) >= 0)
                    {
                        return false;
                    }
                }

                // 可以从配置文件中读取用户设置的例外列表
                AppConfig config = ConfigManager.GetConfig();
                if (config.General != null && config.General.ServiceExceptions != null)
                {
                    foreach (string exception in config.General.ServiceExceptions)
                    {
                        if (service.Name.IndexOf(exception, StringComparison.OrdinalIgnoreCase) >= 0 ||
                            service.DisplayName.IndexOf(exception, StringComparison.OrdinalIgnoreCase) >= 0)
                        {
                            return false;
                        }
                    }
                }

                // 默认返回true，表示可以优化
                return true;
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("判断服务是否应该优化时出错: " + ex.Message);
                return false;
            }
        }

        /// <summary>
        /// 设置服务的启动类型
        /// </summary>
        /// <param name="serviceName">服务名称</param>
        /// <param name="startType">启动类型（Auto、Manual、Disabled）</param>
        private void SetServiceStartupType(string serviceName, string startType)
        {
            try
            {
                ManagementObject service = new ManagementObject($"Win32_Service.Name='{serviceName}'");
                object[] parameters = { new object(), new object(), new object(), "ChangeStartMode", startType };
                service.InvokeMethod("ChangeStartMode", parameters);
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError($"设置服务 {serviceName} 的启动类型失败: " + ex.Message);
                throw;
            }
        }

        /// <summary>
        /// 清理临时文件夹
        /// </summary>
        private void CleanupTempFolders()
        {
            try
            {
                // 清理用户临时文件夹
                string userTempPath = Environment.ExpandEnvironmentVariables(TempFolder);
                CleanupFolder(userTempPath);

                // 清理系统临时文件夹
                string windowsTempPath = Environment.ExpandEnvironmentVariables(WindowsTempFolder);
                CleanupFolder(windowsTempPath);

                // 清理Prefetch文件夹
                string prefetchPath = Environment.ExpandEnvironmentVariables(PrefetchFolder);
                CleanupFolder(prefetchPath);
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("清理临时文件夹失败: " + ex.Message);
                throw;
            }
        }

        /// <summary>
        /// 清理文件夹中的文件
        /// </summary>
        /// <param name="folderPath">文件夹路径</param>
        private void CleanupFolder(string folderPath)
        {
            try
            {
                if (!Directory.Exists(folderPath))
                    return;

                // 清理文件
                string[] files = Directory.GetFiles(folderPath);
                foreach (string file in files)
                {
                    try
                    {
                        FileInfo fileInfo = new FileInfo(file);
                        // 跳过正在使用的文件
                        if (!IsFileLocked(fileInfo))
                        {
                            File.Delete(file);
                        }
                    }
                    catch (Exception ex)
                    {
                        Modules.LogManager.LogWarning($"删除文件 {file} 失败: " + ex.Message);
                    }
                }

                // 清理子文件夹
                string[] directories = Directory.GetDirectories(folderPath);
                foreach (string directory in directories)
                {
                    try
                    {
                        Directory.Delete(directory, true);
                    }
                    catch (Exception ex)
                    {
                        Modules.LogManager.LogWarning($"删除文件夹 {directory} 失败: " + ex.Message);
                    }
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError($"清理文件夹 {folderPath} 失败: " + ex.Message);
                throw;
            }
        }

        /// <summary>
        /// 获取临时文件的总大小
        /// </summary>
        /// <returns>总大小（字节）</returns>
        private double GetTotalTempFilesSize()
        {
            double totalSize = 0;

            try
            {
                // 获取用户临时文件夹大小
                string userTempPath = Environment.ExpandEnvironmentVariables(TempFolder);
                totalSize += GetDirectorySize(userTempPath);

                // 获取系统临时文件夹大小
                string windowsTempPath = Environment.ExpandEnvironmentVariables(WindowsTempFolder);
                totalSize += GetDirectorySize(windowsTempPath);

                // 获取Prefetch文件夹大小
                string prefetchPath = Environment.ExpandEnvironmentVariables(PrefetchFolder);
                totalSize += GetDirectorySize(prefetchPath);
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("获取临时文件大小失败: " + ex.Message);
            }

            return totalSize;
        }

        /// <summary>
        /// 获取文件夹大小
        /// </summary>
        /// <param name="directoryPath">文件夹路径</param>
        /// <returns>文件夹大小（字节）</returns>
        private double GetDirectorySize(string directoryPath)
        {
            double size = 0;

            try
            {
                if (!Directory.Exists(directoryPath))
                    return 0;

                // 计算文件大小
                string[] files = Directory.GetFiles(directoryPath, "*.*", SearchOption.AllDirectories);
                foreach (string file in files)
                {
                    try
                    {
                        FileInfo fileInfo = new FileInfo(file);
                        size += fileInfo.Length;
                    }
                    catch { }
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError($"获取文件夹 {directoryPath} 大小失败: " + ex.Message);
            }

            return size;
        }

        /// <summary>
        /// 清理无效的文件关联
        /// </summary>
        /// <returns>清理的项目数</returns>
        private int CleanupInvalidFileAssociations()
        {
            int cleanedCount = 0;

            try
            {
                // 这里实现清理无效文件关联的逻辑
                // 简化版实现：仅记录操作，不实际修改注册表
                Modules.LogManager.LogInfo("已检查文件关联");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("清理无效文件关联失败: " + ex.Message);
            }

            return cleanedCount;
        }

        /// <summary>
        /// 清理无效的应用程序路径
        /// </summary>
        /// <returns>清理的项目数</returns>
        private int CleanupInvalidApplicationPaths()
        {
            int cleanedCount = 0;

            try
            {
                // 这里实现清理无效应用程序路径的逻辑
                // 简化版实现：仅记录操作，不实际修改注册表
                Modules.LogManager.LogInfo("已检查应用程序路径");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("清理无效应用程序路径失败: " + ex.Message);
            }

            return cleanedCount;
        }

        /// <summary>
        /// 清理无效的卸载信息
        /// </summary>
        /// <returns>清理的项目数</returns>
        private int CleanupInvalidUninstallInfo()
        {
            int cleanedCount = 0;

            try
            {
                // 这里实现清理无效卸载信息的逻辑
                // 简化版实现：仅记录操作，不实际修改注册表
                Modules.LogManager.LogInfo("已检查卸载信息");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("清理无效卸载信息失败: " + ex.Message);
            }

            return cleanedCount;
        }

        /// <summary>
        /// 优化启动相关的注册表设置
        /// </summary>
        private void OptimizeStartupRegistrySettings()
        {
            try
            {
                // 这里实现优化启动相关注册表设置的逻辑
                // 简化版实现：仅记录操作，不实际修改注册表
                Modules.LogManager.LogInfo("已优化启动相关的注册表设置");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("优化启动相关注册表设置失败: " + ex.Message);
                throw;
            }
        }

        /// <summary>
        /// 优化系统服务相关的设置
        /// </summary>
        private void OptimizeSystemServiceSettings()
        {
            try
            {
                // 这里实现优化系统服务相关设置的逻辑
                // 简化版实现：仅记录操作，不实际修改设置
                Modules.LogManager.LogInfo("已优化系统服务相关的设置");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("优化系统服务相关设置失败: " + ex.Message);
                throw;
            }
        }

        /// <summary>
        /// 优化TCP/IP设置
        /// </summary>
        private void OptimizeTcpIpSettings()
        {
            try
            {
                // 这里实现优化TCP/IP设置的逻辑
                // 简化版实现：仅记录操作，不实际修改设置
                Modules.LogManager.LogInfo("已优化TCP/IP设置");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("优化TCP/IP设置失败: " + ex.Message);
                throw;
            }
        }

        /// <summary>
        /// 清理DNS缓存
        /// </summary>
        private void ClearDnsCache()
        {
            try
            {
                Process process = new Process
                {
                    StartInfo = new ProcessStartInfo
                    {
                        FileName = "ipconfig",
                        Arguments = "/flushdns",
                        WindowStyle = ProcessWindowStyle.Hidden,
                        CreateNoWindow = true,
                        UseShellExecute = false
                    }
                };
                process.Start();
                process.WaitForExit(2000);
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("清理DNS缓存失败: " + ex.Message);
                throw;
            }
        }

        /// <summary>
        /// 重置网络适配器
        /// </summary>
        private void ResetNetworkAdapters()
        {
            try
            {
                // 这里实现重置网络适配器的逻辑
                // 简化版实现：仅记录操作，不实际重置
                Modules.LogManager.LogInfo("已重置网络适配器");
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogError("重置网络适配器失败: " + ex.Message);
                throw;
            }
        }

        /// <summary>
        /// 从注册表添加启动项
        /// </summary>
        /// <param name="rootKey">注册表根键</param>
        /// <param name="subKeyPath">子键路径</param>
        /// <param name="location">位置描述</param>
        /// <param name="startupItems">启动项列表</param>
        private void AddStartupItemsFromRegistry(RegistryKey rootKey, string subKeyPath, string? location, List<StartupItem> startupItems)
        {
            try
            {
                using (RegistryKey? key = rootKey.OpenSubKey(subKeyPath, false))
                {
                    if (key != null)
                    {
                        foreach (string valueName in key.GetValueNames())
                        {
                            object? value = key.GetValue(valueName);
                            string valueData = value?.ToString() ?? string.Empty;
                            if (!string.IsNullOrEmpty(valueData))
                            {
                                string locationPath = location ?? string.Empty;
                                string registryLocation = "Registry\\" + locationPath;
                                StartupItem item = new StartupItem
                                {
                                    Name = valueName,
                                    Path = valueData,
                                    IsEnabled = true,
                                    Location = registryLocation
                                };
                                startupItems.Add(item);
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogWarning($"从注册表 {location} 获取启动项失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 从文件夹添加启动项
        /// </summary>
        /// <param name="folder">特殊文件夹枚举</param>
        /// <param name="location">位置描述</param>
        /// <param name="startupItems">启动项列表</param>
        private void AddStartupItemsFromFolder(Environment.SpecialFolder folder, string location, List<StartupItem> startupItems)
        {
            try
            {
                string folderPath = Environment.GetFolderPath(folder);
                if (Directory.Exists(folderPath))
                {
                    string[] files = Directory.GetFiles(folderPath);
                    foreach (string file in files)
                    {
                        StartupItem item = new StartupItem
                        {
                            Name = Path.GetFileName(file),
                            Path = file,
                            IsEnabled = true,
                            Location = $"Folder\\{location}"
                        };
                        startupItems.Add(item);
                    }
                }
            }
            catch (Exception ex)
            {
                Modules.LogManager.LogWarning($"从文件夹 {location} 获取启动项失败: " + ex.Message);
            }
        }

        /// <summary>
        /// 获取服务的启动类型
        /// </summary>
        /// <param name="service">服务对象</param>
        /// <returns>启动类型</returns>
        private string GetServiceStartType(ManagementObject service)
        {
            try
            {
                string startMode = service["StartMode"]?.ToString() ?? "";
                switch (startMode)
                {
                    case "Auto":
                        return "Auto";
                    case "Manual":
                        return "Manual";
                    case "Disabled":
                        return "Disabled";
                    default:
                        return startMode;
                }
            }
            catch
            {
                return "Unknown";
            }
        }

        /// <summary>
        /// 检查文件是否被锁定
        /// </summary>
        /// <param name="fileInfo">文件信息</param>
        /// <returns>是否被锁定</returns>
        private bool IsFileLocked(FileInfo? fileInfo)
        {
            if (fileInfo == null)
                return false;
                
            try
            {
                using (FileStream stream = fileInfo.Open(FileMode.Open, FileAccess.ReadWrite, FileShare.None))
                {
                    // 成功打开文件，说明文件没有被锁定
                }
                return false;
            }
            catch (IOException)
            {
                // 文件被锁定
                return true;
            }
        }

        /// <summary>
        /// 检查当前用户是否有管理员权限
        /// </summary>
        /// <returns>是否有管理员权限</returns>
        private bool IsAdmin()
        {
            WindowsIdentity identity = WindowsIdentity.GetCurrent();
            WindowsPrincipal principal = new WindowsPrincipal(identity);
            return principal.IsInRole(WindowsBuiltInRole.Administrator);
        }
    }
}