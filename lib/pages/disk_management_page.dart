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
  int _currentTabIndex = 0;
  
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
    return DefaultTabController(
      length: 5,
      initialIndex: _currentTabIndex,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('磁盘管理'),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadDisks,
              tooltip: '刷新',
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: '磁盘概览', icon: Icon(Icons.storage)),
              Tab(text: '目录分析', icon: Icon(Icons.folder)),
              Tab(text: '大文件查找', icon: Icon(Icons.file_download)),
              Tab(text: '重复文件', icon: Icon(Icons.copy_all)),
              Tab(text: '文件类型', icon: Icon(Icons.insert_drive_file)),
            ],
          ),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : const TabBarView(
                children: [
                  DiskOverviewTab(),
                  DirectoryAnalysisTab(),
                  LargeFileSearchTab(),
                  DuplicateFileTab(),
                  FileTypeAnalysisTab(),
                ],
              ),
      ),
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

/// 磁盘概览标签页
class DiskOverviewTab extends StatefulWidget {
  const DiskOverviewTab({Key? key}) : super(key: key);

  @override
  State<DiskOverviewTab> createState() => _DiskOverviewTabState();
}

class _DiskOverviewTabState extends State<DiskOverviewTab> {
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
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : _buildDiskList();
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

/// 目录分析标签页
class DirectoryAnalysisTab extends StatefulWidget {
  const DirectoryAnalysisTab({Key? key}) : super(key: key);

  @override
  State<DirectoryAnalysisTab> createState() => _DirectoryAnalysisTabState();
}

class _DirectoryAnalysisTabState extends State<DirectoryAnalysisTab> {
  final DiskAnalyzerService _diskAnalyzerService = DiskAnalyzerService();
  String _selectedPath = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadDisks();
  }

  Future<void> _loadDisks() async {
    final disks = await _diskAnalyzerService.getDisks();
    if (disks.isNotEmpty) {
      setState(() {
        _selectedPath = disks.first.deviceId;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '目录分析',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Text('选择要分析的目录:'),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: '输入目录路径',
              suffixIcon: Icon(Icons.folder_open),
            ),
            controller: TextEditingController(text: _selectedPath),
            onChanged: (value) {
              setState(() {
                _selectedPath = value;
              });
            },
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              _analyzeDirectory();
            },
            child: const Text('分析目录'),
          ),
          const SizedBox(height: 16),
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : const Expanded(
                  child: Center(
                    child: Text('请选择目录并点击分析按钮'),
                  ),
                ),
        ],
      ),
    );
  }

  Future<void> _analyzeDirectory() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // 这里可以调用目录分析功能
      // final result = await _diskAnalyzerService.analyzeDirectory(_selectedPath);
      // 显示分析结果
    } catch (e) {
      // 处理错误
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}

/// 大文件查找标签页
class LargeFileSearchTab extends StatefulWidget {
  const LargeFileSearchTab({Key? key}) : super(key: key);

  @override
  State<LargeFileSearchTab> createState() => _LargeFileSearchTabState();
}

class _LargeFileSearchTabState extends State<LargeFileSearchTab> {
  final DiskAnalyzerService _diskAnalyzerService = DiskAnalyzerService();
  String _selectedPath = '';
  int _minSize = 100 * 1024 * 1024; // 默认100MB
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadDisks();
  }

  Future<void> _loadDisks() async {
    final disks = await _diskAnalyzerService.getDisks();
    if (disks.isNotEmpty) {
      setState(() {
        _selectedPath = disks.first.deviceId;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '大文件查找',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Text('选择查找路径:'),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: '输入目录路径',
              suffixIcon: Icon(Icons.folder_open),
            ),
            controller: TextEditingController(text: _selectedPath),
            onChanged: (value) {
              setState(() {
                _selectedPath = value;
              });
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('最小文件大小:'),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: '100',
                    suffixText: 'MB',
                  ),
                  keyboardType: TextInputType.number,
                  controller: TextEditingController(text: '100'),
                  onChanged: (value) {
                    setState(() {
                      _minSize = int.tryParse(value) ?? 100;
                      _minSize *= 1024 * 1024; // 转换为字节
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              _searchLargeFiles();
            },
            child: const Text('查找大文件'),
          ),
          const SizedBox(height: 16),
          _isSearching
              ? const Center(child: CircularProgressIndicator())
              : const Expanded(
                  child: Center(
                    child: Text('请设置参数并点击查找按钮'),
                  ),
                ),
        ],
      ),
    );
  }

  Future<void> _searchLargeFiles() async {
    setState(() {
      _isSearching = true;
    });

    try {
      // 这里可以调用大文件查找功能
      // final files = await _diskAnalyzerService.findLargeFiles(_selectedPath, _minSize);
      // 显示查找结果
    } catch (e) {
      // 处理错误
    } finally {
      setState(() {
        _isSearching = false;
      });
    }
  }
}

/// 重复文件标签页
class DuplicateFileTab extends StatefulWidget {
  const DuplicateFileTab({Key? key}) : super(key: key);

  @override
  State<DuplicateFileTab> createState() => _DuplicateFileTabState();
}

class _DuplicateFileTabState extends State<DuplicateFileTab> {
  final DiskAnalyzerService _diskAnalyzerService = DiskAnalyzerService();
  String _selectedPath = '';
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _loadDisks();
  }

  Future<void> _loadDisks() async {
    final disks = await _diskAnalyzerService.getDisks();
    if (disks.isNotEmpty) {
      setState(() {
        _selectedPath = disks.first.deviceId;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '重复文件检测',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Text('选择要扫描的目录:'),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: '输入目录路径',
              suffixIcon: Icon(Icons.folder_open),
            ),
            controller: TextEditingController(text: _selectedPath),
            onChanged: (value) {
              setState(() {
                _selectedPath = value;
              });
            },
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              _scanDuplicateFiles();
            },
            child: const Text('扫描重复文件'),
          ),
          const SizedBox(height: 16),
          _isScanning
              ? const Center(child: CircularProgressIndicator())
              : const Expanded(
                  child: Center(
                    child: Text('请选择目录并点击扫描按钮'),
                  ),
                ),
        ],
      ),
    );
  }

  Future<void> _scanDuplicateFiles() async {
    setState(() {
      _isScanning = true;
    });

    try {
      // 这里可以调用重复文件检测功能
      // final duplicateFiles = await _diskAnalyzerService.findDuplicateFiles(_selectedPath);
      // 显示检测结果
    } catch (e) {
      // 处理错误
    } finally {
      setState(() {
        _isScanning = false;
      });
    }
  }
}

/// 文件类型分析标签页
class FileTypeAnalysisTab extends StatefulWidget {
  const FileTypeAnalysisTab({Key? key}) : super(key: key);

  @override
  State<FileTypeAnalysisTab> createState() => _FileTypeAnalysisTabState();
}

class _FileTypeAnalysisTabState extends State<FileTypeAnalysisTab> {
  final DiskAnalyzerService _diskAnalyzerService = DiskAnalyzerService();
  String _selectedPath = '';
  bool _isAnalyzing = false;

  @override
  void initState() {
    super.initState();
    _loadDisks();
  }

  Future<void> _loadDisks() async {
    final disks = await _diskAnalyzerService.getDisks();
    if (disks.isNotEmpty) {
      setState(() {
        _selectedPath = disks.first.deviceId;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '文件类型分析',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Text('选择要分析的目录:'),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: '输入目录路径',
              suffixIcon: Icon(Icons.folder_open),
            ),
            controller: TextEditingController(text: _selectedPath),
            onChanged: (value) {
              setState(() {
                _selectedPath = value;
              });
            },
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              _analyzeFileTypes();
            },
            child: const Text('分析文件类型'),
          ),
          const SizedBox(height: 16),
          _isAnalyzing
              ? const Center(child: CircularProgressIndicator())
              : const Expanded(
                  child: Center(
                    child: Text('请选择目录并点击分析按钮'),
                  ),
                ),
        ],
      ),
    );
  }

  Future<void> _analyzeFileTypes() async {
    setState(() {
      _isAnalyzing = true;
    });

    try {
      // 这里可以调用文件类型分析功能
      // final result = await _diskAnalyzerService.analyzeFileTypes(_selectedPath);
      // 显示分析结果
    } catch (e) {
      // 处理错误
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }
}
