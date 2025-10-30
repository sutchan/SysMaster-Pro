import 'package:flutter/material.dart';
import '../models/app_config.dart';

class SettingsScreen extends StatefulWidget {
  final AppConfig config;
  final Function(AppConfig) onConfigChanged;

  const SettingsScreen({
    super.key,
    required this.config,
    required this.onConfigChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AppConfig _localConfig;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 7, vsync: this);
    // 创建配置的副本，以便在用户取消时不会影响原始配置
    _localConfig = AppConfig(
      general: widget.config.general,
      window: widget.config.window,
      performance: widget.config.performance,
      proxy: widget.config.proxy,
      memory: widget.config.memory,
      systemOptimizer: widget.config.systemOptimizer,
      proxyManager: widget.config.proxyManager,
    );
  }

  // 简化通用配置更新
  void _updateGeneralConfig(GeneralConfig Function(GeneralConfig) updateFn) {
    setState(() {
      _localConfig = AppConfig(
        general: updateFn(_localConfig.general),
        window: _localConfig.window,
        performance: _localConfig.performance,
        proxy: _localConfig.proxy,
        memory: _localConfig.memory,
        systemOptimizer: _localConfig.systemOptimizer,
        proxyManager: _localConfig.proxyManager,
      );
    });
  }

  // 简化窗口配置更新
  void _updateWindowConfig(WindowConfig Function(WindowConfig) updateFn) {
    setState(() {
      _localConfig = AppConfig(
        general: _localConfig.general,
        window: updateFn(_localConfig.window),
        performance: _localConfig.performance,
        proxy: _localConfig.proxy,
        memory: _localConfig.memory,
        systemOptimizer: _localConfig.systemOptimizer,
        proxyManager: _localConfig.proxyManager,
      );
    });
  }

  // 简化性能配置更新
  void _updatePerformanceConfig(
      PerformanceConfig Function(PerformanceConfig) updateFn) {
    setState(() {
      _localConfig = AppConfig(
        general: _localConfig.general,
        window: _localConfig.window,
        performance: updateFn(_localConfig.performance),
        proxy: _localConfig.proxy,
        memory: _localConfig.memory,
        systemOptimizer: _localConfig.systemOptimizer,
        proxyManager: _localConfig.proxyManager,
      );
    });
  }

  // 简化代理配置更新
  void _updateProxyConfig(ProxyConfig Function(ProxyConfig) updateFn) {
    setState(() {
      _localConfig = AppConfig(
        general: _localConfig.general,
        window: _localConfig.window,
        performance: _localConfig.performance,
        proxy: updateFn(_localConfig.proxy),
        memory: _localConfig.memory,
        systemOptimizer: _localConfig.systemOptimizer,
        proxyManager: _localConfig.proxyManager,
      );
    });
  }

  // 简化内存配置更新
  void _updateMemoryConfig(MemoryConfig Function(MemoryConfig) updateFn) {
    setState(() {
      _localConfig = AppConfig(
        general: _localConfig.general,
        window: _localConfig.window,
        performance: _localConfig.performance,
        proxy: _localConfig.proxy,
        memory: updateFn(_localConfig.memory),
        systemOptimizer: _localConfig.systemOptimizer,
        proxyManager: _localConfig.proxyManager,
      );
    });
  }

  // 简化系统优化配置更新
  void _updateSystemOptimizerConfig(
      SystemOptimizerConfig Function(SystemOptimizerConfig) updateFn) {
    setState(() {
      _localConfig = AppConfig(
        general: _localConfig.general,
        window: _localConfig.window,
        performance: _localConfig.performance,
        proxy: _localConfig.proxy,
        memory: _localConfig.memory,
        systemOptimizer: updateFn(_localConfig.systemOptimizer),
        proxyManager: _localConfig.proxyManager,
      );
    });
  }

  // 简化代理管理配置更新
  void _updateProxyManagerConfig(
      ProxyManagerConfig Function(ProxyManagerConfig) updateFn) {
    setState(() {
      _localConfig = AppConfig(
        general: _localConfig.general,
        window: _localConfig.window,
        performance: _localConfig.performance,
        proxy: _localConfig.proxy,
        memory: _localConfig.memory,
        systemOptimizer: _localConfig.systemOptimizer,
        proxyManager: updateFn(_localConfig.proxyManager),
      );
    });
  }

  void _saveChanges() {
    widget.onConfigChanged(_localConfig);
    Navigator.pop(context);
  }

  void _cancelChanges() {
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
        actions: [
          TextButton(
            onPressed: _cancelChanges,
            child: const Text('取消', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: _saveChanges,
            child: const Text('保存', style: TextStyle(color: Colors.white)),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: '通用'),
            Tab(text: '窗口'),
            Tab(text: '性能'),
            Tab(text: '代理'),
            Tab(text: '内存'),
            Tab(text: '系统优化'),
            Tab(text: '代理管理'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildGeneralSettings(),
          _buildWindowSettings(),
          _buildPerformanceSettings(),
          _buildProxySettings(),
          _buildMemorySettings(),
          _buildSystemOptimizerSettings(),
          _buildProxyManagerSettings(),
        ],
      ),
    );
  }

  Widget _buildSettingSwitch(
      String title, bool value, void Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: SwitchListTile(
        title: Text(title),
        value: value,
        onChanged: onChanged,
        activeColor: Theme.of(context).primaryColor,
      ),
    );
  }

  Widget _buildSettingDropdown(String title, String value, List<String> items,
      void Function(String) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: DropdownButtonFormField(
        decoration: InputDecoration(
          labelText: title,
          border: const OutlineInputBorder(),
        ),
        value: value,
        onChanged: (String? newValue) {
          if (newValue != null) {
            onChanged(newValue);
          }
        },
        items: items.map((item) {
          return DropdownMenuItem(
            value: item,
            child: Text(item),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSettingSlider(String title, double value, double min, double max,
      double divisions, void Function(double) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: ((max - min) / divisions).round(),
            onChanged: onChanged,
            activeColor: Theme.of(context).primaryColor,
            label: value.round().toString(),
          ),
          Text('当前值: ${value.toStringAsFixed(1)}'),
        ],
      ),
    );
  }

  Widget _buildGeneralSettings() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildSettingSwitch(
            '最小化到托盘',
            _localConfig.general.minimizeToTray,
            (value) => _updateGeneralConfig((config) => GeneralConfig(
                  minimizeToTray: value,
                  startWithWindows: config.startWithWindows,
                  checkUpdatesAutomatically: config.checkUpdatesAutomatically,
                  theme: config.theme,
                  colorScheme: config.colorScheme,
                  fontSize: config.fontSize,
                  advancedMode: config.advancedMode,
                  startupExceptions: config.startupExceptions,
                  serviceExceptions: config.serviceExceptions,
                  logLevel: config.logLevel,
                )),
          ),
          _buildSettingSwitch(
            '随系统启动',
            _localConfig.general.startWithWindows,
            (value) => _updateGeneralConfig((config) => GeneralConfig(
                  minimizeToTray: config.minimizeToTray,
                  startWithWindows: value,
                  checkUpdatesAutomatically: config.checkUpdatesAutomatically,
                  theme: config.theme,
                  colorScheme: config.colorScheme,
                  fontSize: config.fontSize,
                  advancedMode: config.advancedMode,
                  startupExceptions: config.startupExceptions,
                  serviceExceptions: config.serviceExceptions,
                  logLevel: config.logLevel,
                )),
          ),
          _buildSettingSwitch(
            '自动检查更新',
            _localConfig.general.checkUpdatesAutomatically,
            (value) => _updateGeneralConfig((config) => GeneralConfig(
                  minimizeToTray: config.minimizeToTray,
                  startWithWindows: config.startWithWindows,
                  checkUpdatesAutomatically: value,
                  theme: config.theme,
                  colorScheme: config.colorScheme,
                  fontSize: config.fontSize,
                  advancedMode: config.advancedMode,
                  startupExceptions: config.startupExceptions,
                  serviceExceptions: config.serviceExceptions,
                  logLevel: config.logLevel,
                )),
          ),
          _buildSettingDropdown(
            '主题',
            _localConfig.general.theme,
            const ['Light', 'Dark', 'System'],
            (value) => _updateGeneralConfig((config) => GeneralConfig(
                  minimizeToTray: config.minimizeToTray,
                  startWithWindows: config.startWithWindows,
                  checkUpdatesAutomatically: config.checkUpdatesAutomatically,
                  theme: value,
                  colorScheme: config.colorScheme,
                  fontSize: config.fontSize,
                  advancedMode: config.advancedMode,
                  startupExceptions: config.startupExceptions,
                  serviceExceptions: config.serviceExceptions,
                  logLevel: config.logLevel,
                )),
          ),
          _buildSettingDropdown(
            '颜色方案',
            _localConfig.general.colorScheme,
            const ['Default', 'Blue', 'Green', 'Purple'],
            (value) => _updateGeneralConfig((config) => GeneralConfig(
                  minimizeToTray: config.minimizeToTray,
                  startWithWindows: config.startWithWindows,
                  checkUpdatesAutomatically: config.checkUpdatesAutomatically,
                  theme: config.theme,
                  colorScheme: value,
                  fontSize: config.fontSize,
                  advancedMode: config.advancedMode,
                  startupExceptions: config.startupExceptions,
                  serviceExceptions: config.serviceExceptions,
                  logLevel: config.logLevel,
                )),
          ),
          _buildSettingSwitch(
            '高级模式',
            _localConfig.general.advancedMode,
            (value) => _updateGeneralConfig((config) => GeneralConfig(
                  minimizeToTray: config.minimizeToTray,
                  startWithWindows: config.startWithWindows,
                  checkUpdatesAutomatically: config.checkUpdatesAutomatically,
                  theme: config.theme,
                  colorScheme: config.colorScheme,
                  fontSize: config.fontSize,
                  advancedMode: value,
                  startupExceptions: config.startupExceptions,
                  serviceExceptions: config.serviceExceptions,
                  logLevel: config.logLevel,
                )),
          ),
        ],
      ),
    );
  }

  Widget _buildWindowSettings() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildSettingSlider(
            '窗口宽度',
            _localConfig.window.width.toDouble(),
            800,
            1920,
            10,
            (value) => _updateWindowConfig((config) => WindowConfig(
                  x: config.x,
                  y: config.y,
                  width: value.toInt(),
                  height: config.height,
                  maximized: config.maximized,
                )),
          ),
          _buildSettingSlider(
            '窗口高度',
            _localConfig.window.height.toDouble(),
            600,
            1080,
            10,
            (value) => _updateWindowConfig((config) => WindowConfig(
                  x: config.x,
                  y: config.y,
                  width: config.width,
                  height: value.toInt(),
                  maximized: config.maximized,
                )),
          ),
          _buildSettingSwitch(
            '窗口最大化',
            _localConfig.window.maximized,
            (value) => _updateWindowConfig((config) => WindowConfig(
                  x: config.x,
                  y: config.y,
                  width: config.width,
                  height: config.height,
                  maximized: value,
                )),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceSettings() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildSettingSwitch(
            '启用性能监控',
            _localConfig.performance.enabled,
            (value) => _updatePerformanceConfig((config) => PerformanceConfig(
                  enabled: value,
                  samplingInterval: config.samplingInterval,
                  monitorCpu: config.monitorCpu,
                  monitorMemory: config.monitorMemory,
                  monitorDisk: config.monitorDisk,
                  monitorNetwork: config.monitorNetwork,
                  cpuWarningThreshold: config.cpuWarningThreshold,
                  memoryWarningThreshold: config.memoryWarningThreshold,
                  diskWarningThreshold: config.diskWarningThreshold,
                )),
          ),
          _buildSettingSlider(
            '采样间隔 (秒)',
            _localConfig.performance.samplingInterval.toDouble(),
            1,
            60,
            1,
            (value) => _updatePerformanceConfig((config) => PerformanceConfig(
                  enabled: config.enabled,
                  samplingInterval: value.toInt(),
                  monitorCpu: config.monitorCpu,
                  monitorMemory: config.monitorMemory,
                  monitorDisk: config.monitorDisk,
                  monitorNetwork: config.monitorNetwork,
                  cpuWarningThreshold: config.cpuWarningThreshold,
                  memoryWarningThreshold: config.memoryWarningThreshold,
                  diskWarningThreshold: config.diskWarningThreshold,
                )),
          ),
          _buildSettingSlider(
            'CPU警告阈值 (%)',
            _localConfig.performance.cpuWarningThreshold.toDouble(),
            50,
            99,
            1,
            (value) => _updatePerformanceConfig((config) => PerformanceConfig(
                  enabled: config.enabled,
                  samplingInterval: config.samplingInterval,
                  monitorCpu: config.monitorCpu,
                  monitorMemory: config.monitorMemory,
                  monitorDisk: config.monitorDisk,
                  monitorNetwork: config.monitorNetwork,
                  cpuWarningThreshold: value.toInt(),
                  memoryWarningThreshold: config.memoryWarningThreshold,
                  diskWarningThreshold: config.diskWarningThreshold,
                )),
          ),
          _buildSettingSlider(
            '内存警告阈值 (%)',
            _localConfig.performance.memoryWarningThreshold.toDouble(),
            50,
            99,
            1,
            (value) => _updatePerformanceConfig((config) => PerformanceConfig(
                  enabled: config.enabled,
                  samplingInterval: config.samplingInterval,
                  monitorCpu: config.monitorCpu,
                  monitorMemory: config.monitorMemory,
                  monitorDisk: config.monitorDisk,
                  monitorNetwork: config.monitorNetwork,
                  cpuWarningThreshold: config.cpuWarningThreshold,
                  memoryWarningThreshold: value.toInt(),
                  diskWarningThreshold: config.diskWarningThreshold,
                )),
          ),
        ],
      ),
    );
  }

  Widget _buildProxySettings() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildSettingSwitch(
            '启用代理',
            _localConfig.proxy.enabled,
            (value) => _updateProxyConfig((config) => ProxyConfig(
                  enabled: value,
                  type: config.type,
                  host: config.host,
                  port: config.port,
                  requiresAuth: config.requiresAuth,
                  username: config.username,
                  password: config.password,
                  noProxyList: config.noProxyList,
                )),
          ),
          _buildSettingDropdown(
            '代理类型',
            _localConfig.proxy.type,
            const ['http', 'https', 'socks5'],
            (value) => _updateProxyConfig((config) => ProxyConfig(
                  enabled: config.enabled,
                  type: value,
                  host: config.host,
                  port: config.port,
                  requiresAuth: config.requiresAuth,
                  username: config.username,
                  password: config.password,
                  noProxyList: config.noProxyList,
                )),
          ),
        ],
      ),
    );
  }

  Widget _buildMemorySettings() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildSettingSwitch(
            '启用自动内存清理',
            _localConfig.memory.autoCleanupEnabled,
            (value) => _updateMemoryConfig((config) => MemoryConfig(
                  autoCleanupEnabled: value,
                  cleanupInterval: config.cleanupInterval,
                  cleanupLevel: config.cleanupLevel,
                  cleanupTypes: config.cleanupTypes,
                  memoryUsageThreshold: config.memoryUsageThreshold,
                )),
          ),
          _buildSettingSlider(
            '清理间隔 (分钟)',
            _localConfig.memory.cleanupInterval.toDouble(),
            5,
            120,
            5,
            (value) => _updateMemoryConfig((config) => MemoryConfig(
                  autoCleanupEnabled: config.autoCleanupEnabled,
                  cleanupInterval: value.toInt(),
                  cleanupLevel: config.cleanupLevel,
                  cleanupTypes: config.cleanupTypes,
                  memoryUsageThreshold: config.memoryUsageThreshold,
                )),
          ),
          _buildSettingDropdown(
            '清理级别',
            _localConfig.memory.cleanupLevel,
            const ['normal', 'aggressive', 'gentle'],
            (value) => _updateMemoryConfig((config) => MemoryConfig(
                  autoCleanupEnabled: config.autoCleanupEnabled,
                  cleanupInterval: config.cleanupInterval,
                  cleanupLevel: value,
                  cleanupTypes: config.cleanupTypes,
                  memoryUsageThreshold: config.memoryUsageThreshold,
                )),
          ),
        ],
      ),
    );
  }

  Widget _buildSystemOptimizerSettings() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildSettingSwitch(
            '启用系统优化',
            _localConfig.systemOptimizer.enabled,
            (value) =>
                _updateSystemOptimizerConfig((config) => SystemOptimizerConfig(
                      enabled: value,
                      cleanMemory: config.cleanMemory,
                      memoryOptimizationLevel: config.memoryOptimizationLevel,
                      cleanFileSystemCache: config.cleanFileSystemCache,
                      cleanSystemServicesCache: config.cleanSystemServicesCache,
                      cleanProcessWorkingSet: config.cleanProcessWorkingSet,
                      optimizePageFile: config.optimizePageFile,
                      cleanTempFiles: config.cleanTempFiles,
                      optimizeStartup: config.optimizeStartup,
                      optimizeServices: config.optimizeServices,
                      cleanDiskSpace: config.cleanDiskSpace,
                      cleanWindowsUpdateCache: config.cleanWindowsUpdateCache,
                      emptyRecycleBin: config.emptyRecycleBin,
                      cleanBrowserCache: config.cleanBrowserCache,
                      optimizeNetwork: config.optimizeNetwork,
                    )),
          ),
          _buildSettingSwitch(
            '清理内存',
            _localConfig.systemOptimizer.cleanMemory,
            (value) =>
                _updateSystemOptimizerConfig((config) => SystemOptimizerConfig(
                      enabled: config.enabled,
                      cleanMemory: value,
                      memoryOptimizationLevel: config.memoryOptimizationLevel,
                      cleanFileSystemCache: config.cleanFileSystemCache,
                      cleanSystemServicesCache: config.cleanSystemServicesCache,
                      cleanProcessWorkingSet: config.cleanProcessWorkingSet,
                      optimizePageFile: config.optimizePageFile,
                      cleanTempFiles: config.cleanTempFiles,
                      optimizeStartup: config.optimizeStartup,
                      optimizeServices: config.optimizeServices,
                      cleanDiskSpace: config.cleanDiskSpace,
                      cleanWindowsUpdateCache: config.cleanWindowsUpdateCache,
                      emptyRecycleBin: config.emptyRecycleBin,
                      cleanBrowserCache: config.cleanBrowserCache,
                      optimizeNetwork: config.optimizeNetwork,
                    )),
          ),
        ],
      ),
    );
  }

  Widget _buildProxyManagerSettings() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          _buildSettingSwitch(
            '启用代理管理',
            _localConfig.proxyManager.enabled,
            (value) => _updateProxyManagerConfig((config) => ProxyManagerConfig(
                  enabled: value,
                  autoSwitchProxy: config.autoSwitchProxy,
                  proxyConfigurations: config.proxyConfigurations,
                  proxyRules: config.proxyRules,
                )),
          ),
          _buildSettingSwitch(
            '自动切换代理',
            _localConfig.proxyManager.autoSwitchProxy,
            (value) => _updateProxyManagerConfig((config) => ProxyManagerConfig(
                  enabled: config.enabled,
                  autoSwitchProxy: value,
                  proxyConfigurations: config.proxyConfigurations,
                  proxyRules: config.proxyRules,
                )),
          ),
        ],
      ),
    );
  }
}
