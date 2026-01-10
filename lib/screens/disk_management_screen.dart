// 鏂囦欢 disk_management_screen.dart
// 鐗堟湰: 1.0.12
// 鏇存柊鏃ユ湡: 2026-01-10 13:00
// 浣滆€? Sut
// 鎻忚堪: 纾佺洏绠＄悊灞忓箷缁勪欢锛岀敤浜庢樉绀虹鐩樹娇鐢ㄧ姸鎬佸拰鎻愪緵纾佺洏绠＄悊鍔熻兘

import 'dart:math';
import 'package:flutter/material.dart';
import '../modules/disk_space_analyzer.dart';
import '../models/disk_info.dart';
import 'package:fl_chart/fl_chart.dart';

/// 纾佺洏绠＄悊灞忓箷
class DiskManagementScreen extends StatefulWidget {
  const DiskManagementScreen({Key? key}) : super(key: key);

  @override
  DiskManagementScreenState createState() => DiskManagementScreenState();
}

class DiskManagementScreenState extends State<DiskManagementScreen> {
  /// 纾佺洏绌洪棿鍒嗘瀽鍣ㄥ疄渚?
  final DiskSpaceAnalyzer _diskSpaceAnalyzer = DiskSpaceAnalyzer();

  /// 纾佺洏鍒楄〃
  List<DiskInfo>? _disks;

  /// 鏄惁姝ｅ湪鍔犺浇纾佺洏淇℃伅
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadDiskInfo();
  }

  /// 鍔犺浇纾佺洏淇℃伅
  Future<void> _loadDiskInfo() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final disks = await _diskSpaceAnalyzer.getDiskInfo();
      setState(() {
        _disks = disks;
      });
    } catch (e) {
      print('鍔犺浇纾佺洏淇℃伅澶辫触: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// 鏍煎紡鍖栧瓧鑺傚ぇ灏忎负浜虹敓鍙堝悜璇█鏍煎紡
  String _formatBytes(int bytes, {int decimals = 2}) {
    if (bytes == 0) return '0 B';
    const k = 1024;
    const sizes = ['B', 'KB', 'MB', 'GB', 'TB', 'PB', 'EB', 'ZB', 'YB'];
    final i = (log(bytes.abs().toDouble()) / log(k)).floor();
    return '${(bytes.abs() / pow(k, i).toDouble()).toStringAsFixed(decimals)} ${sizes[i]}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1E1E1E),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 鏍囬
            const Text(
              '纾佺洏绠＄悊',
              style: TextStyle(
                fontSize: 20.0,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16.0),

            // 纾佺洏浣跨敤姒傝
            _buildDetailCard(
              title: '纾佺洏浣跨敤姒傝',
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _disks != null && _disks!.isNotEmpty
                      ? Column(
                          children: [
                            // 纾佺洏浣跨敤鍥捐〃
                            _buildDiskUsageCharts(),
                            const SizedBox(height: 16.0),
                            // 纾佺洏鍒楄〃
                            _buildDiskList(),
                          ],
                        )
                      : const Center(
                          child: Text(
                          '鏈娴嬪埌纾佺洏',
                          style: TextStyle(color: Color(0xFFB0B0B0)),
                        )),
            ),
            const SizedBox(height: 16.0),

            // 纾佺洏绠＄悊鍔熻兘
            _buildDetailCard(
              title: '纾佺洏绠＄悊宸ュ叿',
              child: GridView.count(
                shrinkWrap: true,
                crossAxisCount: 2,
                crossAxisSpacing: 16.0,
                mainAxisSpacing: 16.0,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildToolCard(
                    title: '澶ф枃浠舵煡鎵?',
                    icon: Icons.file_download,
                    color: Colors.blue,
                    onTap: () {
                      // 澶ф枃浠舵煡鎵惧姛鑳?                      print('澶ф枃浠舵煡鎵?');
                    },
                  ),
                  _buildToolCard(
                    title: '閲嶅鏂囦欢妫€娴?',
                    icon: Icons.content_copy,
                    color: Colors.green,
                    onTap: () {
                      // 閲嶅鏂囦欢妫€娴嬪姛鑳?                      print('閲嶅鏂囦欢妫€娴?');
                    },
                  ),
                  _buildToolCard(
                    title: '鏂囦欢绫诲瀷鍒嗘瀽',
                    icon: Icons.category,
                    color: Colors.orange,
                    onTap: () {
                      // 鏂囦欢绫诲瀷鍒嗘瀽鍔熻兘
                      print('鏂囦欢绫诲瀷鍒嗘瀽');
                    },
                  ),
                  _buildToolCard(
                    title: '纾佺洏娓呯悊',
                    icon: Icons.cleaning_services,
                    color: Colors.purple,
                    onTap: () {
                      // 纾佺洏娓呯悊鍔熻兘
                      print('纾佺洏娓呯悊');
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 鏋勫缓纾佺洏浣跨敤鍥捐〃
  Widget _buildDiskUsageCharts() {
    if (_disks == null || _disks!.isEmpty) {
      return const SizedBox();
    }

    return SizedBox(
      height: 300,
      child: GridView.count(
        crossAxisCount: 2,
        crossAxisSpacing: 16.0,
        mainAxisSpacing: 16.0,
        physics: const NeverScrollableScrollPhysics(),
        children: _disks!.take(4).map((disk) {
          return _buildDiskUsageChart(disk);
        }).toList(),
      ),
    );
  }

  /// 鏋勫缓鍗曚釜纾佺洏浣跨敤鍥捐〃
  Widget _buildDiskUsageChart(DiskInfo disk) {
    final usedPercent = disk.usagePercent;
    final isHighUsage = usedPercent > 80;
    final isMediumUsage = usedPercent > 50 && usedPercent <= 80;

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: const Color(0xFF444444)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            disk.driveLetter,
            style: const TextStyle(
              fontSize: 20.0,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16.0),
          SizedBox(
            height: 120,
            width: 120,
            child: Stack(
              fit: StackFit.expand,
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 0,
                    centerSpaceRadius: 40,
                    sections: [
                      PieChartSectionData(
                        value: usedPercent,
                        color: isHighUsage
                            ? Colors.red
                            : isMediumUsage
                                ? Colors.orange
                                : Colors.green,
                        radius: 40,
                        showTitle: false,
                      ),
                      PieChartSectionData(
                        value: 100 - usedPercent,
                        color: const Color(0xFF333333),
                        radius: 40,
                        showTitle: false,
                      ),
                    ],
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${usedPercent.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          fontSize: 24.0,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '宸蹭娇鐢?',
                        style: const TextStyle(
                          fontSize: 12.0,
                          color: Color(0xFFB0B0B0),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16.0),
          Text(
            '${_formatBytes(disk.usedSize)} / ${_formatBytes(disk.totalSize)}',
            style: const TextStyle(
              fontSize: 14.0,
              color: Color(0xFFB0B0B0),
            ),
          ),
        ],
      ),
    );
  }

  /// 鏋勫缓纾佺洏鍒楄〃
  Widget _buildDiskList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _disks!.length,
      itemBuilder: (context, index) {
        final disk = _disks![index];
        final usedPercent = disk.usagePercent;
        final isHighUsage = usedPercent > 80;
        final isMediumUsage = usedPercent > 50 && usedPercent <= 80;

        return Container(
          margin: const EdgeInsets.only(bottom: 12.0),
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: const Color(0xFF2D2D2D),
            borderRadius: BorderRadius.circular(8.0),
            border: Border.all(color: const Color(0xFF444444)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${disk.driveLetter} ${disk.name}',
                    style: const TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    disk.fileSystem,
                    style: const TextStyle(
                      fontSize: 14.0,
                      color: Color(0xFFB0B0B0),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8.0),
              Text(
                '${_formatBytes(disk.usedSize)} 宸茬敤 / ${_formatBytes(disk.freeSize)} 鍙敤 / ${_formatBytes(disk.totalSize)} 鎬昏',
                style: const TextStyle(
                  fontSize: 14.0,
                  color: Color(0xFFB0B0B0),
                ),
              ),
              const SizedBox(height: 12.0),
              LinearProgressIndicator(
                value: usedPercent / 100,
                backgroundColor: const Color(0xFF333333),
                valueColor: AlwaysStoppedAnimation<Color>(
                  isHighUsage
                      ? Colors.red
                      : isMediumUsage
                          ? Colors.orange
                          : Colors.green,
                ),
                minHeight: 8.0,
                borderRadius: BorderRadius.circular(4.0),
              ),
              const SizedBox(height: 8.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '浣跨敤鐜? ${usedPercent.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 14.0,
                      color: isHighUsage
                          ? Colors.red
                          : isMediumUsage
                              ? Colors.orange
                              : Colors.green,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      // 鏌ョ湅纾佺洏璇︽儏
                      print('鏌ョ湅纾佺洏璇︽儏: ${disk.driveLetter}');
                    },
                    icon: const Icon(Icons.info, size: 16),
                    label: const Text('璇︽儏'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      textStyle: const TextStyle(fontSize: 12),
                      backgroundColor: const Color(0xFF4A90E2),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  /// 鏋勫缓宸ュ叿鍗＄墖
  Widget _buildToolCard({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.0),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          color: const Color(0xFF2D2D2D),
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(color: const Color(0xFF444444)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48.0, color: color),
            const SizedBox(height: 12.0),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// 鏋勫缓璇︾粏淇℃伅鍗＄墖
  Widget _buildDetailCard({
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: const Color(0xFF444444)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16.0),
          child,
        ],
      ),
    );
  }
}
