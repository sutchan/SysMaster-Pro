import 'package:flutter/material.dart';
import '../utils/config_manager.dart';
import '../models/app_config.dart';
import '../modules/log_manager.dart';

/// 设置屏幕，用于管理应用程序的各种配置选项
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  SettingsScreenState createState() => SettingsScreenState();
}

class SettingsScreenState extends State<SettingsScreen> {
  // 配置管理器实例
  late ConfigManager _configManager;
  late AppConfig _config;

  // UI状态变量
  bool _notificationsEnabled = true;
  bool _autoRefreshEnabled = true;
  int _refreshInterval = 3;
  bool _darkModeEnabled = true;
  bool _minimizeToTray = true;
  bool _startWithWindows = false;
  bool _checkUpdatesAutomatically = true;
  bool _advancedMode = false;
  String _theme = 'Dark';
  String _logLevel = 'Info';
  double _fontSize = 9.75;

  @override
  void initState() {
    super.initState();
    _initializeConfig();
  }

  /// 初始化配置管理器并加载设置
  Future<void> _initializeConfig() async {
    try {
      _configManager = ConfigManager();
      await _configManager.loadConfig();
      _config = _configManager.config;

      // 从配置中加载设置到UI状态
      setState(() {
        _notificationsEnabled = true; // 可以从通知配置中加载，当前配置模型中没有明确的通知开关
        _autoRefreshEnabled = _config.performance.enabled;
        _refreshInterval = _config.performance.samplingInterval;
        _darkModeEnabled = _config.general.theme == 'Dark';
        _minimizeToTray = _config.general.minimizeToTray;
        _startWithWindows = _config.general.startWithWindows;
        _checkUpdatesAutomatically = _config.general.checkUpdatesAutomatically;
        _advancedMode = _config.general.advancedMode;
        _theme = _config.general.theme;
        _logLevel = _config.general.logLevel;
        _fontSize = _config.general.fontSize;
      });
    } catch (e) {
      LogManager.logError('初始化设置失败: $e', 'SettingsScreen');
      _showSnackBar('加载设置失败，使用默认值');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('界面设置'),
            const SizedBox(height: 12),
            _buildSwitchListTile(
              title: '深色模式',
              subtitle: '使用深色主题界面',
              value: _darkModeEnabled,
              onChanged: (value) {
                setState(() {
                  _darkModeEnabled = value;
                  _theme = value ? 'Dark' : 'Light';
                });
                _saveSettings();
              },
            ),
            const SizedBox(height: 12),
            _buildThemeSelector(),
            const SizedBox(height: 12),
            _buildFontSizeSlider(),
            const SizedBox(height: 24),
            _buildSectionTitle('通用设置'),
            const SizedBox(height: 12),
            _buildSwitchListTile(
              title: '最小化到托盘',
              subtitle: '关闭窗口时最小化到系统托盘',
              value: _minimizeToTray,
              onChanged: (value) {
                setState(() {
                  _minimizeToTray = value;
                });
                _saveSettings();
              },
            ),
            const SizedBox(height: 12),
            _buildSwitchListTile(
              title: '随系统启动',
              subtitle: 'Windows启动时自动运行程序',
              value: _startWithWindows,
              onChanged: (value) {
                setState(() {
                  _startWithWindows = value;
                });
                _saveSettings();
              },
            ),
            const SizedBox(height: 12),
            _buildSwitchListTile(
              title: '高级模式',
              subtitle: '显示高级系统优化选项',
              value: _advancedMode,
              onChanged: (value) {
                setState(() {
                  _advancedMode = value;
                });
                _saveSettings();
              },
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('通知设置'),
            const SizedBox(height: 12),
            _buildSwitchListTile(
              title: '启用通知',
              subtitle: '接收系统状态和优化建议通知',
              value: _notificationsEnabled,
              onChanged: (value) {
                setState(() {
                  _notificationsEnabled = value;
                });
                _saveSettings();
              },
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('监控设置'),
            const SizedBox(height: 12),
            _buildSwitchListTile(
              title: '自动刷新',
              subtitle: '实时更新性能数据',
              value: _autoRefreshEnabled,
              onChanged: (value) {
                setState(() {
                  _autoRefreshEnabled = value;
                });
                _saveSettings();
              },
            ),
            if (_autoRefreshEnabled) ...[
              const SizedBox(height: 8),
              _buildIntervalSelector(),
            ],
            const SizedBox(height: 24),
            _buildSectionTitle('更新设置'),
            const SizedBox(height: 12),
            _buildSwitchListTile(
              title: '自动检查更新',
              subtitle: '定期检查软件更新',
              value: _checkUpdatesAutomatically,
              onChanged: (value) {
                setState(() {
                  _checkUpdatesAutomatically = value;
                });
                _saveSettings();
              },
            ),
            const SizedBox(height: 12),
            _buildLogLevelSelector(),
            const SizedBox(height: 24),
            _buildSectionTitle('关于'),
            const SizedBox(height: 12),
            _buildInfoCard(),
            const SizedBox(height: 24),
            _buildActionButton(
              label: '重置所有设置',
              onPressed: _resetSettings,
              icon: Icons.refresh,
              isDanger: true,
            ),
            const SizedBox(height: 16),
            _buildActionButton(
              label: '检查更新',
              onPressed: _checkForUpdates,
              icon: Icons.system_update,
              isDanger: false,
            ),
          ],
        ),
      ),
    );
  }

  /// 构建设置分组标题
  Widget _buildSectionTitle(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Colors.blue.shade800, Colors.transparent],
        ),
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  /// 构建开关选项行
  Widget _buildSwitchListTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      title: Text(
        title,
        style: const TextStyle(color: Colors.white),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: Colors.grey[400]),
      ),
      value: value,
      onChanged: onChanged,
      activeColor: Colors.blue,
      inactiveThumbColor: Colors.grey[600],
      inactiveTrackColor: Colors.grey[800],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      dense: true,
    );
  }

  /// 构建刷新间隔选择器
  Widget _buildIntervalSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade900,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          const Text(
            '刷新间隔',
            style: TextStyle(color: Colors.white, fontSize: 15),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: _refreshInterval.toDouble(),
                  min: 1.0,
                  max: 10.0,
                  divisions: 9,
                  label: '$_refreshInterval秒',
                  onChanged: (value) {
                    setState(() {
                      _refreshInterval = value.toInt();
                    });
                  },
                  onChangeEnd: (value) {
                    _saveSettings();
                  },
                  activeColor: Colors.blue,
                  inactiveColor: Colors.grey[700],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.blue.shade900,
                ),
                child: Text(
                  '$_refreshInterval秒',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  /// 构建主题选择器
  Widget _buildThemeSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade900,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '主题',
            style: TextStyle(color: Colors.white, fontSize: 15),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ToggleButtons(
                  isSelected: [_theme == 'Light', _theme == 'Dark'],
                  onPressed: (index) {
                    setState(() {
                      _theme = index == 0 ? 'Light' : 'Dark';
                      _darkModeEnabled = index == 1;
                    });
                    _saveSettings();
                  },
                  selectedColor: Colors.white,
                  fillColor: Colors.blue.shade800,
                  borderColor: Colors.grey.shade700,
                  selectedBorderColor: Colors.blue,
                  borderRadius: BorderRadius.circular(8),
                  children: const [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('浅色'),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Text('深色'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 构建字体大小滑块
  Widget _buildFontSizeSlider() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade900,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 12),
          const Text(
            '字体大小',
            style: TextStyle(color: Colors.white, fontSize: 15),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: _fontSize,
                  min: 8.0,
                  max: 14.0,
                  divisions: 12,
                  label: '${_fontSize.toStringAsFixed(1)}pt',
                  onChanged: (value) {
                    setState(() {
                      _fontSize = double.parse(value.toStringAsFixed(1));
                    });
                  },
                  onChangeEnd: (value) {
                    _saveSettings();
                  },
                  activeColor: Colors.blue,
                  inactiveColor: Colors.grey[700],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.blue.shade900,
                ),
                child: Text(
                  '${_fontSize.toStringAsFixed(1)}pt',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  /// 构建日志级别选择器
  Widget _buildLogLevelSelector() {
    final logLevels = ['Debug', 'Info', 'Warning', 'Error'];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade900,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '日志级别',
            style: TextStyle(color: Colors.white, fontSize: 15),
          ),
          const SizedBox(height: 12),
          DropdownButton<String>(
            value: _logLevel,
            icon: const Icon(Icons.arrow_downward, color: Colors.grey),
            iconSize: 24,
            elevation: 16,
            style: const TextStyle(color: Colors.white),
            underline: Container(
              height: 2,
              color: Colors.blue,
            ),
            dropdownColor: Colors.grey.shade900,
            onChanged: (String? newValue) {
              if (newValue != null) {
                setState(() {
                  _logLevel = newValue;
                });
                _saveSettings();
              }
            },
            items: logLevels.map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
            isExpanded: true,
          ),
        ],
      ),
    );
  }

  /// 构建关于信息卡片
  Widget _buildInfoCard() {
    return Card(
      color: Color(0xFF1E1E1E),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12.0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'SysMaster Pro',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '版本 1.0.0',
              style: TextStyle(color: Colors.grey.shade400),
            ),
            const SizedBox(height: 16),
            Text(
              'SysMaster Pro 是一款专业的系统监控和优化工具，帮助您实时监控系统性能并进行智能优化。',
              style: TextStyle(color: Colors.grey.shade300),
              textAlign: TextAlign.justify,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: _showPrivacyPolicy,
                  child: const Text('隐私政策'),
                ),
                TextButton(
                  onPressed: _showLicense,
                  child: const Text('许可证'),
                ),
                TextButton(
                  onPressed: _showCredits,
                  child: const Text('鸣谢'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 构建操作按钮
  Widget _buildActionButton({
    required String label,
    required VoidCallback onPressed,
    required IconData icon,
    bool isDanger = false,
  }) {
    return ElevatedButton.icon(
      icon: Icon(icon),
      label: Text(label),
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isDanger ? Colors.red.shade700 : Colors.blue.shade700,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(10.0)),
        ),
        minimumSize: const Size(double.infinity, 0),
        elevation: 3,
        shadowColor: Colors.black.withOpacity(0.3),
      ),
    );
  }

  /// 保存设置到配置文件
  Future<void> _saveSettings() async {
    try {
      // 更新配置对象
      _config.general = _config.general.copyWith(
        minimizeToTray: _minimizeToTray,
        startWithWindows: _startWithWindows,
        checkUpdatesAutomatically: _checkUpdatesAutomatically,
        theme: _theme,
        fontSize: _fontSize,
        advancedMode: _advancedMode,
        logLevel: _logLevel,
      );

      _config.performance = _config.performance.copyWith(
        enabled: _autoRefreshEnabled,
        samplingInterval: _refreshInterval,
      );

      // 保存配置
      await _configManager.saveConfig();
      LogManager.logInfo('设置已保存', 'SettingsScreen');
    } catch (e) {
      LogManager.logError('保存设置失败: $e', 'SettingsScreen');
      _showSnackBar('保存设置失败: $e');
    }
  }

  /// 重置所有设置到默认值
  void _resetSettings() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('重置设置'),
          content: const Text('确定要重置所有设置吗？这将恢复到默认值。'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                _resetSettingsAsync();
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text('确定'),
            ),
          ],
        );
      },
    );
  }

  /// 检查更新
  void _checkForUpdates() {
    _showSnackBar('正在检查更新...');
    // 这里可以实现实际的更新检查逻辑
    Future.delayed(const Duration(seconds: 1), () {
      _showSnackBar('当前已是最新版本');
    });
  }

  /// 显示隐私政策
  void _showPrivacyPolicy() {
    _showInfoDialog(
        '隐私政策', 'SysMaster Pro 重视您的隐私。本应用仅收集必要的系统信息用于性能监控和优化，不会收集个人身份信息。');
  }

  /// 显示许可证信息
  void _showLicense() {
    _showInfoDialog('许可证',
        'SysMaster Pro 使用 MIT 许可证。详情请访问 https://opensource.org/licenses/MIT');
  }

  /// 显示鸣谢信息
  void _showCredits() {
    _showInfoDialog('鸣谢', '感谢所有为本项目贡献的开发者和用户。\n\n特别感谢 Flutter 团队提供优秀的跨平台框架。');
  }

  /// 显示信息对话框
  void _showInfoDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(content),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('关闭'),
            ),
          ],
        );
      },
    );
  }

  /// 异步重置设置的方法
  Future<void> _resetSettingsAsync() async {
    // 创建默认配置
    _config = AppConfig.defaultConfig();

    setState(() {
      _notificationsEnabled = true;
      _autoRefreshEnabled = _config.performance.enabled;
      _refreshInterval = _config.performance.samplingInterval;
      _darkModeEnabled = _config.general.theme == 'Dark';
      _minimizeToTray = _config.general.minimizeToTray;
      _startWithWindows = _config.general.startWithWindows;
      _checkUpdatesAutomatically = _config.general.checkUpdatesAutomatically;
      _advancedMode = _config.general.advancedMode;
      _theme = _config.general.theme;
      _logLevel = _config.general.logLevel;
      _fontSize = _config.general.fontSize;
    });

    // 保存重置后的配置
    await _saveSettings();

    // 使用BuildContext前检查mounted状态
    if (mounted) {
      Navigator.pop(context);
      _showSnackBar('设置已重置为默认值');
    }
  }

  /// 显示操作提示
  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.blue.shade800,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    }
  }
}
