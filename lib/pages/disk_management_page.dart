/// 文件名: disk_management_page.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 磁盘管理页面，提供磁盘空间分析和管理功能
/// 作者: Sut

import 'package:flutter/material.dart';
import '../services/disk_analyzer_service.dart';
import '../models/disk_info.dart';

class DiskManagementPage extends StatefulWidget {
  const DiskManagementPage({Key? key}) : super(key: key);

  @override
  State<DiskManagementPage> createState() => _DiskManagementPageState();
}

class _DiskManagementPageState extends State<DiskManagementPage> {
  final DiskAnalyzerService _diskAnalyzerService = DiskAnalyzerService();
  List<DiskInfo> _disks = [];
  bool _isLoading = true;
  
  @override
  void initState() {
    super.initState();
    _loadDisks();
  }
  
  Future<void> _loadDisks() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final disks = await _diskAnalyzerService.getDisks();
      setState(() {
        _disks = disks;
      });
    } catch (e) {
      // 处理错误
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('磁盘管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDisks,
            tooltip: '刷新',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildDiskList(),
    );
  }
  
  Widget _buildDiskList() {
    if (_disks.isEmpty) {
      return const Center(
        child: Text('未检测到磁盘'),
      );
    }
    
    return ListView.builder(
      itemCount: _disks.length,
      itemBuilder: (context, index) {
        final disk = _disks[index];
        return Card(
          margin: const EdgeInsets.all(12),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      disk.volumeName.isNotEmpty
                          ? '${disk.deviceId} (${disk.volumeName})'
                          : disk.deviceId,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${(disk.usedPercent).toStringAsFixed(1)}% 已使用',
                      style: TextStyle(
                        fontSize: 14,
                        color: disk.usedPercent > 80 ? Colors.red : Colors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildDiskUsageBar(disk),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildDiskInfoItem('总容量', DiskInfo.formatSize(disk.totalSize)),
                    _buildDiskInfoItem('已用', DiskInfo.formatSize(disk.usedSpace)),
                    _buildDiskInfoItem('可用', DiskInfo.formatSize(disk.freeSpace)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildDiskUsageBar(DiskInfo disk) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final barWidth = constraints.maxWidth * (disk.usedPercent / 100);
        return Stack(
          children: [
            Container(
              height: 20,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            Container(
              height: 20,
              width: barWidth,
              decoration: BoxDecoration(
                color: disk.usedPercent > 80
                    ? Colors.red
                    : disk.usedPercent > 60
                        ? Colors.orange
                        : Colors.green,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ],
        );
      },
    );
  }
  
  Widget _buildDiskInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
