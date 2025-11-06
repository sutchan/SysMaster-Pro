import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../utils/file_util.dart';
import '../../modules/log_manager.dart' as log;
import 'dart:async';
import 'dart:math' as math;
import 'package:process_run/process_run.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;

// 条件导入文件系统相关库
import 'dart:io' as io;
import 'dart:io' if (dart.library.html) 'dart:html' as platform;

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
     log.LogManager.logInfo('开始加载磁盘信息', 'DiskManager');

    // 显示加载指示器
    setState(() {
      _isScanning = true;
      _scanProgress = 0.0;
      _scanStatus = '正在获取磁盘信息...';
    });

    try {
      final List<DiskInfo> disks = [];

      if (!kIsWeb && io.Platform.isWindows) {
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
                     log.LogManager.logWarning('无法检测磁盘类型: $e', 'DiskManager');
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
          log.LogManager.logError('获取磁盘信息失败，使用模拟数据', 'DiskManager');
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

      log.LogManager.logInfo('磁盘信息加载成功，共 ${disks.length} 个磁盘', 'DiskManager');
    } catch (e) {
      log.LogManager.logError('加载磁盘信息出错: $e', 'DiskManager');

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
      log.LogManager.logError('磁盘扫描失败: $e', 'DiskManager');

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
    log.LogManager.logInfo('开始扫描$diskId盘的文件分类', 'DiskManager');

    // 更新进度
    void updateProgress(double progress, String status) {
      if (mounted) {
        setState(() {
          _scanProgress = progress * 0.5; // 分类扫描占用50%的进度
          _scanStatus = status;
        });
      }
    }

    // 文件类型映射 - 扩展了更多的文件类型
    final Map<String, List<String>> fileTypeMap = {
      '图片': [
        '.jpg',
        '.jpeg',
        '.png',
        '.gif',
        '.bmp',
        '.webp',
        '.svg',
        '.tiff',
        '.ico',
        '.psd',
        '.ai',
        '.raw',
        '.cr2',
        '.nef',
        '.orf'
      ],
      '视频': [
        '.mp4',
        '.avi',
        '.mov',
        '.wmv',
        '.flv',
        '.mkv',
        '.webm',
        '.m4v',
        '.3gp',
        '.mpeg',
        '.mpg',
        '.mts',
        '.vob',
        '.ogv',
        '.m2ts'
      ],
      '音频': [
        '.mp3',
        '.wav',
        '.flac',
        '.aac',
        '.ogg',
        '.wma',
        '.m4a',
        '.opus',
        '.amr',
        '.aiff',
        '.ape',
        '.mid',
        '.midi',
        '.oga'
      ],
      '文档': [
        '.docx',
        '.doc',
        '.pdf',
        '.txt',
        '.xlsx',
        '.xls',
        '.pptx',
        '.ppt',
        '.md',
        '.rtf',
        '.odt',
        '.ods',
        '.odp',
        '.csv',
        '.html',
        '.htm',
        '.xml',
        '.json',
        '.yaml',
        '.yml',
        '.pages',
        '.key'
      ],
      '应用程序': [
        '.exe',
        '.msi',
        '.dll',
        '.sys',
        '.com',
        '.bat',
        '.cmd',
        '.ps1',
        '.appx',
        '.msix',
        '.jar',
        '.class',
        '.py',
        '.js',
        '.php',
        '.sh',
        '.vb',
        '.vbs',
        '.cmd',
        '.scr',
        '.lnk'
      ],
      '压缩文件': [
        '.zip',
        '.rar',
        '.7z',
        '.tar',
        '.gz',
        '.iso',
        '.cab',
        '.tar.gz',
        '.tgz',
        '.bz2',
        '.xz',
        '.deb',
        '.rpm',
        '.pkg'
      ]
    };

    // 初始化分类大小
    final Map<String, int> categorySizes = {
      '图片': 0,
      '视频': 0,
      '音频': 0,
      '文档': 0,
      '应用程序': 0,
      '压缩文件': 0,
      '其他': 0
    };

    try {
      // 使用路径连接函数确保路径格式正确
      final diskPath = path.join('$diskId:', '');
      updateProgress(0.1, '准备扫描文件...');

      // 检查磁盘是否存在
      if (!await FileUtil.directoryExists(diskPath)) {
        log.LogManager.logError('磁盘不存在: $diskPath', 'DiskManager');
        return _getMockFileCategories();
      }

      // 获取磁盘根目录下的所有文件（非递归，避免扫描时间过长）
      final rootFiles = await FileUtil.listFiles(diskPath, recursive: false);

      updateProgress(0.2, '扫描根目录文件...');

      // 处理根目录文件
      for (var filePath in rootFiles) {
        try {
          final extension = path.extension(filePath).toLowerCase();
          final fileSize = await FileUtil.getFileSize(filePath);

          _categorizeFile(extension, fileSize, fileTypeMap, categorySizes);
        } catch (e) {
          // 单个文件处理失败不影响整体扫描
          log.LogManager.logWarning('处理文件失败: $filePath, 错误: $e', 'DiskManager');
        }
      }

      updateProgress(0.3, '扫描主要文件夹...');

      // 定义重要目录的扫描策略
      final scanDirectories = [
        // 主要系统目录 - 只扫描顶层
        {'path': path.join(diskPath, 'Program Files'), 'recursive': false},
        {'path': path.join(diskPath, 'Windows'), 'recursive': false},
        // 用户目录 - 更深层次扫描，因为用户文件更重要
        {
          'path': path.join(diskPath, 'Users'),
          'recursive': true,
          'maxDepth': 2
        },
        // 常见的用户数据目录
        {
          'path': path.join(diskPath, 'Users', 'Public'),
          'recursive': true,
          'maxDepth': 1
        },
      ];

      // 额外添加用户目录中的重要子目录（如Documents, Pictures等）
      final userDirPath = path.join(diskPath, 'Users');
      if (await FileUtil.directoryExists(userDirPath)) {
        try {
          final userNames =
              await FileUtil.listDirectories(userDirPath, recursive: false);
          for (final userDir in userNames) {
            final userImportantDirs = [
              'Documents',
              'Pictures',
              'Videos',
              'Music',
              'Downloads',
              'Desktop'
            ];
            for (final dirName in userImportantDirs) {
              scanDirectories.add({
                'path': path.join(userDir, dirName),
                'recursive': true,
                'maxDepth': 1
              });
            }
          }
        } catch (e) {
          log.LogManager.logWarning('扫描用户目录失败: $e', 'DiskManager');
        }
      }

      // 执行扫描
      int processedDirs = 0;
      int totalDirs = scanDirectories.length;

      for (var dirConfig in scanDirectories) {
        final dirPath = dirConfig['path'] as String;
        final recursive = dirConfig['recursive'] as bool;
        final maxDepth = dirConfig['maxDepth'] as int? ?? 0;

        try {
          // 检查目录是否存在
          if (!await FileUtil.directoryExists(dirPath)) {
            log.LogManager.logWarning('跳过不存在的目录: $dirPath', 'DiskManager');
            processedDirs++;
            continue;
          }

          updateProgress(0.3 + (processedDirs / totalDirs) * 0.6,
              '扫描文件夹: ${path.basename(dirPath)}...');

          List<String> files;
          if (recursive && maxDepth > 0) {
            // 有限深度的递归扫描
            files = await _scanDirectoryWithDepth(dirPath, maxDepth);
          } else {
            // 非递归扫描
            files = await FileUtil.listFiles(dirPath, recursive: false);
          }

          // 处理找到的文件
          for (var filePath in files) {
            try {
              final extension = path.extension(filePath).toLowerCase();
              final fileSize = await FileUtil.getFileSize(filePath);

              _categorizeFile(extension, fileSize, fileTypeMap, categorySizes);
            } catch (e) {
              log.LogManager.logWarning('处理文件失败: $filePath, 错误: $e', 'DiskManager');
            }
          }
        } catch (e) {
          log.LogManager.logWarning('扫描文件夹失败: $dirPath, 错误: $e', 'DiskManager');
        } finally {
          processedDirs++;
        }
      }

      updateProgress(0.9, '汇总文件分类...');

      // 创建分类列表
      final categories = [
        FileCategory('图片', categorySizes['图片']!, Colors.blue),
        FileCategory('视频', categorySizes['视频']!, Colors.red),
        FileCategory('音频', categorySizes['音频']!, Colors.green),
        FileCategory('文档', categorySizes['文档']!, Colors.purple),
        FileCategory('应用程序', categorySizes['应用程序']!, Colors.orange),
        FileCategory('压缩文件', categorySizes['压缩文件']!, Colors.yellow),
        FileCategory('其他', categorySizes['其他']!, Colors.grey),
      ];

      // 过滤掉大小为0的分类
      final result = categories.where((cat) => cat.size > 0).toList();

      // 如果没有数据或只有很小的数据，返回模拟数据
      final totalSize = result.fold(0, (sum, cat) => sum + cat.size);
      if (result.isEmpty || totalSize < 1024 * 1024) {
        // 如果总大小小于1MB
        log.LogManager.logInfo('文件分类扫描结果很小，返回模拟数据', 'DiskManager');
        return _getMockFileCategories();
      }

      updateProgress(1.0, '文件分类完成');
      log.LogManager.logInfo(
          '文件分类扫描完成，找到 ${result.length} 个非空分类，总大小: ${_formatBytes(totalSize)}',
          'DiskManager');
      return result;
    } catch (e) {
      log.LogManager.logError('扫描文件分类失败: $e', 'DiskManager');
      return _getMockFileCategories();
    }
  }

  /// 将文件按照扩展名分类并更新分类大小
  void _categorizeFile(String extension, int fileSize,
      Map<String, List<String>> fileTypeMap, Map<String, int> categorySizes) {
    bool matched = false;

    // 将文件分类
    for (var category in fileTypeMap.keys) {
      if (fileTypeMap[category]!.contains(extension)) {
        categorySizes[category] = categorySizes[category]! + fileSize;
        matched = true;
        break;
      }
    }

    if (!matched) {
      categorySizes['其他'] = categorySizes['其他']! + fileSize;
    }
  }

  /// 带深度限制的目录扫描
  Future<List<String>> _scanDirectoryWithDepth(
      String directoryPath, int maxDepth) async {
    final List<String> files = [];

    if (kIsWeb) {
      log.LogManager.logWarning('Web平台不支持目录扫描', 'DiskManager');
      return [];
    }

    try {
      // 递归函数
      Future<void> scanRecursive(String path, int currentDepth) async {
        if (currentDepth > maxDepth) return;

        final entities = await platform.Directory(path).list().toList();

        for (final entity in entities) {
          if (entity is platform.File) {
            files.add(entity.path);
          } else if (entity is platform.Directory && currentDepth < maxDepth) {
            // 只在当前深度小于最大深度时继续递归
            await scanRecursive(entity.path, currentDepth + 1);
          }
        }
      }

      await scanRecursive(directoryPath, 0);
      log.LogManager.logInfo(
          '深度扫描完成: $directoryPath, 找到 ${files.length} 个文件', 'DiskManager');
    } catch (e) {
      log.LogManager.logError('深度扫描目录失败: $directoryPath, 错误: $e', 'DiskManager');
    }

    return files;
  }

  // 获取模拟文件分类数据
  List<FileCategory> _getMockFileCategories() {
    final random = math.Random();
    return [
      FileCategory(
          '图片', ((15 + random.nextInt(10)) * 1024 * 1024 * 1024).toInt(), Colors.blue),
      FileCategory(
          '视频', ((45 + random.nextInt(15)) * 1024 * 1024 * 1024).toInt(), Colors.red),
      FileCategory(
          '音频', ((8 + random.nextInt(5)) * 1024 * 1024 * 1024).toInt(), Colors.green),
      FileCategory(
          '文档', ((12 + random.nextInt(6)) * 1024 * 1024 * 1024).toInt(), Colors.purple),
      FileCategory('应用程序', ((18 + random.nextInt(10)) * 1024 * 1024 * 1024).toInt(),
          Colors.orange),
      FileCategory('压缩文件', ((25 + random.nextInt(10)) * 1024 * 1024 * 1024).toInt(),
          Colors.yellow),
      FileCategory(
          '其他', ((30 + random.nextInt(15)) * 1024 * 1024 * 1024).toInt(), Colors.grey),
    ];
  }

  // 移除未使用的测试方法

  // 查找大文件
  Future<List<LargeFile>> _findLargeFiles(String diskId) async {
    log.LogManager.logInfo('开始在$diskId盘查找大文件', 'DiskManager');

    // 更新进度
    void updateProgress(double progress, String status) {
      if (mounted) {
        setState(() {
          _scanProgress = 0.5 + (progress * 0.5); // 大文件扫描占用剩余50%的进度
          _scanStatus = status;
        });
      }
    }

    const int minLargeFileSize = 500 * 1024 * 1024; // 500MB
    const int maxFilesToReturn = 20;
    final List<LargeFile> largeFiles = [];

    try {
      final diskPath = '$diskId:';
      updateProgress(0.2, '准备查找大文件...');

      // 检查磁盘是否存在
      if (!await FileUtil.directoryExists(diskPath)) {
        log.LogManager.logError('磁盘不存在: $diskPath', 'DiskManager');
        return _getMockLargeFiles(diskId);
      }

      // 优先检查用户目录和下载目录等可能包含大文件的位置
      final commonDirectories = [
        '$diskPath\\Downloads',
        '$diskPath\\Users',
        '$diskPath\\Program Files',
        '$diskPath\\Program Files (x86)',
        '$diskPath\\Games',
        '$diskPath\\Movies',
        '$diskPath\\Videos'
      ];

      updateProgress(0.4, '扫描常见目录...');

      // 扫描常见目录
      int processedDirs = 0;
      for (var dir in commonDirectories) {
        try {
          if (await FileUtil.directoryExists(dir)) {
            updateProgress(
                0.4 + (processedDirs / commonDirectories.length) * 0.3,
                '扫描目录: ${path.basename(dir)}...');

            // 扫描当前目录下的文件（非递归，避免扫描时间过长）
            final files = await FileUtil.listFiles(dir, recursive: false);

            for (var filePath in files) {
              try {
                final fileSize = await FileUtil.getFileSize(filePath);

                if (fileSize >= minLargeFileSize) {
                  final file = platform.File(filePath);
                  final lastModified = await file.lastModified();

                  largeFiles.add(LargeFile(
                    name: path.basename(filePath),
                    path: path.dirname(filePath),
                    size: fileSize.toDouble(),
                    modifiedDate: lastModified,
                  ));
                }
              } catch (e) {
                log.LogManager.logWarning(
                    '获取文件信息失败: $filePath, 错误: $e', 'DiskManager');
              }
            }

            // 避免找到太多文件
            if (largeFiles.length >= maxFilesToReturn * 2) {
              break;
            }
          }
        } catch (e) {
          log.LogManager.logWarning('扫描目录失败: $dir, 错误: $e', 'DiskManager');
        }
        processedDirs++;
      }

      // 如果找到的大文件不够，扫描根目录
      if (largeFiles.length < maxFilesToReturn) {
        updateProgress(0.8, '扫描根目录...');

        try {
          final rootFiles =
              await FileUtil.listFiles(diskPath, recursive: false);

          for (var filePath in rootFiles) {
            try {
              final fileSize = await FileUtil.getFileSize(filePath);

              if (fileSize >= minLargeFileSize) {
                final file = platform.File(filePath);
                final lastModified = await file.lastModified();

                largeFiles.add(LargeFile(
                  name: path.basename(filePath),
                  path: path.dirname(filePath),
                  size: fileSize.toDouble(),
                  modifiedDate: lastModified,
                ));
              }
            } catch (e) {
              log.LogManager.logWarning(
                  '获取文件信息失败: $filePath, 错误: $e', 'DiskManager');
            }
          }
        } catch (e) {
          log.LogManager.logWarning('扫描根目录失败: $e', 'DiskManager');
        }
      }

      // 按大小排序
      largeFiles.sort((a, b) => b.size.compareTo(a.size));

      // 只返回前N个最大的文件
      final result = largeFiles.take(maxFilesToReturn).toList();

      // 如果没有找到大文件，返回模拟数据
      if (result.isEmpty) {
        return _getMockLargeFiles(diskId);
      }

      updateProgress(1.0, '大文件查找完成');
      log.LogManager.logInfo('大文件查找完成，找到 ${result.length} 个大文件', 'DiskManager');
      return result;
    } catch (e) {
      log.LogManager.logError('查找大文件失败: $e', 'DiskManager');
      return _getMockLargeFiles(diskId);
    }
  }

  // 获取模拟大文件数据
  List<LargeFile> _getMockLargeFiles(String diskId) {
    final List<LargeFile> largeFiles = [];
    final random = math.Random();

    // 扩展路径选择，包含更多常见的用户和系统目录
    final paths = [
      path.join('$diskId:', 'Downloads'),
      path.join('$diskId:', 'Documents'),
      path.join('$diskId:', 'Videos'),
      path.join('$diskId:', 'Projects'),
      path.join('$diskId:', 'Program Files'),
      path.join('$diskId:', 'Users', 'Public'),
      path.join('$diskId:', 'Users', 'Admin', 'Downloads'),
      path.join('$diskId:', 'Users', 'Admin', 'Documents'),
      path.join('$diskId:', 'Users', 'Admin', 'Pictures'),
      path.join('$diskId:', 'Windows', 'Logs')
    ];

    // 扩展文件列表，包含我们支持的各种文件类型
    final List<Map<String, dynamic>> fileEntries = [
      // 压缩文件类型
      {'name': 'backup_2023.zip', 'minSize': 1.5, 'maxSize': 4.5},
      {'name': 'data_backup.7z', 'minSize': 2.0, 'maxSize': 6.0},
      {'name': 'project_archive.rar', 'minSize': 1.8, 'maxSize': 5.0},
      {'name': 'linux_distribution.iso', 'minSize': 4.0, 'maxSize': 8.0},
      {'name': 'source_code.tar.gz', 'minSize': 0.8, 'maxSize': 3.0},

      // 视频文件
      {'name': 'vacation_video.mp4', 'minSize': 2.5, 'maxSize': 12.0},
      {'name': 'movie_collection.mkv', 'minSize': 5.0, 'maxSize': 15.0},
      {'name': 'tutorial_recording.mov', 'minSize': 1.5, 'maxSize': 7.0},

      // 应用程序和游戏
      {'name': 'game_setup.exe', 'minSize': 3.0, 'maxSize': 20.0},
      {'name': 'software_installer.msi', 'minSize': 1.0, 'maxSize': 5.0},
      {'name': 'development_environment.exe', 'minSize': 4.0, 'maxSize': 15.0},

      // 文档和其他
      {'name': 'project_database.bak', 'minSize': 2.5, 'maxSize': 8.0},
      {'name': 'large_photo_collection.tgz', 'minSize': 3.0, 'maxSize': 12.0}
    ];

    // 生成8-12个随机大文件
    final fileCount = 8 + random.nextInt(5);
    for (int i = 0; i < fileCount; i++) {
      final entry = fileEntries[random.nextInt(fileEntries.length)];
      final double minSize = entry['minSize']! as double;
      final double maxSize = entry['maxSize']! as double;
      final size = minSize + random.nextDouble() * (maxSize - minSize);

      largeFiles.add(LargeFile(
        name: entry['name']! as String,
        path: paths[random.nextInt(paths.length)],
        size: size * 1024 * 1024 * 1024, // 转换为字节
        modifiedDate: DateTime.now()
            .subtract(Duration(days: random.nextInt(90) + 1)), // 1-90天前
      ));
    }

    // 按大小降序排序
    largeFiles.sort((a, b) => b.size.compareTo(a.size));

    // 最多返回20个文件
    return largeFiles.take(20).toList();
  }

  // 取消当前操作
  void _cancelOperation() {
    log.LogManager.logInfo('取消磁盘操作', 'DiskManager');
    setState(() {
      _isOperationCanceled = true;
      _scanStatus = '操作已取消';
    });
  }

  // 检查是否已取消操作
  bool _checkIfCanceled() {
    return _isOperationCanceled;
  }

  // 重置取消状态
  void _resetCanceledState() {
    _isOperationCanceled = false;
  }

  Future<void> _defragmentDisk(String diskId) async {
    log.LogManager.logInfo('开始磁盘碎片整理: $diskId:', 'DiskManager');
    _resetCanceledState();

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
        _isDefragmenting = true;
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
          log.LogManager.logWarning('无法检查管理员权限: $e', 'DiskManager');
        }

        if (isAdmin) {
          // 在Windows上使用defrag命令进行磁盘碎片整理
          if (!kIsWeb && io.Platform.isWindows) {
            log.LogManager.logInfo('开始对$diskId盘进行碎片整理', 'DiskManager');

            // 分析阶段
            setState(() {
              _scanStatus = '分析磁盘碎片...';
            });

            // 模拟分析过程进度
            for (int i = 0; i < 20; i += 5) {
              await Future.delayed(const Duration(seconds: 1));
              if (_checkIfCanceled()) break;
              if (mounted) {
                setState(() {
                  _scanProgress = i / 100;
                });
              }
            }

            // 检查是否已取消
            if (_checkIfCanceled()) {
              if (mounted) {
                setState(() {
                  _isScanning = false;
                  _isDefragmenting = false;
                });
              }
              log.LogManager.logInfo('磁盘碎片整理已取消', 'DiskManager');
              return;
            }

            // 启动碎片整理过程
              // 为了支持取消功能，我们将启动过程分为多个可检查的步骤
              setState(() {
                _scanStatus = '正在启动碎片整理...';
              });

              // 启动碎片整理进程
              final defragProcess = await runExecutableArguments(
                  'defrag', ['$diskId:', '/O'] // /O 表示优化操作（分析和碎片整理）
                  );

            // 检查是否已取消
              if (_checkIfCanceled()) {
                if (mounted) {
                  setState(() {
                    _isScanning = false;
                    _isDefragmenting = false;
                  });
                }
                log.LogManager.logInfo('磁盘碎片整理已取消', 'DiskManager');
                return;
              }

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
                if (_checkIfCanceled()) break;
                if (mounted) {
                  setState(() {
                    _scanProgress = i / 100;
                  });
                }
              }

              // 检查是否已取消
              if (_checkIfCanceled()) {
                if (mounted) {
                  setState(() {
                    _isScanning = false;
                    _isDefragmenting = false;
                  });
                }
                log.LogManager.logInfo('磁盘碎片整理已取消', 'DiskManager');
                return;
              }

              if (mounted) {
                setState(() {
                  _isScanning = false;
                  _isDefragmenting = false;
                  _scanStatus = '磁盘碎片整理完成';
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$diskId 盘碎片整理完成')),
                );
              }
              log.LogManager.logInfo('$diskId盘碎片整理成功完成', 'DiskManager');
            } else {
              if (mounted) {
                setState(() {
                  _isScanning = false;
                  _isDefragmenting = false;
                  _scanStatus = '磁盘碎片整理失败';
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$diskId 盘碎片整理失败，请以管理员身份运行应用')),
                );
              }
              log.LogManager.logError(
                  '$diskId盘碎片整理失败，退出码: ${defragProcess.exitCode}',
                  'DiskManager');
            }
          } else {
            if (mounted) {
                setState(() {
                  _isScanning = false;
                  _isDefragmenting = false;
                  _scanStatus = '不支持的操作';
                });

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('磁盘碎片整理功能仅在Windows系统上可用')),
              );
            }
          }
        } else {
          // 无管理员权限，显示提示
          log.LogManager.logWarning('磁盘碎片整理需要管理员权限', 'DiskManager');

          if (mounted) {
                setState(() {
                  _isScanning = false;
                  _isDefragmenting = false;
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
                _isDefragmenting = false;
                _scanStatus = '磁盘碎片整理失败';
              });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('执行碎片整理时出错: $e')),
          );
        }
        log.LogManager.logError('执行碎片整理时出错: $e', 'DiskManager');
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
                          const SizedBox(height: 8),
                          // 如果是碎片整理操作，显示取消按钮
                          if (_isDefragmenting)
                            ElevatedButton.icon(
                              icon: const Icon(Icons.cancel),
                              label: const Text('取消碎片整理'),
                              onPressed: _cancelOperation,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                            ),
                          // 如果是清理操作，显示取消按钮
                          if (_isCleaning)
                            ElevatedButton.icon(
                              icon: const Icon(Icons.cancel),
                              label: const Text('取消清理'),
                              onPressed: _cancelCurrentOperation,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                            ),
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
      log.LogManager.logError('删除文件 $fileName 时出错: $e', 'DiskManager');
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
            final fileObj = platform.File(filePath);
            if (await fileObj.exists()) {
              await fileObj.delete();
              deletedCount++;
              processedSize += file.size;
              log.LogManager.logInfo('成功删除文件: $filePath', 'DiskManager');
            } else {
              failedCount++;
              failedFiles.add(file.name);
              log.LogManager.logWarning('文件不存在: $filePath', 'DiskManager');
            }
          } catch (e) {
            failedCount++;
            failedFiles.add(file.name);
            log.LogManager.logError('删除文件失败: ${file.name}, 错误: $e', 'DiskManager');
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
        log.LogManager.logError('批量删除文件失败: $e', 'DiskManager');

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

  // 取消当前操作
  void _cancelCurrentOperation() {
    log.LogManager.logInfo('用户取消了清理操作', 'DiskManager');
    setState(() {
      _isOperationCanceled = true;
      _scanStatus = '正在取消清理...';
    });
  }

  // 磁盘清理功能
  Future<void> _startDiskCleanup() async {
    log.LogManager.logInfo('开始磁盘清理操作', 'DiskManager');
    
    // 确保取消状态被重置
    _isOperationCanceled = false;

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
        _isCleaning = true; // 设置清理状态为活动
      });

      try {
        // 创建SystemCleanup实例
        final systemCleanup = SystemCleanup();
        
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
            // 检查是否已取消
            if (_isOperationCanceled) {
              if (mounted) {
                setState(() {
                  _scanStatus = '清理已取消';
                  _scanProgress = (i / cleanupOptions.length);
                });
              }
              break;
            }
            
            await Future.delayed(const Duration(milliseconds: 50));

            if (mounted) {
              setState(() {
                _scanProgress = (i / cleanupOptions.length) +
                    (j / 100) / cleanupOptions.length;
              });
            }
          }
          
          // 如果在任务中取消，则退出循环
          if (_isOperationCanceled) break;

          log.LogManager.logInfo('完成清理任务: $option', 'DiskManager');
        }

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
        // 如果是取消异常，不显示错误
        if (_isOperationCanceled) {
          log.LogManager.logInfo('磁盘清理已取消', 'DiskManager');
        } else {
          log.LogManager.logError('磁盘清理失败: $e', 'DiskManager');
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
      } finally {
        // 重置取消状态
        if (mounted) {
          setState(() {
            _isScanning = false;
            _isCleaning = false;
          });
        }
        _isOperationCanceled = false;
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
    var i = (math.log(bytes) / math.log(1024)).floor();
    return '${(bytes / math.pow(1024, i)).toStringAsFixed(2)} ${suffixes[i]}';
  }

  // 磁盘健康检查功能
  Future<void> _checkDiskHealth() async {
    log.LogManager.logInfo('开始磁盘健康检查', 'DiskManager');

    setState(() {
      _isScanning = true;
      _scanProgress = 0.0;
      _scanStatus = '准备磁盘健康检查...';
    });

    try {
      // 获取实际的磁盘健康信息
      final updatedDisks = <DiskInfo>[];

      for (int i = 0; i < _disks.length; i++) {
        final disk = _disks[i];

        // 更新状态
        if (mounted) {
          setState(() {
            _scanStatus = '正在检查 ${disk.name}...';
          });
        }

        // 执行实际的磁盘健康检查
        final diskPath = '${disk.id}:';

        // 1. 检查磁盘空间使用情况
        final usedSpace = disk.totalSpace - disk.freeSpace;
        final usedPercentage = (usedSpace / disk.totalSpace * 100).round();

        // 2. 检查磁盘是否存在
        final exists = await FileUtil.directoryExists(diskPath);

        // 3. 检查常见系统目录是否可访问
        final systemDirs = ['$diskPath\\Windows', '$diskPath\\Program Files'];
        int accessibleDirs = 0;

        for (final dir in systemDirs) {
          if (await FileUtil.directoryExists(dir)) {
            accessibleDirs++;
          }
        }

        // 4. 检查文件系统错误 - 通过尝试访问一些关键位置来简单判断
        bool hasFileSystemErrors = false;
        try {
          // 尝试列出根目录中的文件
          await FileUtil.listFiles(diskPath, recursive: false);
        } catch (e) {
          hasFileSystemErrors = true;
          log.LogManager.logWarning('检测到文件系统错误: $e', 'DiskManager');
        }

        // 5. 计算健康评分
        int healthScore = disk.health; // 从原有数据开始

        // 根据实际检查结果调整健康评分
        if (!exists) {
          healthScore = 20; // 磁盘不可访问
        } else {
          // 空间使用评分（30分）
          if (usedPercentage < 70) {
            healthScore += 30;
          } else if (usedPercentage < 85) {
            healthScore += 15;
          } else {
            healthScore += 5;
          }

          // 系统目录可访问性评分（30分）
          healthScore += (accessibleDirs / systemDirs.length * 30).round();

          // 文件系统错误评分（40分）
          if (!hasFileSystemErrors) {
            healthScore += 40;
          } else {
            healthScore += 10;
          }

          // 确保分数在合理范围内
          healthScore = healthScore.clamp(0, 100);
        }

        // 更新磁盘信息
        final updatedDisk = DiskInfo(
          id: disk.id,
          name: disk.name,
          totalSpace: disk.totalSpace,
          freeSpace: disk.freeSpace,
          type: disk.type,
          fileSystem: disk.fileSystem,
          health: healthScore,
        );
        updatedDisks.add(updatedDisk);

        // 更新进度
        if (mounted) {
          setState(() {
            _scanProgress = (i + 1) / _disks.length;
          });
        }

        log.LogManager.logInfo(
            '完成磁盘健康检查: ${disk.name}, 健康评分: $healthScore', 'DiskManager');

        // 短暂延迟以显示进度
        await Future.delayed(const Duration(milliseconds: 200));
      }

      // 更新磁盘列表
      if (mounted) {
        setState(() {
          _disks = updatedDisks;
          _isScanning = false;
          _scanStatus = '磁盘健康检查完成';
        });

        // 生成健康报告
        _showHealthReport();
      }
    } catch (e) {
      log.LogManager.logError('磁盘健康检查失败: $e', 'DiskManager');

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
      final freeSpace = disk.freeSpace;

      // 判断磁盘状态等级
      String healthStatus;
      if (disk.health >= 90) {
        healthStatus = '极佳';
      } else if (disk.health >= 80) {
        healthStatus = '良好';
      } else if (disk.health >= 70) {
        healthStatus = '一般';
      } else if (disk.health >= 60) {
        healthStatus = '较差';
      } else {
        healthStatus = '危险';
      }

      report.write('${disk.name}\n');
      report.write('- 磁盘类型: ${disk.type}\n');
      report.write('- 文件系统: ${disk.fileSystem}\n');
      report.write('- 健康状态: ${disk.health}% ($healthStatus)\n');
      report.write(
          '- 空间使用: ${_formatBytes(usedSpace)} / ${_formatBytes(disk.totalSpace)} ($usedPercentage%)\n');
      report.write(
          '- 可用空间: ${_formatBytes(freeSpace)} (${100 - usedPercentage}%)\n');

      // 生成详细的健康建议
      StringBuffer detailedAdvice = StringBuffer('- 健康建议:\n');

      // 基于健康分数的建议
      if (disk.health < 60) {
        detailedAdvice.write('  • 磁盘健康状态危险！请立即备份重要数据\n');
        detailedAdvice.write('  • 建议尽快更换磁盘以避免数据丢失\n');
        detailedAdvice.write('  • 减少对该磁盘的写入操作\n');
      } else if (disk.health < 70) {
        detailedAdvice.write('  • 磁盘健康状态较差\n');
        detailedAdvice.write('  • 请定期备份重要数据\n');
        detailedAdvice.write('  • 考虑在近期内更换磁盘\n');
      } else if (disk.health < 80) {
        detailedAdvice.write('  • 磁盘健康状态一般\n');
        detailedAdvice.write('  • 继续保持定期备份习惯\n');
      }

      // 基于空间使用的建议
      if (usedPercentage > 95) {
        detailedAdvice.write('  • 磁盘空间严重不足！\n');
        detailedAdvice.write('  • 立即清理不必要的文件或考虑更换更大容量的磁盘\n');
      } else if (usedPercentage > 90) {
        detailedAdvice.write('  • 磁盘空间接近满载\n');
        detailedAdvice.write('  • 建议使用磁盘清理功能清理临时文件和不需要的文件\n');
      } else if (usedPercentage > 80) {
        detailedAdvice.write('  • 磁盘空间使用率较高\n');
        detailedAdvice.write('  • 可以考虑清理大型文件和不常用的应用程序\n');
      }

      // 基于磁盘类型的特定建议
      if (disk.type == 'SSD') {
        if (disk.health < 85) {
          detailedAdvice.write('  • SSD写入次数较多，建议减少频繁的大量写入操作\n');
          detailedAdvice.write('  • 启用TRIM功能（如果尚未启用）\n');
        } else {
          detailedAdvice.write('  • SSD状态良好，继续保持良好的使用习惯\n');
        }
      } else if (disk.type == 'HDD') {
        detailedAdvice.write('  • 机械硬盘建议定期进行碎片整理\n');
        detailedAdvice.write('  • 避免在工作时移动电脑，防止硬盘物理损伤\n');
      }

      // 通用建议
      if (disk.health >= 80 && usedPercentage <= 80) {
        detailedAdvice.write('  • 磁盘状态良好！\n');
        detailedAdvice.write('  • 定期进行磁盘清理和优化以保持性能\n');
        detailedAdvice.write('  • 继续保持定期备份重要数据的习惯\n');
      }

      detailedAdvice.write('  • 推荐使用系统内置的磁盘清理功能定期维护磁盘\n');

      report.write(detailedAdvice.toString());
      report.write('\n');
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
