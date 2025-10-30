import 'package:flutter/material.dart';
import '../../utils/file_util.dart';
import '../../modules/log_manager.dart';
import 'dart:io';
import 'dart:async';
import 'package:process_run/process_run.dart';

class DiskManagerScreen extends StatefulWidget {
  const DiskManagerScreen({super.key});

  @override
  State<DiskManagerScreen> createState() => _DiskManagerScreenState();
}

class _DiskManagerScreenState extends State<DiskManagerScreen> {
  List<DiskInfo> _disks = [];
  List<FileCategory> _fileCategories = [];
  List<LargeFile> _largeFiles = [];
  bool _isScanning = false;
  double _scanProgress = 0.0;
  String _scanStatus = '';

  @override
  void initState() {
    super.initState();
    _loadDiskInfo();
  }

  Future<void> _loadDiskInfo() async {
    // 模拟加载磁盘信息
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      // 模拟磁盘数据
      _disks = [
        DiskInfo(
          id: 'C',
          name: '系统盘 (C:)',
          totalSpace: 250 * 1024 * 1024 * 1024, // 250GB
          freeSpace: 85 * 1024 * 1024 * 1024, // 85GB
          type: 'SSD',
          fileSystem: 'NTFS',
          health: 95,
        ),
        DiskInfo(
          id: 'D',
          name: '数据盘 (D:)',
          totalSpace: 1000 * 1024 * 1024 * 1024, // 1TB
          freeSpace: 320 * 1024 * 1024 * 1024, // 320GB
          type: 'HDD',
          fileSystem: 'NTFS',
          health: 82,
        ),
        DiskInfo(
          id: 'E',
          name: '备份盘 (E:)',
          totalSpace: 500 * 1024 * 1024 * 1024, // 500GB
          freeSpace: 420 * 1024 * 1024 * 1024, // 420GB
          type: 'HDD',
          fileSystem: 'NTFS',
          health: 78,
        ),
      ];

      // 模拟文件分类数据
      _fileCategories = [
        FileCategory('图片', 15 * 1024 * 1024 * 1024, Colors.blue),
        FileCategory('视频', 45 * 1024 * 1024 * 1024, Colors.red),
        FileCategory('音频', 8 * 1024 * 1024 * 1024, Colors.green),
        FileCategory('文档', 12 * 1024 * 1024 * 1024, Colors.purple),
        FileCategory('应用程序', 18 * 1024 * 1024 * 1024, Colors.orange),
        FileCategory('其他', 35 * 1024 * 1024 * 1024, Colors.grey),
      ];

      // 模拟大文件数据
      _largeFiles = [
        LargeFile(
          name: 'backup_2023_05_15.zip',
          path: 'D:\\Backups\\',
          size: 4.8 * 1024 * 1024 * 1024, // 4.8GB
          modifiedDate: DateTime.now().subtract(const Duration(days: 30)),
        ),
        LargeFile(
          name: 'video_project_final.mp4',
          path: 'D:\\Projects\\',
          size: 2.5 * 1024 * 1024 * 1024, // 2.5GB
          modifiedDate: DateTime.now().subtract(const Duration(days: 15)),
        ),
        LargeFile(
          name: 'software_installer.iso',
          path: 'C:\\Downloads\\',
          size: 3.2 * 1024 * 1024 * 1024, // 3.2GB
          modifiedDate: DateTime.now().subtract(const Duration(days: 5)),
        ),
        LargeFile(
          name: 'game_installer.exe',
          path: 'D:\\Games\\',
          size: 15.7 * 1024 * 1024 * 1024, // 15.7GB
          modifiedDate: DateTime.now().subtract(const Duration(days: 2)),
        ),
        LargeFile(
          name: 'database_backup.sql',
          path: 'D:\\Databases\\',
          size: 1.8 * 1024 * 1024 * 1024, // 1.8GB
          modifiedDate: DateTime.now().subtract(const Duration(days: 1)),
        ),
      ];
    });
  }

  Future<void> _startDiskScan() async {
    if (_isScanning) return;

    setState(() {
      _isScanning = true;
      _scanProgress = 0.0;
      _scanStatus = '开始扫描磁盘...';
    });

    // 模拟扫描过程
    final totalSteps = 100;
    for (int i = 0; i <= totalSteps; i++) {
      await Future.delayed(const Duration(milliseconds: 50));

      setState(() {
        _scanProgress = i / totalSteps;

        if (i < 20) {
          _scanStatus = '扫描系统文件...';
        } else if (i < 40) {
          _scanStatus = '扫描用户文件...';
        } else if (i < 60) {
          _scanStatus = '分析文件分类...';
        } else if (i < 80) {
          _scanStatus = '查找大文件...';
        } else {
          _scanStatus = '生成扫描报告...';
        }
      });
    }

    // 模拟扫描完成，更新一些数据
    setState(() {
      _fileCategories = [
        FileCategory('图片', 17 * 1024 * 1024 * 1024, Colors.blue),
        FileCategory('视频', 48 * 1024 * 1024 * 1024, Colors.red),
        FileCategory('音频', 9 * 1024 * 1024 * 1024, Colors.green),
        FileCategory('文档', 13 * 1024 * 1024 * 1024, Colors.purple),
        FileCategory('应用程序', 20 * 1024 * 1024 * 1024, Colors.orange),
        FileCategory('其他', 36 * 1024 * 1024 * 1024, Colors.grey),
      ];

      _isScanning = false;
      _scanStatus = '扫描完成';
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('磁盘扫描完成')),
      );
    }
  }

  Future<void> _defragmentDisk(String diskId) async {
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('磁盘碎片整理'),
            content: Text('确定要对 $diskId 盘进行碎片整理吗？这可能需要一些时间。'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('取消'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('确定'),
              ),
            ],
          ),
        ) ??
        false;

    if (confirmed) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('开始对 $diskId 盘进行碎片整理...')),
        );
      }

      try {
        // 在Windows上使用defrag命令进行磁盘碎片整理
        if (Platform.isWindows) {
          LogManager.logInfo('开始对$diskId盘进行碎片整理', 'DiskManager');

          // 启动碎片整理过程
          final defragProcess = await runExecutableArguments(
              'defrag', ['$diskId:', '/O'] // /O 表示优化操作（分析和碎片整理）
              );

          if (defragProcess.exitCode == 0) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$diskId 盘碎片整理完成')),
              );
            }
            LogManager.logInfo('$diskId盘碎片整理成功完成', 'DiskManager');
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$diskId 盘碎片整理失败，请以管理员身份运行应用')),
              );
            }
            LogManager.logError(
                '$diskId盘碎片整理失败，退出码: ${defragProcess.exitCode}', 'DiskManager');
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('磁盘碎片整理功能仅在Windows系统上可用')),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('执行碎片整理时出错: $e')),
          );
        }
        LogManager.logError('执行碎片整理时出错: $e', 'DiskManager');
      }
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    }
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 磁盘列表
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('磁盘列表',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    for (var disk in _disks) _buildDiskCard(disk),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 磁盘扫描和分析
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('磁盘分析',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.search),
                          label: const Text('扫描磁盘'),
                          onPressed: _startDiskScan,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).primaryColor,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // 扫描进度
                    if (_isScanning)
                      Column(
                        children: [
                          LinearProgressIndicator(value: _scanProgress),
                          const SizedBox(height: 8),
                          Text(_scanStatus),
                          const SizedBox(height: 16),
                        ],
                      ),

                    // 文件分类
                    const Text('文件分类',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    _buildFileCategories(),

                    const SizedBox(height: 24),

                    // 大文件列表
                    const Text('占用空间最大的文件',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    _buildLargeFilesList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiskCard(DiskInfo disk) {
    final usedSpace = disk.totalSpace - disk.freeSpace;
    final usagePercentage = (usedSpace / disk.totalSpace) * 100;

    Color progressColor;
    if (usagePercentage > 80) {
      progressColor = Colors.red;
    } else if (usagePercentage > 60) {
      progressColor = Colors.orange;
    } else {
      progressColor = Colors.green;
    }

    Color healthColor;
    if (disk.health > 90) {
      healthColor = Colors.green;
    } else if (disk.health > 70) {
      healthColor = Colors.orange;
    } else {
      healthColor = Colors.red;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${disk.name} (${disk.type})',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                Text('${disk.health}% 健康',
                    style: TextStyle(color: healthColor)),
              ],
            ),

            const SizedBox(height: 12),

            // 空间使用进度条
            LinearProgressIndicator(
              value: usagePercentage / 100,
              minHeight: 16,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
            ),

            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                    '已用: ${_formatBytes(usedSpace)} (${usagePercentage.toStringAsFixed(1)}%)'),
                Text('可用: ${_formatBytes(disk.freeSpace)}'),
                Text('总计: ${_formatBytes(disk.totalSpace)}'),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Text('文件系统: ${disk.fileSystem}',
                    style: const TextStyle(fontSize: 14, color: Colors.grey)),
                const Spacer(),
                TextButton(
                  onPressed: () => _defragmentDisk(disk.id),
                  child: const Text('碎片整理'),
                ),
                TextButton(
                  onPressed: () => _showDiskDetails(disk),
                  child: const Text('详情'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFileCategories() {
    final totalSize =
        _fileCategories.map((cat) => cat.size).reduce((a, b) => a + b);

    return Column(
      children: [
        // 饼图预览
        SizedBox(
          height: 150,
          child: CustomPaint(
            painter: PieChartPainter(categories: _fileCategories),
          ),
        ),

        // 图例
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: _fileCategories.map((category) {
            final percentage =
                (category.size / totalSize * 100).toStringAsFixed(1);
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                    width: 12,
                    height: 12,
                    color: category.color,
                    margin: const EdgeInsets.only(right: 4)),
                Text(
                    '${category.name}: ${_formatBytes(category.size)} ($percentage%)',
                    style: const TextStyle(fontSize: 14)),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildLargeFilesList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _largeFiles.length,
      itemBuilder: (context, index) {
        final file = _largeFiles[index];
        return ListTile(
          leading: const Icon(Icons.file_present),
          title: Text(file.name),
          subtitle: Text(file.path),
          trailing: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_formatBytes(file.size.toInt())),
              Text(
                '修改于: ${file.modifiedDate.year}-${file.modifiedDate.month.toString().padLeft(2, '0')}-${file.modifiedDate.day.toString().padLeft(2, '0')}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          onTap: () {
            // 显示文件详情
            _showFileDetails(file);
          },
        );
      },
    );
  }

  void _showDiskDetails(DiskInfo disk) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('磁盘详情: ${disk.name}'),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('磁盘类型: ${disk.type}'),
            Text('文件系统: ${disk.fileSystem}'),
            Text('总容量: ${_formatBytes(disk.totalSpace)}'),
            Text('可用空间: ${_formatBytes(disk.freeSpace)}'),
            Text('已用空间: ${_formatBytes(disk.totalSpace - disk.freeSpace)}'),
            Text('健康状态: ${disk.health}%'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  void _showFileDetails(LargeFile file) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('文件详情'),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('文件名: ${file.name}'),
            Text('路径: ${file.path}'),
            Text('大小: ${_formatBytes(file.size.toInt())}'),
            Text('修改日期: ${file.modifiedDate}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);

              // 二次确认删除操作
              final deleteConfirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('确认删除'),
                      content: Text('确定要删除文件 ${file.name} 吗？此操作不可恢复。'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('取消'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('删除',
                              style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  ) ??
                  false;

              if (deleteConfirmed) {
                // 保存文件信息到局部变量
                final String fileName = file.name;
                final String filePath = '${file.path}${file.name}';
                final LargeFile fileToRemove = file;

                // 调用类内部的删除文件方法
                _handleFileDeletion(fileName, filePath, fileToRemove);
              }
            },
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // 处理文件删除的辅助方法
  Future<void> _handleFileDeletion(
      String fileName, String filePath, LargeFile fileToRemove) async {
    // 显示加载指示器
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('正在删除'),
        content: SizedBox(
          height: 50,
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
    );

    try {
      // 使用FileUtil删除文件
      final success = await FileUtil.deleteFile(filePath);

      // 关闭加载对话框
      if (mounted) Navigator.pop(context);

      // 检查Widget是否仍然挂载
      if (mounted) {
        if (success) {
          // 从列表中移除文件
          setState(() {
            _largeFiles.remove(fileToRemove);
          });

          // 显示成功消息
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('文件 $fileName 已删除')),
          );
        } else {
          // 显示失败消息
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('删除文件 $fileName 失败，请检查权限')),
          );
        }
      }
    } catch (e) {
      // 关闭加载对话框
      if (mounted) Navigator.pop(context);

      // 检查Widget是否仍然挂载
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('删除文件时出错: $e')),
        );
      }
      LogManager.logError('删除文件 $fileName 时出错: $e', 'DiskManager');
    }
  }
}

// 辅助类
class DiskInfo {
  final String id;
  final String name;
  final int totalSpace; // 字节
  final int freeSpace; // 字节
  final String type;
  final String fileSystem;
  final int health; // 百分比

  DiskInfo({
    required this.id,
    required this.name,
    required this.totalSpace,
    required this.freeSpace,
    required this.type,
    required this.fileSystem,
    required this.health,
  });
}

class FileCategory {
  final String name;
  final int size; // 字节
  final Color color;

  FileCategory(this.name, this.size, this.color);
}

class LargeFile {
  final String name;
  final String path;
  final double size; // 字节
  final DateTime modifiedDate;

  LargeFile({
    required this.name,
    required this.path,
    required this.size,
    required this.modifiedDate,
  });
}

class PieChartPainter extends CustomPainter {
  final List<FileCategory> categories;

  PieChartPainter({required this.categories});

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final radius = size.width / 3;

    final totalSize = categories.map((cat) => cat.size).reduce((a, b) => a + b);

    double startAngle = -90 * 3.14159265359 / 180; // 从顶部开始

    for (var category in categories) {
      final sweepAngle = (category.size / totalSize) * 2 * 3.14159265359;

      final paint = Paint()
        ..color = category.color
        ..style = PaintingStyle.fill;

      canvas.drawArc(
        Rect.fromCircle(center: Offset(centerX, centerY), radius: radius),
        startAngle,
        sweepAngle,
        true,
        paint,
      );

      startAngle += sweepAngle;
    }

    // 绘制中心圆创建环形效果
    final centerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(centerX, centerY), radius / 2, centerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
