import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/app_config.dart';
import '../utils/config_manager.dart';
import '../modules/log_manager.dart' as log;
import '../utils/system_monitor_util.dart';
import '../utils/system_optimizer_util.dart' show SystemOptimizerUtil, CleanupOptions;
// import '../utils/system_optimizer.dart'; // 不存在的文件，已注释
// import '../utils/file_util.dart'; // 暂时注释，需要时取消

// 条件导入文件系统相关库
import 'dart:io' if (dart.library.html) 'dart:html' as io;

/// 设置页面，允许用户配置应用程序的各项参数
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  SettingsScreenState createState() => SettingsScreenState();
}

class SettingsScreenState extends State<SettingsScreen> {
  // 应用配置
  AppConfig _config = AppConfig.defaultConfig();
  bool _isLoading = true;
  bool _hasChanges = false;

  // 初始化配置
  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  /// 从存储中加载设置
  Future<void> _loadSettings() async {
    try {
      // 初始化LogManager
      log.LogManager.init();

      final config = await ConfigManager.loadConfig();
      setState(() {
        _config = config;
        _isLoading = false;
      });
      log.LogManager.logInfo('设置加载成功', 'SettingsScreen');
    } catch (e) {
        log.LogManager.logError('初始化设置失败: $e', 'SettingsScreen');
      setState(() {
        _isLoading = false;
        // 使用默认配置
        _config = AppConfig.defaultConfig();
      });
      _showSnackBar('加载设置失败，使用默认配置');
    }
  }

  /// 保存设置到存储中
  Future<void> _saveSettings() async {
    try {
      log.LogManager.logInfo('开始保存设置', 'SettingsScreen');
      // 输出保存的配置信息到日志
      log.LogManager.logInfo(
          '保存的配置: 主题=${_config.themeMode.toString()}, 自动启动=${_config.autoStart}, 通知=${_config.showNotifications}',
          'SettingsScreen');
      log.LogManager.logInfo(
          '系统优化配置: 内存=${_config.memoryOptimizationEnabled}, 启动项=${_config.startupOptimizationEnabled}, 服务=${_config.servicesOptimizationEnabled}',
          'SettingsScreen');
      log.LogManager.logInfo(
          '日志配置: 级别=${_config.logLevel.toString().split('.').last}, 最大大小=${_config.maxLogSizeMB}MB',
          'SettingsScreen');

      // 保存配置
      await ConfigManager.saveConfig(_config);

      // 更新LogManager的日志级别
      log.LogManager.setLogLevelFromString(_config.logLevel.toString().split('.').last);

      // 通知应用程序刷新主题
      if (!mounted) return;
      if (ModalRoute.of(context)?.isCurrent == false) {
        Navigator.pop(context);
      } else {
        // 刷新当前页面以应用新主题
        setState(() {});
      }

      // 显示保存成功提示
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('设置已成功保存'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }

      setState(() {
        _hasChanges = false;
      });
      log.LogManager.logInfo('设置已保存', 'SettingsScreen');
    } catch (e) {
      log.LogManager.logError('保存设置失败: $e', 'SettingsScreen');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('保存设置失败: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  /// 显示 SnackBar 消息
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  /// 处理设置变更
  void _handleSettingChange(String key, dynamic value) {
    setState(() {
      switch (key) {
        case 'themeMode':
          _config = _config.copyWith(themeMode: value as ThemeMode);
          break;
        case 'autoStart':
          _config = _config.copyWith(autoStart: value);
          // 仅在非Web平台处理自动启动设置
          if (!kIsWeb) {
            _applyAutoStartSetting(value);
          }
          break;
        case 'showNotifications':
          _config = _config.copyWith(showNotifications: value);
          break;
        case 'minimizeToTray':
          _config = _config.copyWith(minimizeToTray: value);
          break;
        case 'refreshRate':
          _config = _config.copyWith(refreshRate: value);
          break;
        case 'language':
          _config = _config.copyWith(language: value);
          break;
        case 'checkUpdates':
          _config = _config.copyWith(checkUpdates: value);
          break;
        case 'darkTheme':
          _config = _config.copyWith(darkTheme: value);
          break;
        case 'showSystemTray':
          _config = _config.copyWith(showSystemTray: value as bool);
          break;
        case 'memoryOptimizationEnabled':
          _config = _config.copyWith(memoryOptimizationEnabled: value as bool);
          if (value) {
            _performOptimization('内存优化', () => _optimizeSystem('memory'));
          }
          break;
        case 'startupOptimizationEnabled':
          _config = _config.copyWith(startupOptimizationEnabled: value as bool);
          if (value) {
            _performOptimization('启动项优化', () => _optimizeSystem('startup'));
          }
          break;
        case 'servicesOptimizationEnabled':
          _config = _config.copyWith(servicesOptimizationEnabled: value as bool);
          if (value) {
            _performOptimization('服务优化', () => _optimizeSystem('services'));
          }
          break;
        case 'diskCleanupEnabled':
          _config = _config.copyWith(diskCleanupEnabled: value as bool);
          if (value) {
            _performOptimization('磁盘清理', () => _optimizeSystem('disk'));
          }
          break;
        case 'networkOptimizationEnabled':
          _config = _config.copyWith(networkOptimizationEnabled: value as bool);
          if (value) {
            _performOptimization('网络优化', () => _optimizeSystem('network'));
          }
          break;
        case 'logLevel':
            // 将字符串值转换为LogLevel枚举
            String levelStr = value as String; // 确保值是字符串类型
            LogLevel logLevel;
            switch (levelStr.toLowerCase()) {
              case 'verbose':
                logLevel = LogLevel.verbose;
                break;
              case 'debug':
                logLevel = LogLevel.debug;
                break;
              case 'info':
                logLevel = LogLevel.info;
                break;
              case 'warning':
                logLevel = LogLevel.warning;
                break;
              case 'error':
                logLevel = LogLevel.error;
                break;
              default:
                logLevel = LogLevel.info; // 默认级别
                levelStr = 'info'; // 确保使用有效的字符串值
            }
            _config = _config.copyWith(logLevel: logLevel);
            log.LogManager.setLogLevelFromString(levelStr); // 设置日志级别
          break;
        case 'maxLogSizeMB':
          _config = _config.copyWith(maxLogSizeMB: value);
          break;
        case 'autoCleanupEnabled':
          _config = _config.copyWith(autoCleanupEnabled: value as bool);
          break;
        case 'cleanupFrequency':
          _config = _config.copyWith(cleanupFrequency: value as CleanupTaskFrequency);
          break;
        case 'cleanupHour':
          _config = _config.copyWith(cleanupHour: value as int);
          break;
        case 'cleanupMinute':
          _config = _config.copyWith(cleanupMinute: value as int);
          break;
        case 'browserCleanupTargets':
            // 确保正确处理类型转换
            if (value is List) {
              // 这里可能需要根据实际情况转换元素类型
              _config = _config.copyWith(browserCleanupTargets: value.cast<BrowserTarget>());
            }
            break;
        case 'secureDeletionEnabled':
          _config = _config.copyWith(secureDeletionEnabled: value as bool);
          break;
        case 'secureDeletionPasses':
          _config = _config.copyWith(secureDeletionPasses: value as int);
          break;
        case 'performanceConfig':
          _config = _config.copyWith(performanceConfig: value);
          break;
      }
      _hasChanges = true;
    });
  }

  /// 应用开机自启动设置
  Future<void> _applyAutoStartSetting(bool enable) async {
    try {
      log.LogManager.logInfo('正在更新开机自启动设置: $enable', 'SettingsScreen');
      // 调用ConfigManager的方法来设置开机自启动
      final success = await ConfigManager().setStartupWithWindows(enable);
      if (success) {
        log.LogManager.logInfo('开机自启动设置更新成功', 'SettingsScreen');
      } else {
        log.LogManager.logWarning('开机自启动设置更新失败', 'SettingsScreen');
        if (mounted) {
          _showSnackBar('应用开机自启动设置失败，请确保您有足够权限');
        }
      }
    } catch (e) {
      log.LogManager.logError('更新开机自启动设置时出错: $e', 'SettingsScreen');
      if (mounted) {
        _showSnackBar('应用开机自启动设置时发生错误');
      }
    }
  }

  /// 执行优化操作并显示进度
  Future<void> _performOptimization(
      String name, Future<bool> Function() optimizationFunction) async {
    try {
      if (!mounted) return;

      // 显示加载指示器
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: Text('正在执行$name'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text('正在优化系统，请稍候...'),
            ],
          ),
        ),
      );

      // 执行优化
      final success = await optimizationFunction();

      // 关闭对话框
      if (mounted) {
        Navigator.pop(context);

        // 显示结果
        if (success) {
          _showSnackBar('$name执行成功');
        } else {
          _showSnackBar('$name执行完成，但部分操作可能未成功');
        }
      }
    } catch (e) {
      log.LogManager.logError('执行$name失败: $e', 'SettingsScreen');
      if (mounted) {
        Navigator.pop(context);
        _showSnackBar('执行$name时发生错误: $e');
      }
    }
  }

  Future<bool> _optimizeSystem(String optimizationType) async {
    // 使用SystemOptimizerUtil单例执行优化操作
    final optimizer = SystemOptimizerUtil.instance;
    
    // 根据优化类型执行不同的操作
    switch (optimizationType) {
      case 'memory':
        // 执行内存优化
        await optimizer.cleanupSystemTrash(CleanupOptions(includeTemporaryFiles: true));
        return true;
      case 'startup':
        // 执行启动项优化
        // 使用默认清理选项
        await optimizer.cleanupSystemTrash(CleanupOptions());
        return true;
      case 'services':
      case 'disk':
      case 'network':
        // 其他优化类型使用默认清理选项
        await optimizer.cleanupSystemTrash(CleanupOptions());
        return true;
      default:
        return false;
    }
  }

  /// 重置所有设置
  void _resetSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('重置所有设置'),
        content: const Text('确定要将所有设置重置为默认值吗？此操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () {
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              try {
                // 获取默认配置
                final defaultConfig = AppConfig.defaultConfig();
                setState(() {
                  _config = defaultConfig;
                  _hasChanges = true;
                });
                // 立即保存默认配置
                await ConfigManager.saveConfig(defaultConfig);
                // 重置LogManager的日志级别
                log.LogManager.setLogLevelFromString(defaultConfig.logLevel.toString().split('.').last);
                // 更新开机自启动设置
                await _applyAutoStartSetting(defaultConfig.autoStart);

                _showSnackBar('所有设置已重置为默认值');
                log.LogManager.logInfo('设置已重置为默认值', 'SettingsScreen');
              } catch (e) {
                _showSnackBar('重置设置失败: $e');
                log.LogManager.logError('重置设置失败: $e', 'SettingsScreen');
              }
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('重置'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text('设置')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
        actions: [
          if (_hasChanges)
            TextButton(
              onPressed: _saveSettings,
              style: TextButton.styleFrom(
                foregroundColor: Colors.blue,
              ),
              child: const Text('保存'),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildGeneralSection(),
            const SizedBox(height: 24),
            _buildAppearanceSection(),
            const SizedBox(height: 24),
            _buildBehaviorSection(),
            const SizedBox(height: 24),
            _buildSystemOptimizationSection(),
            const SizedBox(height: 24),
            _buildCleanupTasksSection(),
            const SizedBox(height: 24),
            _buildLogsSection(),
            const SizedBox(height: 24),
            _buildSystemSection(),
            const SizedBox(height: 24),
            _buildAboutSection(),
            const SizedBox(height: 50), // 底部留一些空白
          ],
        ),
      ),
    );
  }

  /// 构建通用设置部分
  Widget _buildGeneralSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '通用',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildLanguageSelector(),
            _buildCheckUpdatesToggle(),
          ],
        ),
      ),
    );
  }

  /// 构建外观设置部分
  Widget _buildAppearanceSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '外观',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildThemeSelector(),
            _buildRefreshRateSelector(),
          ],
        ),
      ),
    );
  }

  /// 构建行为设置部分
  Widget _buildBehaviorSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '行为',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildAutoStartToggle(),
            _buildShowNotificationsToggle(),
            _buildMinimizeToTrayToggle(),
            _buildShowSystemTrayToggle(),
          ],
        ),
      ),
    );
  }

  /// 构建系统优化设置部分
  Widget _buildSystemOptimizationSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '系统优化',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildMemoryOptimizationToggle(),
            _buildStartupOptimizationToggle(),
            _buildServicesOptimizationToggle(),
            _buildDiskCleanupToggle(),
            _buildNetworkOptimizationToggle(),
          ],
        ),
      ),
    );
  }

  /// 构建清理任务配置部分
  Widget _buildCleanupTasksSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '清理任务',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildAutoCleanupToggle(),
            if (_config.autoCleanupEnabled) ...[
              _buildCleanupFrequencySelector(),
              _buildCleanupTimeSelector(),
              _buildBrowserCleanupTargets(),
              _buildPerformanceMonitorOptions(),
              _buildSecureDeletionOptions(),
            ],
          ],
        ),
      ),
    );
  }

  /// 构建自动清理开关
  Widget _buildAutoCleanupToggle() {
    return SwitchListTile(
      title: const Text('启用自动清理任务'),
      subtitle: const Text('定期自动执行系统清理操作'),
      value: _config.autoCleanupEnabled,
      onChanged: (value) {
        _handleSettingChange('autoCleanupEnabled', value);
      },
    );
  }

  /// 构建清理频率选择器
  Widget _buildCleanupFrequencySelector() {
    return DropdownButtonFormField<CleanupTaskFrequency>(
      value: _config.cleanupFrequency,
      decoration: const InputDecoration(
        labelText: '清理频率',
        helperText: '设置自动清理的执行频率',
      ),
      items: [
        DropdownMenuItem(
          value: CleanupTaskFrequency.daily,
          child: const Text('每天'),
        ),
        DropdownMenuItem(
          value: CleanupTaskFrequency.weekly,
          child: const Text('每周'),
        ),
        DropdownMenuItem(
          value: CleanupTaskFrequency.monthly,
          child: const Text('每月'),
        ),
      ],
      onChanged: (value) {
        if (value != null) {
          _handleSettingChange('cleanupFrequency', value);
        }
      },
    );
  }

  /// 构建清理时间选择器
  Widget _buildCleanupTimeSelector() {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<int>(
            value: _config.cleanupHour,
            decoration: const InputDecoration(
              labelText: '小时',
              helperText: '选择清理执行的小时',
            ),
            items: List<int>.generate(24, (i) => i).map((hour) {
              return DropdownMenuItem<int>(
                value: hour,
                child: Text('$hour:00'),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                _handleSettingChange('cleanupHour', value);
              }
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: DropdownButtonFormField<int>(
            value: _config.cleanupMinute,
            decoration: const InputDecoration(
              labelText: '分钟',
              helperText: '选择清理执行的分钟',
            ),
            items: List<int>.generate(60, (i) => i)
                .where((minute) => minute % 5 == 0)
                .map((minute) {
              return DropdownMenuItem<int>(
                value: minute,
                child: Text(minute.toString().padLeft(2, '0')),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                _handleSettingChange('cleanupMinute', value);
              }
            },
          ),
        ),
      ],
    );
  }

  /// 构建浏览器清理目标选择器
  Widget _buildBrowserCleanupTargets() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('浏览器数据清理:'),
        const SizedBox(height: 8),
        _buildBrowserCheckbox('Chrome', 'chrome'),
        _buildBrowserCheckbox('Edge', 'edge'),
        _buildBrowserCheckbox('Firefox', 'firefox'),
        _buildBrowserCheckbox('Opera', 'opera'),
      ],
    );
  }

  /// 将浏览器字符串键转换为BrowserTarget枚举
  BrowserTarget _stringToBrowserTarget(String browserKey) {
    switch (browserKey) {
      case 'chrome':
        return BrowserTarget.chrome;
      case 'firefox':
        return BrowserTarget.firefox;
      case 'edge':
        return BrowserTarget.edge;
      case 'opera':
        return BrowserTarget.opera;
      default:
        return BrowserTarget.chrome; // 默认值
    }
  }

  /// 构建浏览器复选框
  Widget _buildBrowserCheckbox(String label, String browserKey) {
    final browserTarget = _stringToBrowserTarget(browserKey);
    final isChecked = _config.browserCleanupTargets.contains(browserTarget);

    return CheckboxListTile(
      title: Text(label),
      value: isChecked,
      onChanged: (checked) {
        final newTargets = List<BrowserTarget>.from(_config.browserCleanupTargets);
        if (checked != null) {
          if (checked && !isChecked) {
            newTargets.add(browserTarget);
          } else if (!checked && isChecked) {
            newTargets.remove(browserTarget);
          }
          _handleSettingChange('browserCleanupTargets', newTargets);
        }
      },
    );
  }

  /// 滑块列表项组件
  Widget sliderListTile({
    required String title,
    String? subtitle,
    required double value,
    required double min,
    required double max,
    int? divisions,
    required void Function(double) onChanged,
  }) {
    return ListTile(
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: SizedBox(
        width: 150,
        child: Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          onChanged: onChanged,
        ),
      ),
    );
  }

  /// 构建性能监控选项
  Widget _buildPerformanceMonitorOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('磁盘速度告警阈值:'),
        const SizedBox(height: 8),
        sliderListTile(
            title: '磁盘读取速度低阈值',
            subtitle: '${_config.performanceConfig.diskReadSpeedLowThreshold} KB/s',
           value: _config.performanceConfig.diskReadSpeedLowThreshold.toDouble(),
           min: 100,
           max: 5000,
           divisions: 49,
           onChanged: (value) {
             final newPerformanceConfig = _config.performanceConfig.copyWith(
               diskReadSpeedLowThreshold: value.toInt(),
             );
            _handleSettingChange('performanceConfig', newPerformanceConfig);
          },
        ),
        sliderListTile(
            title: '磁盘写入速度低阈值',
            subtitle: '${_config.performanceConfig.diskWriteSpeedLowThreshold} KB/s',
           value: _config.performanceConfig.diskWriteSpeedLowThreshold.toDouble(),
           min: 100,
           max: 5000,
           divisions: 49,
           onChanged: (value) {
             final newPerformanceConfig = _config.performanceConfig.copyWith(
               diskWriteSpeedLowThreshold: value.toInt(),
             );
            _handleSettingChange('performanceConfig', newPerformanceConfig);
          },
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  /// 构建安全删除选项
  Widget _buildSecureDeletionOptions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          title: const Text('启用安全删除'),
          subtitle: const Text('使用多次覆盖确保数据不可恢复'),
          value: _config.secureDeletionEnabled,
          onChanged: (value) {
            _handleSettingChange('secureDeletionEnabled', value);
          },
        ),
        if (_config.secureDeletionEnabled)
          DropdownButtonFormField<int>(
            value: _config.secureDeletionPasses,
            decoration: const InputDecoration(
              labelText: '覆盖次数',
              helperText: '数据安全删除的覆盖次数',
            ),
            items: [1, 3, 7, 35].map((passes) {
              return DropdownMenuItem<int>(
                value: passes,
                child: Text('$passes 次'),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                _handleSettingChange('secureDeletionPasses', value);
              }
            },
          ),
      ],
    );
  }

  /// 构建内存优化开关
  Widget _buildMemoryOptimizationToggle() {
    return SwitchListTile(
      title: const Text('启用内存优化'),
      subtitle: const Text('定期清理系统内存'),
      value: _config.memoryOptimizationEnabled,
      onChanged: (value) {
        _handleSettingChange('memoryOptimizationEnabled', value);
      },
    );
  }

  /// 构建启动项优化开关
  Widget _buildStartupOptimizationToggle() {
    return SwitchListTile(
      title: const Text('启用启动项优化'),
      subtitle: const Text('管理Windows启动项'),
      value: _config.startupOptimizationEnabled,
      onChanged: (value) {
        _handleSettingChange('startupOptimizationEnabled', value);
      },
    );
  }

  /// 构建系统服务优化开关
  Widget _buildServicesOptimizationToggle() {
    return SwitchListTile(
      title: const Text('启用系统服务优化'),
      subtitle: const Text('优化Windows系统服务'),
      value: _config.servicesOptimizationEnabled,
      onChanged: (value) {
        _handleSettingChange('servicesOptimizationEnabled', value);
      },
    );
  }

  /// 构建磁盘清理开关
  Widget _buildDiskCleanupToggle() {
    return SwitchListTile(
      title: const Text('启用磁盘清理'),
      subtitle: const Text('清理临时文件和缓存'),
      value: _config.diskCleanupEnabled,
      onChanged: (value) {
        _handleSettingChange('diskCleanupEnabled', value);
      },
    );
  }

  /// 构建网络优化开关
  Widget _buildNetworkOptimizationToggle() {
    return SwitchListTile(
      title: const Text('启用网络优化'),
      subtitle: const Text('优化网络设置'),
      value: _config.networkOptimizationEnabled,
      onChanged: (value) {
        _handleSettingChange('networkOptimizationEnabled', value);
      },
    );
  }

  /// 构建系统设置部分
  Widget _buildSystemSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '系统',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildSystemInfoCard(),
          ],
        ),
      ),
    );
  }

  /// 构建日志设置部分
  Widget _buildLogsSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '日志设置',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildLogLevelSelector(),
            _buildLogSizeSelector(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    _clearLogs();
                  },
                  child: const Text('清除日志'),
                ),
                TextButton(
                  onPressed: () {
                    _openLogsFolder();
                  },
                  child: const Text('打开日志文件夹'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 构建日志级别选择器
  Widget _buildLogLevelSelector() {
    return DropdownButtonFormField<String>(
      value: _config.logLevel.toString().split('.').last,
      decoration: const InputDecoration(
        labelText: '日志级别',
        helperText: '设置日志记录的详细程度',
      ),
      items: _logLevelOptions.entries.map((entry) {
        return DropdownMenuItem<String>(
          value: entry.key,
          child: Text(entry.value),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          _handleSettingChange('logLevel', value);
          // 更新LogManager的日志级别
          log.LogManager.setLogLevelFromString(value);
          _showSnackBar('日志级别已更改');
        }
      },
    );
  }

  /// 可用的日志级别选项
  final Map<String, String> _logLevelOptions = {
    'error': '仅错误',
    'warning': '警告和错误',
    'info': '信息、警告和错误',
    'debug': '调试、信息、警告和错误',
    'verbose': '详细记录所有信息',
  };

  /// 构建日志大小选择器
  Widget _buildLogSizeSelector() {
    return DropdownButtonFormField<int>(
      value: _config.maxLogSizeMB,
      decoration: const InputDecoration(
        labelText: '最大日志大小',
        helperText: '单个日志文件的最大大小（MB）',
      ),
      items: [5, 10, 20, 50, 100].map((size) {
        return DropdownMenuItem<int>(
          value: size,
          child: Text('$size MB'),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          _handleSettingChange('maxLogSizeMB', value);
          _showSnackBar('最大日志大小已更改');
        }
      },
    );
  }

  /// 清除日志
  void _clearLogs() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清除日志'),
        content: const Text('确定要清除所有日志文件吗？此操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () {
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await log.LogManager.clearLogs();
                _showSnackBar('日志已清除');
              } catch (e) {
                _showSnackBar('清除日志失败: $e');
              }
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('清除'),
          ),
        ],
      ),
    );
  }

  /// 打开日志文件夹
  void _openLogsFolder() {
    try {
      // 在Windows上打开日志文件夹
      String logFolderPath = log.LogManager.getLogFolderPath();
      if (!kIsWeb) {
        if (io.Directory(logFolderPath).existsSync()) {
          io.Process.start('explorer.exe', [logFolderPath]);
          log.LogManager.logInfo('已打开日志文件夹', 'SettingsScreen');
        } else {
          _showSnackBar('日志文件夹不存在');
        }
      } else {
        log.LogManager.logWarning('Web平台不支持打开文件夹', 'SettingsScreen');
        _showSnackBar('Web平台不支持此操作');
      }
    } catch (e) {
      log.LogManager.logError('打开日志文件夹失败: $e', 'SettingsScreen');
      _showSnackBar('无法打开日志文件夹');
    }
  }

  /// 构建关于部分
  Widget _buildAboutSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '关于',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text('SysMaster Pro'),
            const Text('版本: 1.0.0'),
            const SizedBox(height: 8),
            const Text('专为Windows系统优化设计的系统管理工具'),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                _showAboutDialog();
              },
              child: const Text('查看详情'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                _resetSettings();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              child: const Text('重置所有设置'),
            ),
          ],
        ),
      ),
    );
  }

  /// 构建语言选择器
  Widget _buildLanguageSelector() {
    return DropdownButtonFormField<String>(
      value: _config.language,
      decoration: const InputDecoration(
        labelText: '语言',
        helperText: '应用界面语言',
      ),
      items: _availableLanguages.entries.map((entry) {
        return DropdownMenuItem<String>(
          value: entry.key,
          child: Text(entry.value),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          _handleSettingChange('language', value);
          _showSnackBar('语言设置已更改，应用将在重启后生效');
        }
      },
    );
  }

  /// 可用语言列表
  final Map<String, String> _availableLanguages = {
    'zh_CN': '简体中文',
    'en_US': 'English (US)',
    // 可以添加更多语言
  };

  /// 构建主题选择器
  Widget _buildThemeSelector() {
    return ListTile(
      title: const Text('主题'),
      subtitle: Text(_getThemeDisplayName(_config.themeMode)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        _showThemeSelectionDialog();
      },
    );
  }

  /// 获取主题显示名称
  String _getThemeDisplayName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return '跟随系统';
      case ThemeMode.light:
        return '浅色';
      case ThemeMode.dark:
        return '深色';
    }
    // 理论上不会执行到这里，因为已经涵盖了所有可能的ThemeMode值
  }

  /// 显示主题选择对话框
  void _showThemeSelectionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('选择主题'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('跟随系统'),
              trailing: _config.themeMode == ThemeMode.system
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                _handleSettingChange('themeMode', ThemeMode.system);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('浅色'),
              trailing: _config.themeMode == ThemeMode.light
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                _handleSettingChange('themeMode', ThemeMode.light);
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('深色'),
              trailing: _config.themeMode == ThemeMode.dark
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                _handleSettingChange('themeMode', ThemeMode.dark);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 构建刷新频率选择器
  Widget _buildRefreshRateSelector() {
    return DropdownButtonFormField<int>(
      value: _config.refreshRate,
      decoration: const InputDecoration(
        labelText: '数据刷新频率',
        helperText: '实时性能数据的刷新速度',
      ),
      items: _refreshRateOptions.map((option) {
        return DropdownMenuItem<int>(
          value: option,
          child: Text('$option秒'),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          _handleSettingChange('refreshRate', value);
          _showSnackBar('刷新频率已更改');
        }
      },
    );
  }

  /// 可用的刷新频率选项（秒）
  final List<int> _refreshRateOptions = [1, 2, 3, 5, 10, 15];

  /// 构建开机自启动开关
  Widget _buildAutoStartToggle() {
    return SwitchListTile(
      title: const Text('开机自启动'),
      subtitle: const Text('Windows启动时自动运行程序'),
      value: _config.autoStart,
      onChanged: (value) {
        _handleSettingChange('autoStart', value);
      },
    );
  }

  /// 构建显示通知开关
  Widget _buildShowNotificationsToggle() {
    return SwitchListTile(
      title: const Text('显示通知'),
      subtitle: const Text('允许程序显示系统通知'),
      value: _config.showNotifications,
      onChanged: (value) {
        _handleSettingChange('showNotifications', value);
      },
    );
  }

  /// 构建最小化到托盘开关
  Widget _buildMinimizeToTrayToggle() {
    return SwitchListTile(
      title: const Text('最小化到托盘'),
      subtitle: const Text('关闭窗口时最小化到系统托盘'),
      value: _config.minimizeToTray,
      onChanged: (value) {
        _handleSettingChange('minimizeToTray', value);
      },
    );
  }

  /// 构建显示系统托盘开关
  Widget _buildShowSystemTrayToggle() {
    return SwitchListTile(
      title: const Text('显示系统托盘'),
      subtitle: const Text('在任务栏显示程序图标'),
      value: _config.showSystemTray,
      onChanged: (value) {
        _handleSettingChange('showSystemTray', value);
      },
    );
  }

  /// 构建检查更新开关
  Widget _buildCheckUpdatesToggle() {
    return SwitchListTile(
      title: const Text('自动检查更新'),
      subtitle: const Text('定期检查程序更新'),
      value: _config.checkUpdates,
      onChanged: (value) {
        _handleSettingChange('checkUpdates', value);
      },
    );
  }

  /// 构建系统信息卡片
  Widget _buildSystemInfoCard() {
    return FutureBuilder<Map<String, String>>(
      future: SystemMonitorUtil.getSystemInfo(),
      builder: (context, snapshot) {
        // 默认显示加载状态
        if (!snapshot.hasData) {
          return Card(
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Windows系统信息',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  _buildSystemInfoRow('操作系统:', '加载中...'),
                  _buildSystemInfoRow('系统版本:', '加载中...'),
                  _buildSystemInfoRow('处理器:', '加载中...'),
                  _buildSystemInfoRow('内存:', '加载中...'),
                ],
              ),
            ),
          );
        }

        final systemInfo = snapshot.data!;

        return Card(
          elevation: 1,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('系统信息',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _buildSystemInfoRow('操作系统:', systemInfo['os'] ?? '未知'),
                _buildSystemInfoRow('系统版本:', systemInfo['version'] ?? '未知'),
                _buildSystemInfoRow('处理器:', systemInfo['processor'] ?? '未知'),
                _buildSystemInfoRow('内存:', systemInfo['memory'] ?? '未知'),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        _openSystemInfo();
                      },
                      child: const Text('打开详细系统信息'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// 构建系统信息行
  Widget _buildSystemInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  /// 打开系统信息
  void _openSystemInfo() {
    try {
      // 在Windows上打开系统信息
      if (!kIsWeb && io.Platform.isWindows) {
        io.Process.start('msinfo32.exe', []);
        log.LogManager.logInfo('已打开系统信息面板', 'SettingsScreen');
      } else {
        log.LogManager.logWarning('Web平台不支持运行系统工具', 'SettingsScreen');
        _showSnackBar('Web平台不支持此操作');
      }
    } catch (e) {
      log.LogManager.logError('打开系统信息失败: $e', 'SettingsScreen');
      _showSnackBar('无法打开系统信息面板');
    }
  }





  /// 显示关于对话框
  void _showAboutDialog() {
    showDialog(
      context: context,
      builder: (context) => AboutDialog(
        applicationName: 'SysMaster Pro',
        applicationVersion: '1.0.0',
        applicationIcon: const Icon(Icons.supervised_user_circle, size: 48),
        applicationLegalese: '© 2025 SutChan. All rights reserved.',
        children: const [
          SizedBox(height: 12),
          Text('专为Windows系统优化设计的系统管理工具'),
          Text('使用Flutter框架开发'),
        ],
      ),
    );
  }
}
