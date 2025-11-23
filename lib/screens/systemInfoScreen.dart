/// 文件名: systemInfoScreen.dart
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 系统信息界面，显示操作系统、硬件、磁盘、网络和主板/显卡等系统详细信息

// 系统信息页面，显示系统与设备信息
import 'package:flutter/material.dart';
import '../modules/systemInfoMonitor.dart';

/// System information screen component
class SystemInfoScreen extends StatefulWidget {
  const SystemInfoScreen({super.key});

  @override
  State<SystemInfoScreen> createState() => _SystemInfoScreenState();
}

class _SystemInfoScreenState extends State<SystemInfoScreen> {
  final SystemInfoMonitor _monitor = SystemInfoMonitor();
  Map<String, dynamic>? _systemInfo;
  Map<String, dynamic>? _hardwareInfo;
  bool _loading = false;

  /// 初始化时加载系统与硬件信息
  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  /// 刷新并加载系统与设备信息
  Future<void> _refreshData() async {
    setState(() {
      _loading = true;
    });
    try {
      final sys = await _monitor.getSystemInfo();
      final hw = await _monitor.getHardwareInfo();
      setState(() {
        _systemInfo = sys.toMap();
        _hardwareInfo = hw.toMap();
      });
    } catch (e) {
      // 简单错误提示
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('加载系统信息失败: $e')
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  /// 构建信息卡片
  Widget _buildInfoCard(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.bold
              )
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  /// 构建键值行
  Widget _buildKV(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            value, 
            style: const TextStyle(color: Colors.black54)
          ),
        ],
      ),
    );
  }

  /// 构建页面
  @override
  Widget build(BuildContext context) {
    final sys = _systemInfo ?? {};
    final hw = _hardwareInfo ?? {};

    return Scaffold(
      appBar: AppBar(title: const Text('系统信息')),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: ListView(
          children: [
            if (_loading) const LinearProgressIndicator(minHeight: 2),
            _buildInfoCard('系统', [
              _buildKV(
                '操作系统', 
                (sys['osName'] ?? '未知').toString()
              ),
              _buildKV(
                '版本', 
                (sys['osVersion'] ?? '未知').toString()
              ),
              _buildKV(
                '架构', 
                (sys['architecture'] ?? '未知').toString()
              ),
              _buildKV(
                '运行时间(秒)', 
                (sys['systemUptime'] ?? 0).toString()
              ),
              _buildKV(
                '主机名', 
                (sys['hostname'] ?? '未知').toString()
              ),
              _buildKV(
                '浏览器', 
                (sys['browserInfo'] ?? '').toString()
              ),
            ]),
            _buildInfoCard('硬件', [
              _buildKV(
                'CPU 型号', 
                (hw['cpuModel'] ?? '未知').toString()
              ),
              _buildKV(
                'CPU 核心数', 
                (hw['cpuCores'] ?? 0).toString()
              ),
              _buildKV(
                '内存总量(MB)', 
                (hw['totalMemory'] ?? 0).toString()
              ),
              _buildKV(
                '可用内存(MB)', 
                (hw['availableMemory'] ?? 0).toString()
              ),
            ]),
            _buildInfoCard('磁盘', [
              ...(((hw['disks'] ?? []) as List)
                  .cast<Map<String, dynamic>>()
                  .map((d) => _buildKV(
                        (d['mountPoint'] ?? d['name'] ?? '磁盘').toString(),
                        '总 ${d['totalSpace'] ?? 0} MB / '
                        '可用 ${d['freeSpace'] ?? 0} MB',
                      ))
                  .toList()),
            ]),
            _buildInfoCard('网络', [
              ...(((hw['networkInterfaces'] ?? []) as List)
                  .cast<Map<String, dynamic>>()
                  .map((n) => _buildKV(
                        (n['name'] ?? '网卡').toString(),
                        'MAC ${n['macAddress'] ?? 'Unknown'}',
                      ))
                  .toList()),
            ]),
            _buildInfoCard('显卡/主板', [
              _buildKV(
                'GPU', 
                (hw['gpuInfo'] ?? '未知').toString()
              ),
              _buildKV(
                '主板', 
                (hw['motherboard'] ?? '未知').toString()
              ),
            ]),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
