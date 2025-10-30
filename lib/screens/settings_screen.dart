import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  SettingsScreenState createState() => SettingsScreenState();
}

class SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _autoRefreshEnabled = true;
  int _refreshInterval = 3;
  bool _darkModeEnabled = true;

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
              },
            ),
            const SizedBox(height: 20),
            _buildSectionTitle('更新设置'),
            const SizedBox(height: 12),
            _buildSwitchListTile(
              title: '自动刷新',
              subtitle: '实时更新性能数据',
              value: _autoRefreshEnabled,
              onChanged: (value) {
                setState(() {
                  _autoRefreshEnabled = value;
                });
              },
            ),
            if (_autoRefreshEnabled) ...[
              const SizedBox(height: 8),
              _buildIntervalSelector(),
            ],
            const SizedBox(height: 20),
            _buildSectionTitle('显示设置'),
            const SizedBox(height: 12),
            _buildSwitchListTile(
              title: '深色模式',
              subtitle: '使用深色主题',
              value: _darkModeEnabled,
              onChanged: (value) {
                setState(() {
                  _darkModeEnabled = value;
                  // 这里可以添加主题切换逻辑
                });
              },
            ),
            const SizedBox(height: 20),
            _buildSectionTitle('关于'),
            const SizedBox(height: 12),
            _buildInfoCard(),
            const SizedBox(height: 20),
            _buildActionButton(
              label: '重置所有设置',
              onPressed: _resetSettings,
              icon: Icons.refresh,
              isDanger: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }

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
    );
  }

  Widget _buildIntervalSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '刷新间隔',
            style: TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 8),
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
                  activeColor: Colors.blue,
                  inactiveColor: Colors.grey[700],
                ),
              ),
              Text(
                '$_refreshInterval秒',
                style: TextStyle(color: Colors.grey[300]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      color: Color(0xFF1E1E1E),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12.0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'SysMaster Pro',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '版本 1.0.0',
              style: TextStyle(color: Colors.grey.shade400),
            ),
            const SizedBox(height: 12),
            Text(
              'SysMaster Pro 是一款专业的系统监控和优化工具，帮助您实时监控系统性能并进行智能优化。',
              style: TextStyle(color: Colors.grey.shade300),
              textAlign: TextAlign.justify,
            )
          ],
        ),
      ),
    );
  }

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
          backgroundColor: isDanger ? Colors.red : Colors.blue,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(8.0)),
          ),
          minimumSize: const Size(double.infinity, 0),
        ));
  }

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
                setState(() {
                  _notificationsEnabled = true;
                  _autoRefreshEnabled = true;
                  _refreshInterval = 3;
                  _darkModeEnabled = true;
                });
                Navigator.pop(context);
                // 这里可以添加保存设置的逻辑
                _showSnackBar('设置已重置');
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

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
