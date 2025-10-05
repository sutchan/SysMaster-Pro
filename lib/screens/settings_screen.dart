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

class _SettingsScreenState extends State<SettingsScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  late AppConfig _localConfig;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
    // 创建配置的副本，以便在用户取消时不会影响原始配置
    _localConfig = AppConfig(
      general: widget.config.general,
      performance: widget.config.performance,
      proxy: widget.config.proxy,
      memory: widget.config.memory,
      systemOptimizer: widget.config.systemOptimizer,
      proxyManager: widget.config.proxyManager,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    widget.onConfigChanged(_localConfig);
    Navigator.pop(context);
  }

  void _cancelChanges() {
    Navigator.pop(context);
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
          _buildPerformanceSettings(),
          _buildProxySettings(),
          _buildMemorySettings(),
          _buildSystemOptimizerSettings(),
          _buildProxyManagerSettings(),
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
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: GeneralConfig(
                    minimizeToTray: value,
                    startWithWindows: _localConfig.general.startWithWindows,
                    checkUpdatesAutomatically: _localConfig.general.checkUpdatesAutomatically,
                    theme: _localConfig.general.theme,
                    colorScheme: _localConfig.general.colorScheme,
                    fontSize: _localConfig.general.fontSize,
                    advancedMode: _localConfig.general.advancedMode,
                    startupExceptions: _localConfig.general.startupExceptions,
                    serviceExceptions: _localConfig.general.serviceExceptions,
                    logLevel: _localConfig.general.logLevel,
                  ),
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSwitch(
            '随系统启动',
            _localConfig.general.startWithWindows,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: GeneralConfig(
                    minimizeToTray: _localConfig.general.minimizeToTray,
                    startWithWindows: value,
                    checkUpdatesAutomatically: _localConfig.general.checkUpdatesAutomatically,
                    theme: _localConfig.general.theme,
                    colorScheme: _localConfig.general.colorScheme,
                    fontSize: _localConfig.general.fontSize,
                    advancedMode: _localConfig.general.advancedMode,
                    startupExceptions: _localConfig.general.startupExceptions,
                    serviceExceptions: _localConfig.general.serviceExceptions,
                    logLevel: _localConfig.general.logLevel,
                  ),
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSwitch(
            '自动检查更新',
            _localConfig.general.checkUpdatesAutomatically,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: GeneralConfig(
                    minimizeToTray: _localConfig.general.minimizeToTray,
                    startWithWindows: _localConfig.general.startWithWindows,
                    checkUpdatesAutomatically: value,
                    theme: _localConfig.general.theme,
                    colorScheme: _localConfig.general.colorScheme,
                    fontSize: _localConfig.general.fontSize,
                    advancedMode: _localConfig.general.advancedMode,
                    startupExceptions: _localConfig.general.startupExceptions,
                    serviceExceptions: _localConfig.general.serviceExceptions,
                    logLevel: _localConfig.general.logLevel,
                  ),
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingDropdown(
            '主题',
            _localConfig.general.theme,
            const ['Light', 'Dark', 'System'],
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: GeneralConfig(
                    minimizeToTray: _localConfig.general.minimizeToTray,
                    startWithWindows: _localConfig.general.startWithWindows,
                    checkUpdatesAutomatically: _localConfig.general.checkUpdatesAutomatically,
                    theme: value,
                    colorScheme: _localConfig.general.colorScheme,
                    fontSize: _localConfig.general.fontSize,
                    advancedMode: _localConfig.general.advancedMode,
                    startupExceptions: _localConfig.general.startupExceptions,
                    serviceExceptions: _localConfig.general.serviceExceptions,
                    logLevel: _localConfig.general.logLevel,
                  ),
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSlider(
            '字体大小',
            _localConfig.general.fontSize,
            8.0, 14.0, 0.25,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: GeneralConfig(
                    minimizeToTray: _localConfig.general.minimizeToTray,
                    startWithWindows: _localConfig.general.startWithWindows,
                    checkUpdatesAutomatically: _localConfig.general.checkUpdatesAutomatically,
                    theme: _localConfig.general.theme,
                    colorScheme: _localConfig.general.colorScheme,
                    fontSize: value,
                    advancedMode: _localConfig.general.advancedMode,
                    startupExceptions: _localConfig.general.startupExceptions,
                    serviceExceptions: _localConfig.general.serviceExceptions,
                    logLevel: _localConfig.general.logLevel,
                  ),
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSwitch(
            '高级模式',
            _localConfig.general.advancedMode,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: GeneralConfig(
                    minimizeToTray: _localConfig.general.minimizeToTray,
                    startWithWindows: _localConfig.general.startWithWindows,
                    checkUpdatesAutomatically: _localConfig.general.checkUpdatesAutomatically,
                    theme: _localConfig.general.theme,
                    colorScheme: _localConfig.general.colorScheme,
                    fontSize: _localConfig.general.fontSize,
                    advancedMode: value,
                    startupExceptions: _localConfig.general.startupExceptions,
                    serviceExceptions: _localConfig.general.serviceExceptions,
                    logLevel: _localConfig.general.logLevel,
                  ),
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingDropdown(
            '日志级别',
            _localConfig.general.logLevel,
            const ['Error', 'Warning', 'Info', 'Debug', 'Verbose'],
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: GeneralConfig(
                    minimizeToTray: _localConfig.general.minimizeToTray,
                    startWithWindows: _localConfig.general.startWithWindows,
                    checkUpdatesAutomatically: _localConfig.general.checkUpdatesAutomatically,
                    theme: _localConfig.general.theme,
                    colorScheme: _localConfig.general.colorScheme,
                    fontSize: _localConfig.general.fontSize,
                    advancedMode: _localConfig.general.advancedMode,
                    startupExceptions: _localConfig.general.startupExceptions,
                    serviceExceptions: _localConfig.general.serviceExceptions,
                    logLevel: value,
                  ),
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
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
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: PerformanceConfig(
                    enabled: value,
                    samplingInterval: _localConfig.performance.samplingInterval,
                    monitorCpu: _localConfig.performance.monitorCpu,
                    monitorMemory: _localConfig.performance.monitorMemory,
                    monitorDisk: _localConfig.performance.monitorDisk,
                    monitorNetwork: _localConfig.performance.monitorNetwork,
                    cpuWarningThreshold: _localConfig.performance.cpuWarningThreshold,
                    memoryWarningThreshold: _localConfig.performance.memoryWarningThreshold,
                    diskWarningThreshold: _localConfig.performance.diskWarningThreshold,
                  ),
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSlider(
            '采样间隔 (秒)',
            _localConfig.performance.samplingInterval.toDouble(),
            0.5, 5.0, 0.5,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: PerformanceConfig(
                    enabled: _localConfig.performance.enabled,
                    samplingInterval: value.toInt(),
                    monitorCpu: _localConfig.performance.monitorCpu,
                    monitorMemory: _localConfig.performance.monitorMemory,
                    monitorDisk: _localConfig.performance.monitorDisk,
                    monitorNetwork: _localConfig.performance.monitorNetwork,
                    cpuWarningThreshold: _localConfig.performance.cpuWarningThreshold,
                    memoryWarningThreshold: _localConfig.performance.memoryWarningThreshold,
                    diskWarningThreshold: _localConfig.performance.diskWarningThreshold,
                  ),
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSwitch(
            '监控CPU',
            _localConfig.performance.monitorCpu,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: PerformanceConfig(
                    enabled: _localConfig.performance.enabled,
                    samplingInterval: _localConfig.performance.samplingInterval,
                    monitorCpu: value,
                    monitorMemory: _localConfig.performance.monitorMemory,
                    monitorDisk: _localConfig.performance.monitorDisk,
                    monitorNetwork: _localConfig.performance.monitorNetwork,
                    cpuWarningThreshold: _localConfig.performance.cpuWarningThreshold,
                    memoryWarningThreshold: _localConfig.performance.memoryWarningThreshold,
                    diskWarningThreshold: _localConfig.performance.diskWarningThreshold,
                  ),
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSwitch(
            '监控内存',
            _localConfig.performance.monitorMemory,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: PerformanceConfig(
                    enabled: _localConfig.performance.enabled,
                    samplingInterval: _localConfig.performance.samplingInterval,
                    monitorCpu: _localConfig.performance.monitorCpu,
                    monitorMemory: value,
                    monitorDisk: _localConfig.performance.monitorDisk,
                    monitorNetwork: _localConfig.performance.monitorNetwork,
                    cpuWarningThreshold: _localConfig.performance.cpuWarningThreshold,
                    memoryWarningThreshold: _localConfig.performance.memoryWarningThreshold,
                    diskWarningThreshold: _localConfig.performance.diskWarningThreshold,
                  ),
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSwitch(
            '监控磁盘',
            _localConfig.performance.monitorDisk,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: PerformanceConfig(
                    enabled: _localConfig.performance.enabled,
                    samplingInterval: _localConfig.performance.samplingInterval,
                    monitorCpu: _localConfig.performance.monitorCpu,
                    monitorMemory: _localConfig.performance.monitorMemory,
                    monitorDisk: value,
                    monitorNetwork: _localConfig.performance.monitorNetwork,
                    cpuWarningThreshold: _localConfig.performance.cpuWarningThreshold,
                    memoryWarningThreshold: _localConfig.performance.memoryWarningThreshold,
                    diskWarningThreshold: _localConfig.performance.diskWarningThreshold,
                  ),
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSwitch(
            '监控网络',
            _localConfig.performance.monitorNetwork,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: PerformanceConfig(
                    enabled: _localConfig.performance.enabled,
                    samplingInterval: _localConfig.performance.samplingInterval,
                    monitorCpu: _localConfig.performance.monitorCpu,
                    monitorMemory: _localConfig.performance.monitorMemory,
                    monitorDisk: _localConfig.performance.monitorDisk,
                    monitorNetwork: value,
                    cpuWarningThreshold: _localConfig.performance.cpuWarningThreshold,
                    memoryWarningThreshold: _localConfig.performance.memoryWarningThreshold,
                    diskWarningThreshold: _localConfig.performance.diskWarningThreshold,
                  ),
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSlider(
            'CPU警告阈值 (%)',
            _localConfig.performance.cpuWarningThreshold.toDouble(),
            50.0, 95.0, 1.0,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: PerformanceConfig(
                    enabled: _localConfig.performance.enabled,
                    samplingInterval: _localConfig.performance.samplingInterval,
                    monitorCpu: _localConfig.performance.monitorCpu,
                    monitorMemory: _localConfig.performance.monitorMemory,
                    monitorDisk: _localConfig.performance.monitorDisk,
                    monitorNetwork: _localConfig.performance.monitorNetwork,
                    cpuWarningThreshold: value.toInt(),
                    memoryWarningThreshold: _localConfig.performance.memoryWarningThreshold,
                    diskWarningThreshold: _localConfig.performance.diskWarningThreshold,
                  ),
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSlider(
            '内存警告阈值 (%)',
            _localConfig.performance.memoryWarningThreshold.toDouble(),
            50.0, 95.0, 1.0,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: PerformanceConfig(
                    enabled: _localConfig.performance.enabled,
                    samplingInterval: _localConfig.performance.samplingInterval,
                    monitorCpu: _localConfig.performance.monitorCpu,
                    monitorMemory: _localConfig.performance.monitorMemory,
                    monitorDisk: _localConfig.performance.monitorDisk,
                    monitorNetwork: _localConfig.performance.monitorNetwork,
                    cpuWarningThreshold: _localConfig.performance.cpuWarningThreshold,
                    memoryWarningThreshold: value.toInt(),
                    diskWarningThreshold: _localConfig.performance.diskWarningThreshold,
                  ),
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSlider(
            '磁盘警告阈值 (%)',
            _localConfig.performance.diskWarningThreshold.toDouble(),
            50.0, 95.0, 1.0,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: PerformanceConfig(
                    enabled: _localConfig.performance.enabled,
                    samplingInterval: _localConfig.performance.samplingInterval,
                    monitorCpu: _localConfig.performance.monitorCpu,
                    monitorMemory: _localConfig.performance.monitorMemory,
                    monitorDisk: _localConfig.performance.monitorDisk,
                    monitorNetwork: _localConfig.performance.monitorNetwork,
                    cpuWarningThreshold: _localConfig.performance.cpuWarningThreshold,
                    memoryWarningThreshold: _localConfig.performance.memoryWarningThreshold,
                    diskWarningThreshold: value.toInt(),
                  ),
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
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
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: ProxyConfig(
                    enabled: value,
                    type: _localConfig.proxy.type,
                    host: _localConfig.proxy.host,
                    port: _localConfig.proxy.port,
                    requiresAuth: _localConfig.proxy.requiresAuth,
                    username: _localConfig.proxy.username,
                    password: _localConfig.proxy.password,
                    noProxyList: _localConfig.proxy.noProxyList,
                  ),
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingDropdown(
            '代理类型',
            _localConfig.proxy.type,
            const ['http', 'https', 'socks4', 'socks5'],
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: ProxyConfig(
                    enabled: _localConfig.proxy.enabled,
                    type: value,
                    host: _localConfig.proxy.host,
                    port: _localConfig.proxy.port,
                    requiresAuth: _localConfig.proxy.requiresAuth,
                    username: _localConfig.proxy.username,
                    password: _localConfig.proxy.password,
                    noProxyList: _localConfig.proxy.noProxyList,
                  ),
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingTextField(
            '代理服务器地址',
            _localConfig.proxy.host,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: ProxyConfig(
                    enabled: _localConfig.proxy.enabled,
                    type: _localConfig.proxy.type,
                    host: value,
                    port: _localConfig.proxy.port,
                    requiresAuth: _localConfig.proxy.requiresAuth,
                    username: _localConfig.proxy.username,
                    password: _localConfig.proxy.password,
                    noProxyList: _localConfig.proxy.noProxyList,
                  ),
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingNumberField(
            '代理服务器端口',
            _localConfig.proxy.port.toString(),
            (value) {
              final port = int.tryParse(value) ?? _localConfig.proxy.port;
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: ProxyConfig(
                    enabled: _localConfig.proxy.enabled,
                    type: _localConfig.proxy.type,
                    host: _localConfig.proxy.host,
                    port: port,
                    requiresAuth: _localConfig.proxy.requiresAuth,
                    username: _localConfig.proxy.username,
                    password: _localConfig.proxy.password,
                    noProxyList: _localConfig.proxy.noProxyList,
                  ),
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSwitch(
            '需要身份验证',
            _localConfig.proxy.requiresAuth,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: ProxyConfig(
                    enabled: _localConfig.proxy.enabled,
                    type: _localConfig.proxy.type,
                    host: _localConfig.proxy.host,
                    port: _localConfig.proxy.port,
                    requiresAuth: value,
                    username: _localConfig.proxy.username,
                    password: _localConfig.proxy.password,
                    noProxyList: _localConfig.proxy.noProxyList,
                  ),
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          if (_localConfig.proxy.requiresAuth) ...[
            _buildSettingTextField(
              '用户名',
              _localConfig.proxy.username,
              (value) {
                setState(() {
                  _localConfig = AppConfig(
                    general: _localConfig.general,
                    performance: _localConfig.performance,
                    proxy: ProxyConfig(
                      enabled: _localConfig.proxy.enabled,
                      type: _localConfig.proxy.type,
                      host: _localConfig.proxy.host,
                      port: _localConfig.proxy.port,
                      requiresAuth: _localConfig.proxy.requiresAuth,
                      username: value,
                      password: _localConfig.proxy.password,
                      noProxyList: _localConfig.proxy.noProxyList,
                    ),
                    memory: _localConfig.memory,
                    systemOptimizer: _localConfig.systemOptimizer,
                    proxyManager: _localConfig.proxyManager,
                  );
                });
              },
            ),
            _buildSettingPasswordField(
              '密码',
              _localConfig.proxy.password,
              (value) {
                setState(() {
                  _localConfig = AppConfig(
                    general: _localConfig.general,
                    performance: _localConfig.performance,
                    proxy: ProxyConfig(
                      enabled: _localConfig.proxy.enabled,
                      type: _localConfig.proxy.type,
                      host: _localConfig.proxy.host,
                      port: _localConfig.proxy.port,
                      requiresAuth: _localConfig.proxy.requiresAuth,
                      username: _localConfig.proxy.username,
                      password: value,
                      noProxyList: _localConfig.proxy.noProxyList,
                    ),
                    memory: _localConfig.memory,
                    systemOptimizer: _localConfig.systemOptimizer,
                    proxyManager: _localConfig.proxyManager,
                  );
                });
              },
            ),
          ],
          // 不使用代理的地址列表设置
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children:
                  [
                    const Text('不使用代理的地址列表', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('每行输入一个地址，支持通配符（如 *.example.com）'),
                    const SizedBox(height: 8),
                    TextFormField(
                      maxLines: 4,
                      initialValue: _localConfig.proxy.noProxyList.join('\n'),
                      onChanged: (value) {
                        final list = value.split('\n').map((line) => line.trim()).where((line) => line.isNotEmpty).toList();
                        setState(() {
                          _localConfig = AppConfig(
                            general: _localConfig.general,
                            performance: _localConfig.performance,
                            proxy: ProxyConfig(
                              enabled: _localConfig.proxy.enabled,
                              type: _localConfig.proxy.type,
                              host: _localConfig.proxy.host,
                              port: _localConfig.proxy.port,
                              requiresAuth: _localConfig.proxy.requiresAuth,
                              username: _localConfig.proxy.username,
                              password: _localConfig.proxy.password,
                              noProxyList: list,
                            ),
                            memory: _localConfig.memory,
                            systemOptimizer: _localConfig.systemOptimizer,
                            proxyManager: _localConfig.proxyManager,
                          );
                        });
                      },
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.all(8.0),
                      ),
                    ),
                  ],
              ),
            ),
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
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: MemoryConfig(
                    autoCleanupEnabled: value,
                    cleanupInterval: _localConfig.memory.cleanupInterval,
                    cleanupLevel: _localConfig.memory.cleanupLevel,
                    cleanupTypes: _localConfig.memory.cleanupTypes,
                    memoryUsageThreshold: _localConfig.memory.memoryUsageThreshold,
                  ),
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSlider(
            '清理间隔 (分钟)',
            _localConfig.memory.cleanupInterval.toDouble(),
            5.0, 120.0, 5.0,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: MemoryConfig(
                    autoCleanupEnabled: _localConfig.memory.autoCleanupEnabled,
                    cleanupInterval: value.toInt(),
                    cleanupLevel: _localConfig.memory.cleanupLevel,
                    cleanupTypes: _localConfig.memory.cleanupTypes,
                    memoryUsageThreshold: _localConfig.memory.memoryUsageThreshold,
                  ),
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingDropdown(
            '清理级别',
            _localConfig.memory.cleanupLevel,
            const ['light', 'normal', 'aggressive'],
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: MemoryConfig(
                    autoCleanupEnabled: _localConfig.memory.autoCleanupEnabled,
                    cleanupInterval: _localConfig.memory.cleanupInterval,
                    cleanupLevel: value,
                    cleanupTypes: _localConfig.memory.cleanupTypes,
                    memoryUsageThreshold: _localConfig.memory.memoryUsageThreshold,
                  ),
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSlider(
            '内存使用率阈值 (%)',
            _localConfig.memory.memoryUsageThreshold.toDouble(),
            50.0, 95.0, 1.0,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: MemoryConfig(
                    autoCleanupEnabled: _localConfig.memory.autoCleanupEnabled,
                    cleanupInterval: _localConfig.memory.cleanupInterval,
                    cleanupLevel: _localConfig.memory.cleanupLevel,
                    cleanupTypes: _localConfig.memory.cleanupTypes,
                    memoryUsageThreshold: value.toInt(),
                  ),
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          // 清理类型选择
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('清理类型', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  _buildCheckbox(
                    '文件系统缓存',
                    _localConfig.memory.cleanupTypes.contains('fileSystemCache'),
                    (value) {
                      if (value == null) return; // 防止null值导致的问题
                      final newTypes = List<String>.from(_localConfig.memory.cleanupTypes);
                      if (value && !newTypes.contains('fileSystemCache')) {
                        newTypes.add('fileSystemCache');
                      } else if (!value && newTypes.contains('fileSystemCache')) {
                        newTypes.remove('fileSystemCache');
                      }
                      setState(() {
                        _localConfig = AppConfig(
                          general: _localConfig.general,
                          performance: _localConfig.performance,
                          proxy: _localConfig.proxy,
                          memory: MemoryConfig(
                            autoCleanupEnabled: _localConfig.memory.autoCleanupEnabled,
                            cleanupInterval: _localConfig.memory.cleanupInterval,
                            cleanupLevel: _localConfig.memory.cleanupLevel,
                            cleanupTypes: newTypes,
                            memoryUsageThreshold: _localConfig.memory.memoryUsageThreshold,
                          ),
                          systemOptimizer: _localConfig.systemOptimizer,
                          proxyManager: _localConfig.proxyManager,
                        );
                      });
                    },
                  ),
                  _buildCheckbox(
                    '系统服务缓存',
                    _localConfig.memory.cleanupTypes.contains('systemServicesCache'),
                    (value) {
                      if (value == null) return; // 防止null值导致的问题
                      final newTypes = List<String>.from(_localConfig.memory.cleanupTypes);
                      if (value && !newTypes.contains('systemServicesCache')) {
                        newTypes.add('systemServicesCache');
                      } else if (!value && newTypes.contains('systemServicesCache')) {
                        newTypes.remove('systemServicesCache');
                      }
                      setState(() {
                        _localConfig = AppConfig(
                          general: _localConfig.general,
                          performance: _localConfig.performance,
                          proxy: _localConfig.proxy,
                          memory: MemoryConfig(
                            autoCleanupEnabled: _localConfig.memory.autoCleanupEnabled,
                            cleanupInterval: _localConfig.memory.cleanupInterval,
                            cleanupLevel: _localConfig.memory.cleanupLevel,
                            cleanupTypes: newTypes,
                            memoryUsageThreshold: _localConfig.memory.memoryUsageThreshold,
                          ),
                          systemOptimizer: _localConfig.systemOptimizer,
                          proxyManager: _localConfig.proxyManager,
                        );
                      });
                    },
                  ),
                  _buildCheckbox(
                    '临时文件',
                    _localConfig.memory.cleanupTypes.contains('tempFiles'),
                    (value) {
                      if (value == null) return; // 防止null值导致的问题
                      final newTypes = List<String>.from(_localConfig.memory.cleanupTypes);
                      if (value && !newTypes.contains('tempFiles')) {
                        newTypes.add('tempFiles');
                      } else if (!value && newTypes.contains('tempFiles')) {
                        newTypes.remove('tempFiles');
                      }
                      setState(() {
                        _localConfig = AppConfig(
                          general: _localConfig.general,
                          performance: _localConfig.performance,
                          proxy: _localConfig.proxy,
                          memory: MemoryConfig(
                            autoCleanupEnabled: _localConfig.memory.autoCleanupEnabled,
                            cleanupInterval: _localConfig.memory.cleanupInterval,
                            cleanupLevel: _localConfig.memory.cleanupLevel,
                            cleanupTypes: newTypes,
                            memoryUsageThreshold: _localConfig.memory.memoryUsageThreshold,
                          ),
                          systemOptimizer: _localConfig.systemOptimizer,
                          proxyManager: _localConfig.proxyManager,
                        );
                      });
                    },
                  ),
                ],
              ),
            ),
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
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: SystemOptimizerConfig(
                    enabled: value,
                    cleanMemory: _localConfig.systemOptimizer.cleanMemory,
                    memoryOptimizationLevel: _localConfig.systemOptimizer.memoryOptimizationLevel,
                    cleanFileSystemCache: _localConfig.systemOptimizer.cleanFileSystemCache,
                    cleanSystemServicesCache: _localConfig.systemOptimizer.cleanSystemServicesCache,
                    cleanProcessWorkingSet: _localConfig.systemOptimizer.cleanProcessWorkingSet,
                    optimizePageFile: _localConfig.systemOptimizer.optimizePageFile,
                    cleanTempFiles: _localConfig.systemOptimizer.cleanTempFiles,
                    optimizeStartup: _localConfig.systemOptimizer.optimizeStartup,
                    optimizeServices: _localConfig.systemOptimizer.optimizeServices,
                    cleanDiskSpace: _localConfig.systemOptimizer.cleanDiskSpace,
                    cleanWindowsUpdateCache: _localConfig.systemOptimizer.cleanWindowsUpdateCache,
                    emptyRecycleBin: _localConfig.systemOptimizer.emptyRecycleBin,
                    cleanBrowserCache: _localConfig.systemOptimizer.cleanBrowserCache,
                    optimizeNetwork: _localConfig.systemOptimizer.optimizeNetwork,
                  ),
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSwitch(
            '清理内存',
            _localConfig.systemOptimizer.cleanMemory,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: SystemOptimizerConfig(
                    enabled: _localConfig.systemOptimizer.enabled,
                    cleanMemory: value,
                    memoryOptimizationLevel: _localConfig.systemOptimizer.memoryOptimizationLevel,
                    cleanFileSystemCache: _localConfig.systemOptimizer.cleanFileSystemCache,
                    cleanSystemServicesCache: _localConfig.systemOptimizer.cleanSystemServicesCache,
                    cleanProcessWorkingSet: _localConfig.systemOptimizer.cleanProcessWorkingSet,
                    optimizePageFile: _localConfig.systemOptimizer.optimizePageFile,
                    cleanTempFiles: _localConfig.systemOptimizer.cleanTempFiles,
                    optimizeStartup: _localConfig.systemOptimizer.optimizeStartup,
                    optimizeServices: _localConfig.systemOptimizer.optimizeServices,
                    cleanDiskSpace: _localConfig.systemOptimizer.cleanDiskSpace,
                    cleanWindowsUpdateCache: _localConfig.systemOptimizer.cleanWindowsUpdateCache,
                    emptyRecycleBin: _localConfig.systemOptimizer.emptyRecycleBin,
                    cleanBrowserCache: _localConfig.systemOptimizer.cleanBrowserCache,
                    optimizeNetwork: _localConfig.systemOptimizer.optimizeNetwork,
                  ),
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingDropdown(
            '内存优化级别',
            _localConfig.systemOptimizer.memoryOptimizationLevel,
            const ['light', 'normal', 'aggressive'],
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: SystemOptimizerConfig(
                    enabled: _localConfig.systemOptimizer.enabled,
                    cleanMemory: _localConfig.systemOptimizer.cleanMemory,
                    memoryOptimizationLevel: value,
                    cleanFileSystemCache: _localConfig.systemOptimizer.cleanFileSystemCache,
                    cleanSystemServicesCache: _localConfig.systemOptimizer.cleanSystemServicesCache,
                    cleanProcessWorkingSet: _localConfig.systemOptimizer.cleanProcessWorkingSet,
                    optimizePageFile: _localConfig.systemOptimizer.optimizePageFile,
                    cleanTempFiles: _localConfig.systemOptimizer.cleanTempFiles,
                    optimizeStartup: _localConfig.systemOptimizer.optimizeStartup,
                    optimizeServices: _localConfig.systemOptimizer.optimizeServices,
                    cleanDiskSpace: _localConfig.systemOptimizer.cleanDiskSpace,
                    cleanWindowsUpdateCache: _localConfig.systemOptimizer.cleanWindowsUpdateCache,
                    emptyRecycleBin: _localConfig.systemOptimizer.emptyRecycleBin,
                    cleanBrowserCache: _localConfig.systemOptimizer.cleanBrowserCache,
                    optimizeNetwork: _localConfig.systemOptimizer.optimizeNetwork,
                  ),
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSwitch(
            '清理文件系统缓存',
            _localConfig.systemOptimizer.cleanFileSystemCache,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: SystemOptimizerConfig(
                    enabled: _localConfig.systemOptimizer.enabled,
                    cleanMemory: _localConfig.systemOptimizer.cleanMemory,
                    memoryOptimizationLevel: _localConfig.systemOptimizer.memoryOptimizationLevel,
                    cleanFileSystemCache: value,
                    cleanSystemServicesCache: _localConfig.systemOptimizer.cleanSystemServicesCache,
                    cleanProcessWorkingSet: _localConfig.systemOptimizer.cleanProcessWorkingSet,
                    optimizePageFile: _localConfig.systemOptimizer.optimizePageFile,
                    cleanTempFiles: _localConfig.systemOptimizer.cleanTempFiles,
                    optimizeStartup: _localConfig.systemOptimizer.optimizeStartup,
                    optimizeServices: _localConfig.systemOptimizer.optimizeServices,
                    cleanDiskSpace: _localConfig.systemOptimizer.cleanDiskSpace,
                    cleanWindowsUpdateCache: _localConfig.systemOptimizer.cleanWindowsUpdateCache,
                    emptyRecycleBin: _localConfig.systemOptimizer.emptyRecycleBin,
                    cleanBrowserCache: _localConfig.systemOptimizer.cleanBrowserCache,
                    optimizeNetwork: _localConfig.systemOptimizer.optimizeNetwork,
                  ),
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSwitch(
            '清理系统服务缓存',
            _localConfig.systemOptimizer.cleanSystemServicesCache,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: SystemOptimizerConfig(
                    enabled: _localConfig.systemOptimizer.enabled,
                    cleanMemory: _localConfig.systemOptimizer.cleanMemory,
                    memoryOptimizationLevel: _localConfig.systemOptimizer.memoryOptimizationLevel,
                    cleanFileSystemCache: _localConfig.systemOptimizer.cleanFileSystemCache,
                    cleanSystemServicesCache: value,
                    cleanProcessWorkingSet: _localConfig.systemOptimizer.cleanProcessWorkingSet,
                    optimizePageFile: _localConfig.systemOptimizer.optimizePageFile,
                    cleanTempFiles: _localConfig.systemOptimizer.cleanTempFiles,
                    optimizeStartup: _localConfig.systemOptimizer.optimizeStartup,
                    optimizeServices: _localConfig.systemOptimizer.optimizeServices,
                    cleanDiskSpace: _localConfig.systemOptimizer.cleanDiskSpace,
                    cleanWindowsUpdateCache: _localConfig.systemOptimizer.cleanWindowsUpdateCache,
                    emptyRecycleBin: _localConfig.systemOptimizer.emptyRecycleBin,
                    cleanBrowserCache: _localConfig.systemOptimizer.cleanBrowserCache,
                    optimizeNetwork: _localConfig.systemOptimizer.optimizeNetwork,
                  ),
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSwitch(
            '清理进程工作集',
            _localConfig.systemOptimizer.cleanProcessWorkingSet,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: SystemOptimizerConfig(
                    enabled: _localConfig.systemOptimizer.enabled,
                    cleanMemory: _localConfig.systemOptimizer.cleanMemory,
                    memoryOptimizationLevel: _localConfig.systemOptimizer.memoryOptimizationLevel,
                    cleanFileSystemCache: _localConfig.systemOptimizer.cleanFileSystemCache,
                    cleanSystemServicesCache: _localConfig.systemOptimizer.cleanSystemServicesCache,
                    cleanProcessWorkingSet: value,
                    optimizePageFile: _localConfig.systemOptimizer.optimizePageFile,
                    cleanTempFiles: _localConfig.systemOptimizer.cleanTempFiles,
                    optimizeStartup: _localConfig.systemOptimizer.optimizeStartup,
                    optimizeServices: _localConfig.systemOptimizer.optimizeServices,
                    cleanDiskSpace: _localConfig.systemOptimizer.cleanDiskSpace,
                    cleanWindowsUpdateCache: _localConfig.systemOptimizer.cleanWindowsUpdateCache,
                    emptyRecycleBin: _localConfig.systemOptimizer.emptyRecycleBin,
                    cleanBrowserCache: _localConfig.systemOptimizer.cleanBrowserCache,
                    optimizeNetwork: _localConfig.systemOptimizer.optimizeNetwork,
                  ),
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSwitch(
            '优化分页文件',
            _localConfig.systemOptimizer.optimizePageFile,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: SystemOptimizerConfig(
                    enabled: _localConfig.systemOptimizer.enabled,
                    cleanMemory: _localConfig.systemOptimizer.cleanMemory,
                    memoryOptimizationLevel: _localConfig.systemOptimizer.memoryOptimizationLevel,
                    cleanFileSystemCache: _localConfig.systemOptimizer.cleanFileSystemCache,
                    cleanSystemServicesCache: _localConfig.systemOptimizer.cleanSystemServicesCache,
                    cleanProcessWorkingSet: _localConfig.systemOptimizer.cleanProcessWorkingSet,
                    optimizePageFile: value,
                    cleanTempFiles: _localConfig.systemOptimizer.cleanTempFiles,
                    optimizeStartup: _localConfig.systemOptimizer.optimizeStartup,
                    optimizeServices: _localConfig.systemOptimizer.optimizeServices,
                    cleanDiskSpace: _localConfig.systemOptimizer.cleanDiskSpace,
                    cleanWindowsUpdateCache: _localConfig.systemOptimizer.cleanWindowsUpdateCache,
                    emptyRecycleBin: _localConfig.systemOptimizer.emptyRecycleBin,
                    cleanBrowserCache: _localConfig.systemOptimizer.cleanBrowserCache,
                    optimizeNetwork: _localConfig.systemOptimizer.optimizeNetwork,
                  ),
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSwitch(
            '清理临时文件',
            _localConfig.systemOptimizer.cleanTempFiles,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: SystemOptimizerConfig(
                    enabled: _localConfig.systemOptimizer.enabled,
                    cleanMemory: _localConfig.systemOptimizer.cleanMemory,
                    memoryOptimizationLevel: _localConfig.systemOptimizer.memoryOptimizationLevel,
                    cleanFileSystemCache: _localConfig.systemOptimizer.cleanFileSystemCache,
                    cleanSystemServicesCache: _localConfig.systemOptimizer.cleanSystemServicesCache,
                    cleanProcessWorkingSet: _localConfig.systemOptimizer.cleanProcessWorkingSet,
                    optimizePageFile: _localConfig.systemOptimizer.optimizePageFile,
                    cleanTempFiles: value,
                    optimizeStartup: _localConfig.systemOptimizer.optimizeStartup,
                    optimizeServices: _localConfig.systemOptimizer.optimizeServices,
                    cleanDiskSpace: _localConfig.systemOptimizer.cleanDiskSpace,
                    cleanWindowsUpdateCache: _localConfig.systemOptimizer.cleanWindowsUpdateCache,
                    emptyRecycleBin: _localConfig.systemOptimizer.emptyRecycleBin,
                    cleanBrowserCache: _localConfig.systemOptimizer.cleanBrowserCache,
                    optimizeNetwork: _localConfig.systemOptimizer.optimizeNetwork,
                  ),
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSwitch(
            '优化启动项',
            _localConfig.systemOptimizer.optimizeStartup,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: SystemOptimizerConfig(
                    enabled: _localConfig.systemOptimizer.enabled,
                    cleanMemory: _localConfig.systemOptimizer.cleanMemory,
                    memoryOptimizationLevel: _localConfig.systemOptimizer.memoryOptimizationLevel,
                    cleanFileSystemCache: _localConfig.systemOptimizer.cleanFileSystemCache,
                    cleanSystemServicesCache: _localConfig.systemOptimizer.cleanSystemServicesCache,
                    cleanProcessWorkingSet: _localConfig.systemOptimizer.cleanProcessWorkingSet,
                    optimizePageFile: _localConfig.systemOptimizer.optimizePageFile,
                    cleanTempFiles: _localConfig.systemOptimizer.cleanTempFiles,
                    optimizeStartup: value,
                    optimizeServices: _localConfig.systemOptimizer.optimizeServices,
                    cleanDiskSpace: _localConfig.systemOptimizer.cleanDiskSpace,
                    cleanWindowsUpdateCache: _localConfig.systemOptimizer.cleanWindowsUpdateCache,
                    emptyRecycleBin: _localConfig.systemOptimizer.emptyRecycleBin,
                    cleanBrowserCache: _localConfig.systemOptimizer.cleanBrowserCache,
                    optimizeNetwork: _localConfig.systemOptimizer.optimizeNetwork,
                  ),
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSwitch(
            '优化系统服务',
            _localConfig.systemOptimizer.optimizeServices,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: SystemOptimizerConfig(
                    enabled: _localConfig.systemOptimizer.enabled,
                    cleanMemory: _localConfig.systemOptimizer.cleanMemory,
                    memoryOptimizationLevel: _localConfig.systemOptimizer.memoryOptimizationLevel,
                    cleanFileSystemCache: _localConfig.systemOptimizer.cleanFileSystemCache,
                    cleanSystemServicesCache: _localConfig.systemOptimizer.cleanSystemServicesCache,
                    cleanProcessWorkingSet: _localConfig.systemOptimizer.cleanProcessWorkingSet,
                    optimizePageFile: _localConfig.systemOptimizer.optimizePageFile,
                    cleanTempFiles: _localConfig.systemOptimizer.cleanTempFiles,
                    optimizeStartup: _localConfig.systemOptimizer.optimizeStartup,
                    optimizeServices: value,
                    cleanDiskSpace: _localConfig.systemOptimizer.cleanDiskSpace,
                    cleanWindowsUpdateCache: _localConfig.systemOptimizer.cleanWindowsUpdateCache,
                    emptyRecycleBin: _localConfig.systemOptimizer.emptyRecycleBin,
                    cleanBrowserCache: _localConfig.systemOptimizer.cleanBrowserCache,
                    optimizeNetwork: _localConfig.systemOptimizer.optimizeNetwork,
                  ),
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSwitch(
            '清理磁盘空间',
            _localConfig.systemOptimizer.cleanDiskSpace,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: SystemOptimizerConfig(
                    enabled: _localConfig.systemOptimizer.enabled,
                    cleanMemory: _localConfig.systemOptimizer.cleanMemory,
                    memoryOptimizationLevel: _localConfig.systemOptimizer.memoryOptimizationLevel,
                    cleanFileSystemCache: _localConfig.systemOptimizer.cleanFileSystemCache,
                    cleanSystemServicesCache: _localConfig.systemOptimizer.cleanSystemServicesCache,
                    cleanProcessWorkingSet: _localConfig.systemOptimizer.cleanProcessWorkingSet,
                    optimizePageFile: _localConfig.systemOptimizer.optimizePageFile,
                    cleanTempFiles: _localConfig.systemOptimizer.cleanTempFiles,
                    optimizeStartup: _localConfig.systemOptimizer.optimizeStartup,
                    optimizeServices: _localConfig.systemOptimizer.optimizeServices,
                    cleanDiskSpace: value,
                    cleanWindowsUpdateCache: _localConfig.systemOptimizer.cleanWindowsUpdateCache,
                    emptyRecycleBin: _localConfig.systemOptimizer.emptyRecycleBin,
                    cleanBrowserCache: _localConfig.systemOptimizer.cleanBrowserCache,
                    optimizeNetwork: _localConfig.systemOptimizer.optimizeNetwork,
                  ),
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSwitch(
            '清理Windows更新缓存',
            _localConfig.systemOptimizer.cleanWindowsUpdateCache,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: SystemOptimizerConfig(
                    enabled: _localConfig.systemOptimizer.enabled,
                    cleanMemory: _localConfig.systemOptimizer.cleanMemory,
                    memoryOptimizationLevel: _localConfig.systemOptimizer.memoryOptimizationLevel,
                    cleanFileSystemCache: _localConfig.systemOptimizer.cleanFileSystemCache,
                    cleanSystemServicesCache: _localConfig.systemOptimizer.cleanSystemServicesCache,
                    cleanProcessWorkingSet: _localConfig.systemOptimizer.cleanProcessWorkingSet,
                    optimizePageFile: _localConfig.systemOptimizer.optimizePageFile,
                    cleanTempFiles: _localConfig.systemOptimizer.cleanTempFiles,
                    optimizeStartup: _localConfig.systemOptimizer.optimizeStartup,
                    optimizeServices: _localConfig.systemOptimizer.optimizeServices,
                    cleanDiskSpace: _localConfig.systemOptimizer.cleanDiskSpace,
                    cleanWindowsUpdateCache: value,
                    emptyRecycleBin: _localConfig.systemOptimizer.emptyRecycleBin,
                    cleanBrowserCache: _localConfig.systemOptimizer.cleanBrowserCache,
                    optimizeNetwork: _localConfig.systemOptimizer.optimizeNetwork,
                  ),
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSwitch(
            '清空回收站',
            _localConfig.systemOptimizer.emptyRecycleBin,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: SystemOptimizerConfig(
                    enabled: _localConfig.systemOptimizer.enabled,
                    cleanMemory: _localConfig.systemOptimizer.cleanMemory,
                    memoryOptimizationLevel: _localConfig.systemOptimizer.memoryOptimizationLevel,
                    cleanFileSystemCache: _localConfig.systemOptimizer.cleanFileSystemCache,
                    cleanSystemServicesCache: _localConfig.systemOptimizer.cleanSystemServicesCache,
                    cleanProcessWorkingSet: _localConfig.systemOptimizer.cleanProcessWorkingSet,
                    optimizePageFile: _localConfig.systemOptimizer.optimizePageFile,
                    cleanTempFiles: _localConfig.systemOptimizer.cleanTempFiles,
                    optimizeStartup: _localConfig.systemOptimizer.optimizeStartup,
                    optimizeServices: _localConfig.systemOptimizer.optimizeServices,
                    cleanDiskSpace: _localConfig.systemOptimizer.cleanDiskSpace,
                    cleanWindowsUpdateCache: _localConfig.systemOptimizer.cleanWindowsUpdateCache,
                    emptyRecycleBin: value,
                    cleanBrowserCache: _localConfig.systemOptimizer.cleanBrowserCache,
                    optimizeNetwork: _localConfig.systemOptimizer.optimizeNetwork,
                  ),
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSwitch(
            '清理浏览器缓存',
            _localConfig.systemOptimizer.cleanBrowserCache,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: SystemOptimizerConfig(
                    enabled: _localConfig.systemOptimizer.enabled,
                    cleanMemory: _localConfig.systemOptimizer.cleanMemory,
                    memoryOptimizationLevel: _localConfig.systemOptimizer.memoryOptimizationLevel,
                    cleanFileSystemCache: _localConfig.systemOptimizer.cleanFileSystemCache,
                    cleanSystemServicesCache: _localConfig.systemOptimizer.cleanSystemServicesCache,
                    cleanProcessWorkingSet: _localConfig.systemOptimizer.cleanProcessWorkingSet,
                    optimizePageFile: _localConfig.systemOptimizer.optimizePageFile,
                    cleanTempFiles: _localConfig.systemOptimizer.cleanTempFiles,
                    optimizeStartup: _localConfig.systemOptimizer.optimizeStartup,
                    optimizeServices: _localConfig.systemOptimizer.optimizeServices,
                    cleanDiskSpace: _localConfig.systemOptimizer.cleanDiskSpace,
                    cleanWindowsUpdateCache: _localConfig.systemOptimizer.cleanWindowsUpdateCache,
                    emptyRecycleBin: _localConfig.systemOptimizer.emptyRecycleBin,
                    cleanBrowserCache: value,
                    optimizeNetwork: _localConfig.systemOptimizer.optimizeNetwork,
                  ),
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
          ),
          _buildSettingSwitch(
            '优化网络设置',
            _localConfig.systemOptimizer.optimizeNetwork,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: SystemOptimizerConfig(
                    enabled: _localConfig.systemOptimizer.enabled,
                    cleanMemory: _localConfig.systemOptimizer.cleanMemory,
                    memoryOptimizationLevel: _localConfig.systemOptimizer.memoryOptimizationLevel,
                    cleanFileSystemCache: _localConfig.systemOptimizer.cleanFileSystemCache,
                    cleanSystemServicesCache: _localConfig.systemOptimizer.cleanSystemServicesCache,
                    cleanProcessWorkingSet: _localConfig.systemOptimizer.cleanProcessWorkingSet,
                    optimizePageFile: _localConfig.systemOptimizer.optimizePageFile,
                    cleanTempFiles: _localConfig.systemOptimizer.cleanTempFiles,
                    optimizeStartup: _localConfig.systemOptimizer.optimizeStartup,
                    optimizeServices: _localConfig.systemOptimizer.optimizeServices,
                    cleanDiskSpace: _localConfig.systemOptimizer.cleanDiskSpace,
                    cleanWindowsUpdateCache: _localConfig.systemOptimizer.cleanWindowsUpdateCache,
                    emptyRecycleBin: _localConfig.systemOptimizer.emptyRecycleBin,
                    cleanBrowserCache: _localConfig.systemOptimizer.cleanBrowserCache,
                    optimizeNetwork: value,
                  ),
                  proxyManager: _localConfig.proxyManager,
                );
              });
            },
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
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: ProxyManagerConfig(
                    enabled: value,
                    autoSwitchProxy: _localConfig.proxyManager.autoSwitchProxy,
                    proxyConfigurations: _localConfig.proxyManager.proxyConfigurations,
                    proxyRules: _localConfig.proxyManager.proxyRules,
                  ),
                );
              });
            },
          ),
          _buildSettingSwitch(
            '自动切换代理',
            _localConfig.proxyManager.autoSwitchProxy,
            (value) {
              setState(() {
                _localConfig = AppConfig(
                  general: _localConfig.general,
                  performance: _localConfig.performance,
                  proxy: _localConfig.proxy,
                  memory: _localConfig.memory,
                  systemOptimizer: _localConfig.systemOptimizer,
                  proxyManager: ProxyManagerConfig(
                    enabled: _localConfig.proxyManager.enabled,
                    autoSwitchProxy: value,
                    proxyConfigurations: _localConfig.proxyManager.proxyConfigurations,
                    proxyRules: _localConfig.proxyManager.proxyRules,
                  ),
                );
              });
            },
          ),
          // 代理配置列表（这里只是一个占位符，实际实现需要更复杂的UI）
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children:
                  [
                    const Text('代理配置列表', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('当前配置数量: ${_localConfig.proxyManager.proxyConfigurations.length}'),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () {
                        // 这里应该打开一个新的界面来管理代理配置列表
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('代理配置管理功能正在开发中...'))
                        );
                      },
                      child: const Text('管理代理配置'),
                    ),
                  ],
              ),
            ),
          ),
          // 代理规则（这里只是一个占位符，实际实现需要更复杂的UI）
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children:
                  [
                    const Text('代理切换规则', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text('当前规则数量: ${_localConfig.proxyManager.proxyRules.length}'),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () {
                        // 这里应该打开一个新的界面来管理代理规则
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('代理规则管理功能正在开发中...'))
                        );
                      },
                      child: const Text('管理代理规则'),
                    ),
                  ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 辅助方法：构建开关设置项
  Widget _buildSettingSwitch(String title, bool value, Function(bool) onChanged) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontSize: 16)),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }

  // 辅助方法：构建下拉选择设置项
  Widget _buildSettingDropdown(
      String title, 
      String value, 
      List<String> items,
      Function(String) onChanged) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontSize: 16)),
            DropdownButton<String>(
              value: value,
              onChanged: (String? newValue) {
                if (newValue != null) {
                  onChanged(newValue);
                }
              },
              items: items.map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  // 辅助方法：构建滑块设置项
  Widget _buildSettingSlider(
      String title, 
      double value, 
      double min, 
      double max, 
      double divisions,
      Function(double) onChanged) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(fontSize: 16)),
                Text(value.toStringAsFixed(1)),
              ],
            ),
            Slider(
              value: value,
              min: min,
              max: max,
              divisions: (divisions * (max - min)).toInt(),
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }

  // 辅助方法：构建文本输入设置项
  Widget _buildSettingTextField(String title, String value, Function(String) onChanged) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            TextFormField(
              initialValue: value,
              onChanged: onChanged,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.all(8.0),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 辅助方法：构建数字输入设置项
  Widget _buildSettingNumberField(String title, String value, Function(String) onChanged) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            TextFormField(
              initialValue: value,
              onChanged: onChanged,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.all(8.0),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 辅助方法：构建密码输入设置项
  Widget _buildSettingPasswordField(String title, String value, Function(String) onChanged) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            TextFormField(
              initialValue: value,
              onChanged: onChanged,
              obscureText: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.all(8.0),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 辅助方法：构建复选框设置项
  Widget _buildCheckbox(String title, bool value, Function(bool?) onChanged) {
    return CheckboxListTile(
      title: Text(title),
      value: value,
      onChanged: onChanged,
      controlAffinity: ListTileControlAffinity.leading,
    );
  }
}