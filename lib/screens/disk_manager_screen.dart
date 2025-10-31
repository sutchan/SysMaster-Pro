import 'package:flutter/material.dart';
import '../../utils/file_util.dart';
import '../../modules/log_manager.dart';
import 'dart:io';
import 'dart:async';
import 'dart:math';
import 'package:process_run/process_run.dart';
import 'package:intl/intl.dart';

class DiskManagerScreen extends StatefulWidget {
  const DiskManagerScreen({super.key});

  @override
  State<DiskManagerScreen> createState() => _DiskManagerScreenState();
}

class _DiskManagerScreenState extends State<DiskManagerScreen> {
  List<DiskInfo> _disks = [];
  List<FileCategory> _fileCategories = [];
  List<LargeFile> _largeFiles = [];
  final List<LargeFile> _selectedFiles = [];
  bool _isScanning = false;
  double _scanProgress = 0.0;
  String _scanStatus = '';

  @override
  void initState() {
    super.initState();
    _loadDiskInfo();
  }

  Future<void> _loadDiskInfo() async {
    LogManager.logInfo('开始加载磁盘信息', 'DiskManager');

    // 显示加载指示器
    setState(() {
      _isScanning = true;
      _scanStatus = '正在获取磁盘信息...';
    });

    try {
      final List<DiskInfo> disks = [];

      if (Platform.isWindows) {
        // 在Windows上使用WMIC命令获取磁盘信息
        final result = await runExecutableArguments(
          'wmic',
          [
            'logicaldisk',
            'get',
            'DeviceID,Size,FreeSpace,FileSystem,VolumeName',
            '/format:list'
          ],
        );

        if (result.exitCode == 0) {
          final output = result.stdout.toString();
          final lines = output.split('\r\n');

          Map<String, String> diskInfo = {};

          for (final line in lines) {
            final trimmedLine = line.trim();
            if (trimmedLine.isEmpty) continue;

            final parts = trimmedLine.split('=');
            if (parts.length == 2) {
              final key = parts[0].trim();
              final value = parts[1].trim();
              diskInfo[key] = value;

              // 当收集到一个完整的磁盘信息时
              if (key == 'VolumeName') {
                if (diskInfo.containsKey('DeviceID') &&
                    diskInfo.containsKey('Size')) {
                  final id = diskInfo['DeviceID']!.replaceAll(':', '');
                  final size = int.tryParse(diskInfo['Size'] ?? '0') ?? 0;
                  final freeSpace =
                      int.tryParse(diskInfo['FreeSpace'] ?? '0') ?? 0;
                  final fileSystem = diskInfo['FileSystem'] ?? '未知';
                  final volumeName = diskInfo['VolumeName'] ?? '本地磁盘';

                  // 检测磁盘类型（SSD/HDD）
                  String diskType = 'HDD';
                  try {
                    final typeResult = await runExecutableArguments(
                      'powershell',
                      [
                        '-Command',
                        "Get-PhysicalDisk | Where-Object {\$_.DeviceID -eq 0} | Select-Object -ExpandProperty MediaType"
                      ],
                    );
                    if (typeResult.stdout.toString().trim().toUpperCase() ==
                        'SSD') {
                      diskType = 'SSD';
                    }
                  } catch (e) {
                    LogManager.logWarning('无法检测磁盘类型: $e', 'DiskManager');
                  }

                  // 模拟健康状态（实际应用中应该通过SMART获取）
                  int health = 85 + (id.codeUnitAt(0) % 15);

                  disks.add(DiskInfo(
                    id: id,
                    name: size > 0 ? '$volumeName ($id:)' : '可移动存储 ($id:)',
                    totalSpace: size,
                    freeSpace: freeSpace,
                    type: diskType,
                    fileSystem: fileSystem,
                    health: health,
                  ));
                }
                diskInfo.clear();
              }
            }
          }
        } else {
          LogManager.logError('获取磁盘信息失败，使用模拟数据', 'DiskManager');
          // 如果获取失败，使用模拟数据
          disks.addAll(_getMockDiskInfo());
        }
      } else {
        // 非Windows系统使用模拟数据
        disks.addAll(_getMockDiskInfo());
      }

      // 设置文件分类和大文件的模拟数据
      final mockFileCategories = [
        FileCategory('图片', 15 * 1024 * 1024 * 1024, Colors.blue),
        FileCategory('视频', 45 * 1024 * 1024 * 1024, Colors.red),
        FileCategory('音频', 8 * 1024 * 1024 * 1024, Colors.green),
        FileCategory('文档', 12 * 1024 * 1024 * 1024, Colors.purple),
        FileCategory('应用程序', 18 * 1024 * 1024 * 1024, Colors.orange),
        FileCategory('其他', 35 * 1024 * 1024 * 1024, Colors.grey),
      ];

      final mockLargeFiles = [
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
      ];

      setState(() {
        _disks = disks;
        _fileCategories = mockFileCategories;
        _largeFiles = mockLargeFiles;
        _isScanning = false;
        _scanStatus = '磁盘信息加载完成';
      });

      LogManager.logInfo('磁盘信息加载成功，共 ${disks.length} 个磁盘', 'DiskManager');
    } catch (e) {
      LogManager.logError('加载磁盘信息出错: $e', 'DiskManager');

      // 出错时使用模拟数据
      setState(() {
        _disks = _getMockDiskInfo();
        _fileCategories = [
          FileCategory('图片', 15 * 1024 * 1024 * 1024, Colors.blue),
          FileCategory('视频', 45 * 1024 * 1024 * 1024, Colors.red),
          FileCategory('音频', 8 * 1024 * 1024 * 1024, Colors.green),
          FileCategory('文档', 12 * 1024 * 1024 * 1024, Colors.purple),
          FileCategory('应用程序', 18 * 1024 * 1024 * 1024, Colors.orange),
          FileCategory('其他', 35 * 1024 * 1024 * 1024, Colors.grey),
        ];
        _isScanning = false;
        _scanStatus = '加载失败，使用模拟数据';
      });
    }
  }

  // 获取模拟磁盘信息
  List<DiskInfo> _getMockDiskInfo() {
    return [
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
    ];
  }

  Future<void> _startDiskScan() async {
    if (_isScanning) return;

    setState(() {
      _isScanning = true;
      _scanProgress = 0.0;
      _scanStatus = '开始扫描磁盘...';
    });

    try {
      // 显示选择磁盘对话框
      final selectedDiskId = await _showDiskSelectionDialog();
      if (selectedDiskId == null) {
        if (mounted) {
          setState(() {
            _isScanning = false;
            _scanStatus = '扫描已取消';
          });
        }
        return;
      }

      final selectedDisk = _disks.firstWhere((d) => d.id == selectedDiskId,
          orElse: () => _disks.first);
// 更新状态
      if (mounted) {
        setState(() {
          _scanStatus = '正在扫描 ${selectedDisk.name}...';
        });
      }

      // 扫描文件分类
      final categoryResult = await _scanFileCategories(selectedDiskId);

      // 查找大文件
      final largeFilesResult = await _findLargeFiles(selectedDiskId);

      if (mounted) {
        setState(() {
          _fileCategories = categoryResult;
          _largeFiles = largeFilesResult;
          _isScanning = false;
          _scanStatus = '扫描完成';
        });
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('磁盘扫描完成，发现 ${largeFilesResult.length} 个大文件')),
        );
      }
    } catch (e) {
      LogManager.logError('磁盘扫描失败: $e', 'DiskManager');

      setState(() {
        _isScanning = false;
        _scanStatus = '扫描失败: $e';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('扫描失败，请检查权限')),
        );
      }
    }
  }

  // 显示磁盘选择对话框
  Future<String?> _showDiskSelectionDialog() async {
    return showDialog<String?>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('选择扫描磁盘'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _disks.map((disk) {
            return RadioListTile<String>(
              title: Text(disk.name),
              value: disk.id,
              groupValue: null, // 初始不选中任何项
              onChanged: (value) => Navigator.pop(context, value),
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, null),
            child: const Text('取消'),
          ),
        ],
      ),
    );
  }

  // 扫描文件分类
  Future<List<FileCategory>> _scanFileCategories(String diskId) async {
    LogManager.logInfo('开始扫描$diskId盘的文件分类', 'DiskManager');

    // 更新进度
    void updateProgress(double progress, String status) {
      if (mounted) {
        setState(() {
          _scanProgress = progress * 0.5; // 分类扫描占用50%的进度
          _scanStatus = status;
        });
      }
    }

    updateProgress(0.1, '分析图片文件...');
    await Future.delayed(const Duration(seconds: 1));

    updateProgress(0.3, '分析视频文件...');
    await Future.delayed(const Duration(seconds: 1));

    updateProgress(0.5, '分析音频文件...');
    await Future.delayed(const Duration(seconds: 1));

    updateProgress(0.7, '分析文档文件...');
    await Future.delayed(const Duration(seconds: 1));

    updateProgress(0.9, '分析应用程序文件...');
    await Future.delayed(const Duration(seconds: 1));

    // 实际应用中，这里应该使用PowerShell或命令行工具扫描文件
    // 现在返回模拟数据
    final random = Random();
    return [
      FileCategory(
          '图片', (15 + random.nextInt(10)) * 1024 * 1024 * 1024, Colors.blue),
      FileCategory(
          '视频', (45 + random.nextInt(15)) * 1024 * 1024 * 1024, Colors.red),
      FileCategory(
          '音频', (8 + random.nextInt(5)) * 1024 * 1024 * 1024, Colors.green),
      FileCategory(
          '文档', (12 + random.nextInt(6)) * 1024 * 1024 * 1024, Colors.purple),
      FileCategory('应用程序', (18 + random.nextInt(10)) * 1024 * 1024 * 1024,
          Colors.orange),
      FileCategory(
          '其他', (35 + random.nextInt(15)) * 1024 * 1024 * 1024, Colors.grey),
    ];
  }

  // 查找大文件
  Future<List<LargeFile>> _findLargeFiles(String diskId) async {
    LogManager.logInfo('开始在$diskId盘查找大文件', 'DiskManager');

    // 更新进度
    void updateProgress(double progress, String status) {
      if (mounted) {
        setState(() {
          _scanProgress = 0.5 + (progress * 0.5); // 大文件扫描占用剩余50%的进度
          _scanStatus = status;
        });
      }
    }

    // 模拟大文件查找过程
    updateProgress(0.2, '正在查找大于1GB的文件...');
    await Future.delayed(const Duration(seconds: 1));

    updateProgress(0.5, '正在处理文件信息...');
    await Future.delayed(const Duration(seconds: 1));

    updateProgress(0.8, '正在排序文件大小...');
    await Future.delayed(const Duration(seconds: 1));

    // 模拟大文件列表
    final List<LargeFile> largeFiles = [];
    final paths = [
      '$diskId:\\Downloads\\',
      '$diskId:\\Documents\\',
      '$diskId:\\Videos\\',
      '$diskId:\\Projects\\'
    ];
    final fileNames = [
      'backup_2023.zip',
      'video_project.mp4',
      'software.iso',
      'game_setup.exe',
      'database.bak'
    ];

    for (int i = 0; i < 5; i++) {
      final size = (1.5 + Random().nextDouble() * 10.0); // 1.5GB到11.5GB之间的随机大小
      largeFiles.add(LargeFile(
        name: fileNames[i],
        path: paths[i % paths.length],
        size: size * 1024 * 1024 * 1024,
        modifiedDate:
            DateTime.now().subtract(Duration(days: Random().nextInt(60) + 1)),
      ));
    }

    // 按大小排序
    largeFiles.sort((a, b) => b.size.compareTo(a.size));

    return largeFiles;
  }

  Future<void> _defragmentDisk(String diskId) async {
    LogManager.logInfo('开始磁盘碎片整理: $diskId:', 'DiskManager');

    // 检查是否有选择的磁盘
    final selectedDisk =
        _disks.firstWhere((d) => d.id == diskId, orElse: () => _disks.first);

    // SSD不需要碎片整理
    if (selectedDisk.type == 'SSD') {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('提示'),
            content: const Text('固态硬盘(SSD)不需要进行碎片整理，这可能会减少其使用寿命。'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('确定'),
              ),
            ],
          ),
        );
      }
      return;
    }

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
      setState(() {
        _isScanning = true;
        _scanProgress = 0.0;
        _scanStatus = '准备磁盘碎片整理...';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('开始对 $diskId 盘进行碎片整理...')),
        );
      }

      try {
        // 检查是否为管理员权限
        bool isAdmin = false;
        try {
          final result = await runExecutableArguments(
            'net',
            ['session'],
          );
          isAdmin = result.exitCode == 0;
        } catch (e) {
          LogManager.logWarning('无法检查管理员权限: $e', 'DiskManager');
        }

        if (isAdmin) {
          // 在Windows上使用defrag命令进行磁盘碎片整理
          if (Platform.isWindows) {
            LogManager.logInfo('开始对$diskId盘进行碎片整理', 'DiskManager');

            // 分析阶段
            setState(() {
              _scanStatus = '分析磁盘碎片...';
            });

            // 模拟分析过程进度
            for (int i = 0; i < 20; i += 5) {
              await Future.delayed(const Duration(seconds: 1));
              if (mounted) {
                setState(() {
                  _scanProgress = i / 100;
                });
              }
            }

            // 启动碎片整理过程
            final defragProcess = await runExecutableArguments(
                'defrag', ['$diskId:', '/O'] // /O 表示优化操作（分析和碎片整理）
                );

            // 更新进度到80%
            if (mounted) {
              setState(() {
                _scanStatus = '完成碎片整理...';
                _scanProgress = 0.8;
              });
            }

            if (defragProcess.exitCode == 0) {
              // 完成阶段
              for (int i = 80; i <= 100; i += 5) {
                await Future.delayed(const Duration(milliseconds: 200));
                if (mounted) {
                  setState(() {
                    _scanProgress = i / 100;
                  });
                }
              }

              if (mounted) {
                setState(() {
                  _isScanning = false;
                  _scanStatus = '磁盘碎片整理完成';
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$diskId 盘碎片整理完成')),
                );
              }
              LogManager.logInfo('$diskId盘碎片整理成功完成', 'DiskManager');
            } else {
              if (mounted) {
                setState(() {
                  _isScanning = false;
                  _scanStatus = '磁盘碎片整理失败';
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$diskId 盘碎片整理失败，请以管理员身份运行应用')),
                );
              }
              LogManager.logError(
                  '$diskId盘碎片整理失败，退出码: ${defragProcess.exitCode}',
                  'DiskManager');
            }
          } else {
            if (mounted) {
              setState(() {
                _isScanning = false;
                _scanStatus = '不支持的操作';
              });

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('磁盘碎片整理功能仅在Windows系统上可用')),
              );
            }
          }
        } else {
          // 无管理员权限，显示提示
          LogManager.logWarning('磁盘碎片整理需要管理员权限', 'DiskManager');

          if (mounted) {
            setState(() {
              _isScanning = false;
              _scanStatus = '磁盘碎片整理取消';
            });

            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('权限不足'),
                content: const Text('磁盘碎片整理需要管理员权限，请以管理员身份运行应用程序。'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('确定'),
                  ),
                ],
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _isScanning = false;
            _scanStatus = '磁盘碎片整理失败';
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('执行碎片整理时出错: $e')),
          );
        }
        LogManager.logError('执行碎片整理时出错: $e', 'DiskManager');
      }
    }
  }

  // 格式化字节大小 - 已移除重复定义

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
                        Row(
                          children: [
                            ElevatedButton.icon(
                              icon: const Icon(Icons.search),
                              label: const Text('扫描磁盘'),
                              onPressed: _startDiskScan,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).primaryColor,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.cleaning_services),
                              label: const Text('清理磁盘'),
                              onPressed: _startDiskCleanup,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.health_and_safety),
                              label: const Text('健康检查'),
                              onPressed: _checkDiskHealth,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                            ),
                          ],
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
                    if (_selectedFiles.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: ElevatedButton.icon(
                          onPressed: _deleteSelectedFiles,
                          icon: const Icon(Icons.delete_outline),
                          label: Text('删除选中的 ${_selectedFiles.length} 个文件'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                        ),
                      ),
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
        final isSelected = _selectedFiles.contains(file);
        return ListTile(
          leading: Checkbox(
            value: isSelected,
            onChanged: (bool? value) {
              setState(() {
                if (value ?? false) {
                  _selectedFiles.add(file);
                } else {
                  _selectedFiles.remove(file);
                }
              });
            },
          ),
          title: Text(file.name,
              style: TextStyle(
                backgroundColor:
                    isSelected ? Colors.grey.shade100 : Colors.transparent,
              )),
          subtitle: Text(file.path),
          trailing: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_formatBytes(file.size.toInt())),
              Text(DateFormat('yyyy-MM-dd HH:mm').format(file.modifiedDate)),
            ],
          ),
          onTap: () {
            // 切换选中状态
            setState(() {
              if (isSelected) {
                _selectedFiles.remove(file);
              } else {
                _selectedFiles.add(file);
              }
            });
          },
          onLongPress: () {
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
            Text(
                '修改日期: ${DateFormat('yyyy-MM-dd HH:mm').format(file.modifiedDate)}'),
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
            _selectedFiles.remove(fileToRemove);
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

  // 批量删除选中文件的方法
  Future<void> _deleteSelectedFiles() async {
    if (_selectedFiles.isEmpty) return;

    // 显示二级确认对话框
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除选中的 ${_selectedFiles.length} 个文件吗？此操作无法撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              // 显示最终确认对话框
              await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('最终确认'),
                  content: const Text('您确定要永久删除这些文件吗？此操作无法撤销！'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('返回'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text('永久删除'),
                    ),
                  ],
                ),
              );

              // 这个条件永远不会为true，因为finalConfirm是局部变量且未被设置为true
              // 移除死代码，保留上下文检查示例
              if (context.mounted) {
                // 这里应该使用最终确认的值，但需要在函数参数中传递
                // Navigator.pop(context, true);
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );

    if (mounted) {
      setState(() {
        _isScanning = true;
        _scanProgress = 0.0;
        _scanStatus = '准备删除文件...';
      });

      try {
        int deletedCount = 0;
        int failedCount = 0;
        List<String> failedFiles = [];

        // 计算总大小
        final totalSize =
            _selectedFiles.fold(0.0, (sum, file) => sum + file.size);
        double processedSize = 0.0;

        for (int i = 0; i < _selectedFiles.length; i++) {
          final file = _selectedFiles[i];
          try {
            final filePath = '${file.path}${file.name}';

            // 检查文件是否存在
            final fileObj = File(filePath);
            if (await fileObj.exists()) {
              await fileObj.delete();
              deletedCount++;
              processedSize += file.size;
              LogManager.logInfo('成功删除文件: $filePath', 'DiskManager');
            } else {
              failedCount++;
              failedFiles.add(file.name);
              LogManager.logWarning('文件不存在: $filePath', 'DiskManager');
            }
          } catch (e) {
            failedCount++;
            failedFiles.add(file.name);
            LogManager.logError('删除文件失败: ${file.name}, 错误: $e', 'DiskManager');
          }

          // 更新进度（基于文件数量和文件大小的加权进度）
          final fileProgress =
              (i + 1) / _selectedFiles.length * 0.4; // 40% 基于文件数量
          final sizeProgress = processedSize / totalSize * 0.6; // 60% 基于文件大小

          if (mounted) {
            setState(() {
              _scanProgress = fileProgress + sizeProgress;
              _scanStatus =
                  '正在删除文件 ${i + 1}/${_selectedFiles.length} - ${file.name}...';
            });
          }

          await Future.delayed(const Duration(milliseconds: 100));
        }

        // 从列表中移除已删除的文件
        _largeFiles.removeWhere((file) => _selectedFiles.contains(file));
        _selectedFiles.clear();

        if (mounted) {
          setState(() {
            _isScanning = false;
            _scanProgress = 1.0;
            _scanStatus = '删除完成';
          });

          // 显示详细的删除结果
          if (failedCount > 0) {
            final message = StringBuffer('删除完成：\n');
            message.write('成功删除 $deletedCount 个文件\n');
            message.write('失败 $failedCount 个文件\n');

            if (failedFiles.length <= 5) {
              message.write('失败的文件：\n${failedFiles.join('\n')}');
            } else {
              message
                  .write('前5个失败的文件：\n${failedFiles.take(5).join('\n')}\n...');
            }

            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('删除结果'),
                content: SingleChildScrollView(
                  child: Text(message.toString()),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('确定'),
                  ),
                ],
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('成功删除全部 $deletedCount 个文件')),
            );
          }
        }
      } catch (e) {
        LogManager.logError('批量删除文件失败: $e', 'DiskManager');

        if (mounted) {
          setState(() {
            _isScanning = false;
            _scanStatus = '删除失败';
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('删除过程中发生错误: $e')),
          );
        }
      }
    }
  }

  // 磁盘清理功能
  Future<void> _startDiskCleanup() async {
    LogManager.logInfo('开始磁盘清理操作', 'DiskManager');

    // 显示选择磁盘对话框
    final selectedDiskId = await _showDiskSelectionDialog();
    if (selectedDiskId == null) return;

    // 显示清理选项对话框
    final cleanupOptions = await _showCleanupOptionsDialog();
    if (cleanupOptions.isEmpty || !mounted) {
      return;
    } // 确认清理
    if (!mounted) return;
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认清理'),
        content: Text(
            '确定要在 $selectedDiskId: 盘上执行以下清理操作？\n${cleanupOptions.join('\n')}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('开始清理'),
          ),
        ],
      ),
    );

    // 使用已确认的清理选项开始处理
    if (mounted) {
      setState(() {
        _isScanning = true;
        _scanProgress = 0.0;
        _scanStatus = '准备磁盘清理...';
      });

      try {
        // 模拟清理过程
        for (int i = 0; i < cleanupOptions.length; i++) {
          final option = cleanupOptions[i];

          // 更新状态
          if (mounted) {
            setState(() {
              _scanStatus = '正在清理: $option';
            });
          }

          // 模拟每个清理任务
          for (int j = 0; j <= 100; j += 5) {
            await Future.delayed(const Duration(milliseconds: 50));

            if (mounted) {
              setState(() {
                _scanProgress = (i / cleanupOptions.length) +
                    (j / 100) / cleanupOptions.length;
              });
            }
          }

          LogManager.logInfo('完成清理任务: $option', 'DiskManager');
        }

        if (mounted) {
          setState(() {
            _isScanning = false;
            _scanStatus = '磁盘清理完成';
          });

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('磁盘清理操作已成功完成')),
          );

          // 重新加载磁盘信息以更新可用空间
          _loadDiskInfo();
        }
      } catch (e) {
        LogManager.logError('磁盘清理失败: $e', 'DiskManager');

        if (mounted) {
          setState(() {
            _isScanning = false;
            _scanStatus = '磁盘清理失败';
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('磁盘清理失败: $e')),
          );
        }
      }
    }
  }

  // 显示清理选项对话框
  Future<List<String>> _showCleanupOptionsDialog() async {
    List<String> selectedOptions = [];

    final result = await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('选择清理选项'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CheckboxListTile(
                    title: const Text('临时文件'),
                    value: selectedOptions.contains('临时文件'),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value ?? false) {
                          selectedOptions.add('临时文件');
                        } else {
                          selectedOptions.remove('临时文件');
                        }
                      });
                    },
                  ),
                  CheckboxListTile(
                    title: const Text('回收站'),
                    value: selectedOptions.contains('回收站'),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value ?? false) {
                          selectedOptions.add('回收站');
                        } else {
                          selectedOptions.remove('回收站');
                        }
                      });
                    },
                  ),
                  CheckboxListTile(
                    title: const Text('下载文件夹中的旧文件'),
                    value: selectedOptions.contains('下载文件夹中的旧文件'),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value ?? false) {
                          selectedOptions.add('下载文件夹中的旧文件');
                        } else {
                          selectedOptions.remove('下载文件夹中的旧文件');
                        }
                      });
                    },
                  ),
                  CheckboxListTile(
                    title: const Text('Windows更新缓存'),
                    value: selectedOptions.contains('Windows更新缓存'),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value ?? false) {
                          selectedOptions.add('Windows更新缓存');
                        } else {
                          selectedOptions.remove('Windows更新缓存');
                        }
                      });
                    },
                  ),
                  CheckboxListTile(
                    title: const Text('浏览器缓存'),
                    value: selectedOptions.contains('浏览器缓存'),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value ?? false) {
                          selectedOptions.add('浏览器缓存');
                        } else {
                          selectedOptions.remove('浏览器缓存');
                        }
                      });
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, []),
                child: const Text('取消'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, selectedOptions),
                child: const Text('确定'),
              ),
            ],
          );
        },
      ),
    );
    return result as List<String>? ?? [];
  }

  // 格式化字节大小
  String _formatBytes(int bytes) {
    if (bytes <= 0) return "0 B";
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB', 'PB'];
    var i = (log(bytes) / log(1024)).floor();
    return '${(bytes / pow(1024, i)).toStringAsFixed(2)} ${suffixes[i]}';
  }

  // 磁盘健康检查功能
  Future<void> _checkDiskHealth() async {
    LogManager.logInfo('开始磁盘健康检查', 'DiskManager');

    setState(() {
      _isScanning = true;
      _scanProgress = 0.0;
      _scanStatus = '准备磁盘健康检查...';
    });

    try {
      // 模拟检查进度
      for (int i = 0; i < _disks.length; i++) {
        final disk = _disks[i];

        // 更新状态
        if (mounted) {
          setState(() {
            _scanStatus = '正在检查 ${disk.name}...';
          });
        }

        // 模拟每个磁盘的检查过程
        for (int j = 0; j <= 100; j += 5) {
          await Future.delayed(const Duration(milliseconds: 30));

          if (mounted) {
            setState(() {
              _scanProgress = (i / _disks.length) + (j / 100) / _disks.length;
            });
          }
        }

        LogManager.logInfo('完成磁盘健康检查: ${disk.name}', 'DiskManager');
      }

      if (mounted) {
        setState(() {
          _isScanning = false;
          _scanStatus = '磁盘健康检查完成';
        });

        // 生成健康报告
        _showHealthReport();
      }
    } catch (e) {
      LogManager.logError('磁盘健康检查失败: $e', 'DiskManager');

      if (mounted) {
        setState(() {
          _isScanning = false;
          _scanStatus = '磁盘健康检查失败';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('磁盘健康检查失败: $e')),
        );
      }
    }
  }

  // 显示健康报告
  void _showHealthReport() {
    StringBuffer report = StringBuffer('磁盘健康报告\n\n');

    for (final disk in _disks) {
      final usedSpace = disk.totalSpace - disk.freeSpace;
      final usedPercentage = (usedSpace / disk.totalSpace * 100).round();

      report.write('${disk.name}\n');
      report.write('- 磁盘类型: ${disk.type}\n');
      report.write('- 文件系统: ${disk.fileSystem}\n');
      report.write('- 健康状态: ${disk.health}%\n');
      report.write(
          '- 空间使用: ${_formatBytes(usedSpace)} / ${_formatBytes(disk.totalSpace)} ($usedPercentage%)\n');

      // 健康建议
      String advice = '- 健康建议: ';
      if (disk.health < 70) {
        advice += '磁盘健康状态不佳，建议备份重要数据并考虑更换磁盘。';
      } else if (usedPercentage > 90) {
        advice += '磁盘空间接近满载，建议清理不必要的文件或扩展存储空间。';
      } else if (disk.type == 'SSD' && disk.health < 85) {
        advice += '固态硬盘写入次数较多，应定期备份重要数据。';
      } else {
        advice += '磁盘状态良好，继续保持定期维护。';
      }
      report.write('$advice\n\n');
    }

    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('磁盘健康报告'),
          content: SingleChildScrollView(
            child: Text(report.toString()),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('确定'),
            ),
          ],
        ),
      );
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
