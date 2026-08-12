// lib/screens/disk_analyzer_screen.dart v1.6.3
import 'package:flutter/material.dart';
import '../modules/disk_space_analyzer.dart';
import '../services/file/disk_analyzer_service.dart';
import '../models/disk_info.dart';
import '../widgets/sysmaster_widgets.dart';

class DiskAnalyzerScreen extends StatefulWidget {
  const DiskAnalyzerScreen({super.key});

  @override
  State<DiskAnalyzerScreen> createState() => _DiskAnalyzerScreenState();
}

class _DiskAnalyzerScreenState extends State<DiskAnalyzerScreen>
    with SingleTickerProviderStateMixin {
  final DiskSpaceAnalyzer _diskAnalyzer = DiskSpaceAnalyzer();
  final DiskAnalyzerService _diskAnalyzerService = DiskAnalyzerService();

  TabController? _tabController;
  List<DiskInfo> _disks = [];
  List<LargeFile> _largeFiles = [];
  List<DuplicateFileGroup> _duplicateGroups = [];
  List<FileTypeDistribution> _fileTypeDistributions = [];
  String _selectedDrive = 'C:';
  bool _isLoading = false;
  bool _isAnalyzing = false;
  String _analyzeStatus = '';
  int _analyzeProgress = 0;
  int _analyzeTotal = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadDiskInfo();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  Future<void> _loadDiskInfo() async {
    setState(() => _isLoading = true);
    try {
      final disks = await _diskAnalyzer.getDiskInfo();
      if (mounted) {
        setState(() {
          _disks = disks;
          _isLoading = false;
        });
        if (disks.isNotEmpty) {
          _selectedDrive = disks[0].driveLetter;
        }
      }
    } catch (e, stackTrace) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showError('加载磁盘信息失败: $e');
      }
    }
  }

  void _showError(String message) {
    SysToast.show(context, message, type: SysToastType.error);
  }

  void _showSuccess(String message) {
    SysToast.show(context, message, type: SysToastType.success);
  }

  Future<void> _findLargeFiles() async {
    setState(() {
      _isAnalyzing = true;
      _analyzeStatus = '正在搜索大文件..';
      _analyzeProgress = 0;
    });

    try {
      final files = await _diskAnalyzerService.findLargeFiles(
        '$_selectedDrive\\',
        10 * 1024 * 1024,
        progressCallback: (current, total, status) {
          if (mounted) {
            setState(() {
              _analyzeProgress = current;
              _analyzeTotal = total;
              _analyzeStatus = status;
            });
          }
        },
      );

      if (mounted) {
        setState(() {
          _largeFiles = files;
          _isAnalyzing = false;
        });
        _showSuccess('找到 ${files.length} 个大文件');
      }
    } catch (e, stackTrace) {
      if (mounted) {
        setState(() => _isAnalyzing = false);
        _showError('搜索大文件失败: $e');
      }
    }
  }

  Future<void> _findDuplicateFiles() async {
    setState(() {
      _isAnalyzing = true;
      _analyzeStatus = '正在查找重复文件...';
      _analyzeProgress = 0;
    });

    try {
      final duplicates = await _diskAnalyzerService.findDuplicateFiles(
        '$_selectedDrive\\',
        progressCallback: (current, total, status) {
          if (mounted) {
            setState(() {
              _analyzeProgress = current;
              _analyzeTotal = total;
              _analyzeStatus = status;
            });
          }
        },
      );

      if (mounted) {
        setState(() {
          _duplicateGroups = duplicates;
          _isAnalyzing = false;
        });
        _showSuccess('找到 ${duplicates.length} 组重复文件');
      }
    } catch (e, stackTrace) {
      if (mounted) {
        setState(() => _isAnalyzing = false);
        _showError('查找重复文件失败: $e');
      }
    }
  }

  Future<void> _analyzeFileTypes() async {
    setState(() {
      _isAnalyzing = true;
      _analyzeStatus = '正在分析文件类型...';
      _analyzeProgress = 0;
    });

    try {
      final distributions = await _diskAnalyzerService.analyzeFileTypes(
        '$_selectedDrive\\',
        progressCallback: (current, total, status) {
          if (mounted) {
            setState(() {
              _analyzeProgress = current;
              _analyzeTotal = total;
              _analyzeStatus = status;
            });
          }
        },
      );

      if (mounted) {
        setState(() {
          _fileTypeDistributions = distributions;
          _isAnalyzing = false;
        });
        _showSuccess('分析完成，找到 ${distributions.length} 种文件类型');
      }
    } catch (e, stackTrace) {
      if (mounted) {
        setState(() => _isAnalyzing = false);
        _showError('分析文件类型失败: $e');
      }
    }
  }

  Future<void> _analyzeDirectory(String path) async {
    setState(() {
      _isAnalyzing = true;
      _analyzeStatus = '正在分析目录...';
      _analyzeProgress = 0;
    });

    try {
      final _ = await _diskAnalyzerService.analyzeDirectory(
        path,
        progressCallback: (current, total, status) {
          if (mounted) {
            setState(() {
              _analyzeProgress = current;
              _analyzeTotal = total;
              _analyzeStatus = status;
            });
          }
        },
      );

      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });
        _showSuccess('鐩綍鍒嗘瀽瀹屾垚');
      }
    } catch (e, stackTrace) {
      if (mounted) {
        setState(() => _isAnalyzing = false);
        _showError('目录分析失败: $e');
      }
    }
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    if (bytes < 1024 * 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
    return '${(bytes / (1024 * 1024 * 1024 * 1024)).toStringAsFixed(2)} TB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('screen-disk-analyzer'),
      appBar: AppBar(
        title: const Text('磁盘分析'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '磁盘概览'),
            Tab(text: '大文件'),
            Tab(text: '重复文件'),
            Tab(text: '文件类型'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDiskOverviewTab(),
          _buildLargeFilesTab(),
          _buildDuplicateFilesTab(),
          _buildFileTypeTab(),
        ],
      ),
    );
  }

  Widget _buildDiskOverviewTab() {
    if (_isLoading) {
      return const Center(child: SysSkeleton());
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Text('选择磁盘: ',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: _selectedDrive,
                items: _disks.map((disk) {
                  return DropdownMenuItem(
                    value: disk.driveLetter,
                    child: Text(
                        '${disk.driveLetter} (${disk.name.isEmpty ? '本地磁盘' : disk.name})'),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedDrive = value);
                  }
                },
              ),
              const Spacer(),
              SysButton(
                onPressed: () => _analyzeDirectory('$_selectedDrive\\'),
                leadingIcon: const Icon(Icons.folder_special),
                label: '分析目录',
              ),
            ],
          ),
        ),
        if (_isAnalyzing) ...[
          SysProgress(
              value:
                  _analyzeTotal > 0 ? _analyzeProgress / _analyzeTotal : null),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(_analyzeStatus),
          ),
        ],
        Expanded(
          child: _disks.isEmpty
              ? const Center(child: Text('找不到磁盘信息'))
              : ListView.builder(
                  itemCount: _disks.length,
                  itemBuilder: (context, index) {
                    final disk = _disks[index];
                    final isSelected = disk.driveLetter == _selectedDrive;
                    return Card(
                      color: isSelected ? Colors.blue.shade50 : null,
                      margin: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  disk.driveLetter.startsWith('C')
                                      ? Icons.computer
                                      : Icons.storage,
                                  size: 32,
                                  color: Colors.blue,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${disk.driveLetter} (${disk.name.isEmpty ? '本地磁盘' : disk.name})',
                                        style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        '文件系统: ${disk.fileSystem}',
                                        style:
                                            const TextStyle(color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  flex: disk.usedSize > 0
                                      ? disk.usedSize.toInt()
                                      : 1,
                                  child: Semantics(
                                    identifier: 'disk_analyzer_bar_used',
                                  child: Semantics(
                                    identifier: 'disk_usage_bar_used',
                                    child: Container(
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: Colors.blue.shade100,
                                      borderRadius:
                                          const BorderRadius.horizontal(
                                              left: Radius.circular(4)),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '已用 ${disk.usagePercent.toStringAsFixed(1)}%',
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.blue.shade900),
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: disk.freeSize > 0
                                      ? disk.freeSize.toInt()
                                      : 1,
                                  child: Semantics(
                                    identifier: 'disk_analyzer_bar_free',
                                  child: Semantics(
                                    identifier: 'disk_usage_bar_free',
                                    child: Container(
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: Colors.green.shade100,
                                      borderRadius:
                                          const BorderRadius.horizontal(
                                              right: Radius.circular(4)),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '可用 ${_formatSize(disk.freeSize)}',
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.green.shade900),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('总容量: ${_formatSize(disk.totalSize)}'),
                                Text('已用: ${_formatSize(disk.usedSize)}'),
                                Text('可用: ${_formatSize(disk.freeSize)}'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildLargeFilesTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text('纾佺洏: $_selectedDrive',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              SysButton(
                onPressed: _isAnalyzing ? null : _findLargeFiles,
                leadingIcon: const Icon(Icons.search),
                label: '搜索大文件',
              ),
            ],
          ),
        ),
        if (_isAnalyzing) ...[
          SysProgress(
              value:
                  _analyzeTotal > 0 ? _analyzeProgress / _analyzeTotal : null),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(_analyzeStatus),
          ),
        ],
        Expanded(
          child: _largeFiles.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.file_copy, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('点击搜索按钮查找大于10MB的文件',
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _largeFiles.length,
                  itemBuilder: (context, index) {
                    final file = _largeFiles[index];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.insert_drive_file,
                            color: Colors.orange),
                        title: Text(file.name,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(file.path,
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text('大小: ${_formatSize(file.size)}',
                                style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                        trailing: Text(
                          '${file.modifiedTime.year}-${file.modifiedTime.month.toString().padLeft(2, '0')}',
                          style:
                              const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildDuplicateFilesTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text('纾佺洏: $_selectedDrive',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              SysButton(
                onPressed: _isAnalyzing ? null : _findDuplicateFiles,
                leadingIcon: const Icon(Icons.find_replace),
                label: '鏌ユ壘閲嶅',
              ),
            ],
          ),
        ),
        if (_isAnalyzing) ...[
          SysProgress(
              value:
                  _analyzeTotal > 0 ? _analyzeProgress / _analyzeTotal : null),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(_analyzeStatus),
          ),
        ],
        Expanded(
          child: _duplicateGroups.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.content_copy, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('点击查找按钮搜索重复文件',
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _duplicateGroups.length,
                  itemBuilder: (context, index) {
                    final group = _duplicateGroups[index];
                    return Card(
                      child: ExpansionTile(
                        leading: const Icon(Icons.group, color: Colors.red),
                        title: Text('重复文件组(${group.files.length}个文件)'),
                        subtitle: Text('每个文件大小: ${_formatSize(group.size)}'),
                        children: group.files.map((file) {
                          return ListTile(
                            leading: const Icon(Icons.insert_drive_file),
                            title: Text(file.name),
                            subtitle: Text(file.path),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFileTypeTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text('纾佺洏: $_selectedDrive',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              SysButton(
                onPressed: _isAnalyzing ? null : _analyzeFileTypes,
                leadingIcon: const Icon(Icons.pie_chart),
                label: '分析类型',
              ),
            ],
          ),
        ),
        if (_isAnalyzing) ...[
          SysProgress(
              value:
                  _analyzeTotal > 0 ? _analyzeProgress / _analyzeTotal : null),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(_analyzeStatus),
          ),
        ],
        Expanded(
          child: _fileTypeDistributions.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.insert_drive_file,
                          size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('点击分析按钮查看文件类型分布',
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _fileTypeDistributions.length,
                  itemBuilder: (context, index) {
                    final distribution = _fileTypeDistributions[index];
                    final percentage = distribution.totalSize > 0
                        ? (distribution.totalSize /
                                _fileTypeDistributions.fold(
                                    0, (sum, d) => sum + d.totalSize)) *
                            100
                        : 0.0;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Icon(_getFileTypeIcon(distribution.category)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    distribution.description,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    '${distribution.count} 个文件',
                                    style: const TextStyle(
                                        fontSize: 12, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  _formatSize(distribution.totalSize),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '${percentage.toStringAsFixed(1)}%',
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  IconData _getFileTypeIcon(FileTypeCategory category) {
    switch (category) {
      case FileTypeCategory.document:
        return Icons.description;
      case FileTypeCategory.image:
        return Icons.image;
      case FileTypeCategory.video:
        return Icons.movie;
      case FileTypeCategory.audio:
        return Icons.audiotrack;
      case FileTypeCategory.archive:
        return Icons.archive;
      case FileTypeCategory.executable:
        return Icons.play_circle;
      case FileTypeCategory.system:
        return Icons.settings;
      case FileTypeCategory.other:
        return Icons.insert_drive_file;
    }
  }
}
