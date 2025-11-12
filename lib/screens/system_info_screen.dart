// 绯荤粺淇℃伅灞忓箷锛屽睍绀虹郴缁熶笌纭欢淇℃伅
import 'package:flutter/material.dart';
import '../modules/system_info_monitor.dart';

/// 绯荤粺淇℃伅灞忓箷缁勪欢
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

  /// 鍒濆鍖栨椂鍔犺浇绯荤粺涓庣‖浠朵俊鎭?  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  /// 鍒锋柊骞跺姞杞界郴缁熶笌纭欢淇℃伅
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
      // 绠€鍗曢敊璇彁绀?      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('鍔犺浇绯荤粺淇℃伅澶辫触: $e')),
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

  /// 鏋勫缓淇℃伅鍗＄墖
  Widget _buildInfoCard(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  /// 鏋勫缓閿€艰
  Widget _buildKV(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }

  /// 鏋勫缓椤甸潰
  @override
  Widget build(BuildContext context) {
    final sys = _systemInfo ?? {};
    final hw = _hardwareInfo ?? {};

    return Scaffold(
      appBar: AppBar(title: const Text('绯荤粺淇℃伅')),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: ListView(
          children: [
            if (_loading)
              const LinearProgressIndicator(minHeight: 2),
            _buildInfoCard('绯荤粺', [
              _buildKV('鎿嶄綔绯荤粺', (sys['osName'] ?? '鏈煡').toString()),
              _buildKV('鐗堟湰', (sys['osVersion'] ?? '鏈煡').toString()),
              _buildKV('鏋舵瀯', (sys['architecture'] ?? '鏈煡').toString()),
              _buildKV('杩愯鏃堕棿(绉?', (sys['systemUptime'] ?? 0).toString()),
              _buildKV('涓绘満鍚?, (sys['hostname'] ?? '鏈煡').toString()),
              _buildKV('娴忚鍣?, (sys['browserInfo'] ?? '').toString()),
            ]),
            _buildInfoCard('纭欢', [
              _buildKV('CPU 鍨嬪彿', (hw['cpuModel'] ?? '鏈煡').toString()),
              _buildKV('CPU 鏍稿績鏁?, (hw['cpuCores'] ?? 0).toString()),
              _buildKV('鍐呭瓨鎬婚噺(MB)', (hw['totalMemory'] ?? 0).toString()),
              _buildKV('鍙敤鍐呭瓨(MB)', (hw['availableMemory'] ?? 0).toString()),
            ]),
            _buildInfoCard('纾佺洏', [
              ...(((hw['disks'] ?? []) as List)
                  .cast<Map<String, dynamic>>()
                  .map((d) => _buildKV(
                        (d['mountPoint'] ?? d['name'] ?? '纾佺洏').toString(),
                        '鎬?${d['totalSpace'] ?? 0} MB 路 浣?${d['freeSpace'] ?? 0} MB',
                      ))
                  .toList()),
            ]),
            _buildInfoCard('缃戠粶', [
              ...(((hw['networkInterfaces'] ?? []) as List)
                  .cast<Map<String, dynamic>>()
                  .map((n) => _buildKV(
                        (n['name'] ?? '缃戝崱').toString(),
                        'MAC ${n['macAddress'] ?? 'Unknown'}',
                      ))
                  .toList()),
            ]),
            _buildInfoCard('鏄惧崱/涓绘澘', [
              _buildKV('GPU', (hw['gpuInfo'] ?? '鏈煡').toString()),
              _buildKV('涓绘澘', (hw['motherboard'] ?? '鏈煡').toString()),
            ]),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}


