import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../utils/file_util.dart';
import '../../modules/log_manager.dart' as log;
import 'dart:async';
import 'package:process_run/process_run.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;

/// 磁盘管理核心逻辑初始化，导入文件操作模块
import 'dart:io' as io;
import 'dart:io' if (dart.library.html) 'dart:html' as platform;

/// 磁盘信息数据结构
class DiskInfo {
  final String id;
  final String name;
  final int totalSize;
  final int freeSpace;
  final String fileSystem;
  final String diskType;

  DiskInfo({
    required this.id,
    required this.name,
    required this.totalSize,
    required this.freeSpace,
    required this.fileSystem,
    required this.diskType,
  });
}

class FileCategory {
  final String name;
  final int size;
  final int fileCount;

  FileCategory({
    required this.name,
    required this.size,
    required this.fileCount,
  });
}

class LargeFile {
  final String path;
  final String name;
  final int size;
  final DateTime modifiedDate;

  LargeFile({
    required this.path,
    required this.name,
    required this.size,
    required this.modifiedDate,
  });
}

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
  bool _isDefragmenting = false;
  bool _isOperationCanceled = false;
  double _scanProgress = 0.0;
  String _scanStatus = '';

  @override
  void initState() {
    super.initState();
    _loadDiskInfo();
  }

  Future<void> _loadDiskInfo() async {
     log.LogManager.logInfo('开始加载磁盘信息数据', 'DiskManager');

    /// 设置扫描状态为正在扫描
    setState(() {
      _isScanning = true;
      _scanProgress = 0.0;
      _scanStatus = '正在初始化磁盘信息扫描...';
    });

    try {
      final List<DiskInfo> disks = [];

      if (!kIsWeb && io.Platform.isWindows) {
        /// Windows平台下通过wmic命令获取磁盘信息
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

              /// 当获取到VolumeName时，完成当前磁盘信息收集
              if (key == 'VolumeName') {
                if (diskInfo.containsKey('DeviceID') &&
                    diskInfo.containsKey('Size')) {
                  final id = diskInfo['DeviceID']!.replaceAll(':', '');
                  final size = int.tryParse(diskInfo['Size'] ?? '0') ?? 0;
                  final freeSpace =
                      int.tryParse(diskInfo['FreeSpace'] ?? '0') ?? 0;
                  final fileSystem = diskInfo['FileSystem'] ?? '未知文件系统';
                  final volumeName = diskInfo['VolumeName'] ?? '未命名卷';

                  /// 判断磁盘类型为SSD或HDD
                  String diskTypeStr = 'HDD';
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
                      diskTypeStr = 'SSD';
                    }
                  } catch (e) {
                     log.LogManager.logWarning('获取磁盘类型失败: $e', 'DiskManager');
                    }

                  /// 模拟计算磁盘健康度（测试用）
                  int health = 85 + (id.codeUnitAt(0) % 15);

                  disks.add(DiskInfo(
                    id: id,
                    name: size > 0 ? '$volumeName ($id:)' : '未知磁盘 ($id:)',
                    totalSize: size,
                    freeSpace: freeSpace,
                    diskType: diskTypeStr,
                    fileSystem: fileSystem,
                  ));
                }
                diskInfo.clear();
              }
            }
          }
        } else {
          log.LogManager.logError('通过wmic获取磁盘信息失败', 'DiskManager');
          /// 加载模拟磁盘信息
          disks.addAll(_getMockDiskInfo());
        }
      } else {
        /// 非Windows平台加载模拟磁盘信息
        disks.addAll(_getMockDiskInfo());
      }

      /// 设置文件分类模拟数据
      final mockFileCategories = [
        FileCategory('文档文件', 15 * 1024 * 1024 * 1024, 1200),
        FileCategory('视频文件', 45 * 1024 * 1024 * 1024, 350),
        FileCategory('图片文件', 8 * 1024 * 1024 * 1024, 2800),
        FileCategory('音频文件', 12 * 1024 * 1024 * 1024, 950),
        FileCategory('安装包文件', 18 * 1024 * 1024 * 1024, 150),
        FileCategory('其他文件', 35 * 1024 * 1024 * 1024, 4200),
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
        _scanStatus = '磁盘信息扫描完成';
      });

      log.LogManager.logInfo('成功加载磁盘信息，共获取 ${disks.length} 个磁盘', 'DiskManager');
    } catch (e) {
      log.LogManager.logError('加载磁盘信息失败: $e', 'DiskManager');

      /// 加载模拟磁盘信息作为 fallback
      setState(() {
        _disks = _getMockDiskInfo();
        _fileCategories = [
          FileCategory('文档文件', 15 * 1024 * 1024 * 1024, 1200),
          FileCategory('视频文件', 45 * 1024 * 1024 * 1024, 350),
          FileCategory('图片文件', 8 * 1024 * 1024 * 1024, 2800),
          FileCategory('音频文件', 12 * 1024 * 1024 * 1024, 950),
          FileCategory('安装包文件', 18 * 1024 * 1024 * 1024, 150),
          FileCategory('其他文件', 35 * 1024 * 1024 * 1024, 4200),
        ];
        _isScanning = false;
        _scanStatus = '磁盘信息加载失败，使用模拟数据';
      });
  }
}

/// 获取模拟磁盘信息（测试用）
List<DiskInfo> _getMockDiskInfo() {
  return [
    DiskInfo(
      id: 'C',
      name: '系统盘 (C:)',
      totalSize: 250 * 1024 * 1024 * 1024, // 250GB
      freeSpace: 85 * 1024 * 1024 * 1024, // 85GB
      diskType: 'SSD',
      fileSystem: 'NTFS',
    ),
    DiskInfo(
      id: 'D',
      name: '数据盘 (D:)',
      totalSize: 1000 * 1024 * 1024 * 1024, // 1TB
      freeSpace: 320 * 1024 * 1024 * 1024, // 320GB
      diskType: 'HDD',
      fileSystem: 'NTFS',
    ),
  ];
}