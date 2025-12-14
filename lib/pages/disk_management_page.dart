/ 文件鍚? disk_management_page.dart
// 版本: 1.0.8
// 更新日期: 2025-12-04
// 作者? Sut
// 描述: SysMaster-Pro 模块
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import '../services/disk_analyzer_service.dart';
import '../services/system_info_service.dart';
import '../modules/log_manager.dart';
import '../models/disk_info.dart';
// 磁盘绠＄悊页面
class DiskManagementPage extends StatefulWidget {
  const DiskManagementPage({super.key});
  @override
  State<DiskManagementPage> createState() => _DiskManagementPageState();
}
class _DiskManagementPageState extends State<DiskManagementPage>
    with SingleTickerProviderStateMixin {
  final DiskAnalyzerService _diskAnalyzerService = DiskAnalyzerService();
  final SystemInfoService _systemInfoService = SystemInfoService();
  // 鏍囩鎺у埗器
  late TabController _tabController;
  // 磁盘鍒楄〃
  List<DiskInfo> _disks = [];
  // 閫変腑鐨勭鐩?
  DiskInfo? _selectedDisk;
  // 鐩綍分析结果
  DirectorySizeInfo? _directoryAnalysisResult;
  // 澶ф枃浠跺垪琛?
  List<LargeFile> _largeFiles = [];
  // 閲嶅文件缁勫垪琛?
  List<DuplicateFileGroup> _duplicateFileGroups = [];
  // 文件绫诲瀷鍒嗗竷
  List<FileTypeDistribution> _fileTypeDistributions = [];
  // 分析状态
  bool _isAnalyzing = false;
  // 分析杩涘害
  int _analysisProgress = 0;
  // 分析鐘舵€佹秷鎭?
  String _analysisStatus = '';
  // 澶ф枃浠舵渶灏忓ぇ灏忥紙榛樿100MB锛?
  final int _largeFileMinSize = 100 * 1024 * 1024;
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _loadDisks();
  }
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
  // 加载磁盘鍒楄〃
  Future<void> _loadDisks() async {
    try {
      final disks = await _systemInfoService.getDisks();
      setState(() {
        _disks = disks;
        if (disks.isNotEmpty) {
          _selectedDisk = disks.first;
        }
      });
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('加载磁盘鍒楄〃错误: $e', 'DiskManagementPage');
    }
  }
  // 鏍煎紡鍖栨枃浠跺ぇ灏?
  String _formatFileSize(int size) {
    if (size < 1024) {
      return '$size B';
    } else if (size < 1024 * 1024) {
      return '${(size / 1024).toStringAsFixed(2)} KB';
    } else if (size < 1024 * 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }
  // 寮€濮嬬洰褰曞垎鏋?
  Future<void> _startDirectoryAnalysis() async {
    if (_selectedDisk == null || _isAnalyzing) {
      return;
    }
    setState(() {
      _isAnalyzing = true;
      _analysisProgress = 0;
      _analysisStatus = '姝ｅ湪鍑嗗分析...';
      _directoryAnalysisResult = null;
    });
    try {
      final result = await _diskAnalyzerService.analyzeDirectory(
        _selectedDisk!.driveLetter,
        progressCallback: (current, total, status) {
          setState(() {
            _analysisProgress = total > 0 ? (current * 100) ~/ total : 0;
            _analysisStatus = status;
          });
        },
      );
      setState(() {
        _directoryAnalysisResult = result;
        _isAnalyzing = false;
        _analysisStatus = '分析瀹屾垚';
      });
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _analysisStatus = '分析错误: $e';
      });
      final logManager = LogManager();
      await logManager.logError('鐩綍分析错误: $e', 'DiskManagementPage');
    }
  }
  // 寮€濮嬪ぇ文件鏌ユ壘
  Future<void> _startLargeFileSearch() async {
    if (_selectedDisk == null || _isAnalyzing) {
      return;
    }
    setState(() {
      _isAnalyzing = true;
      _analysisProgress = 0;
      _analysisStatus = '姝ｅ湪鍑嗗鏌ユ壘澶ф枃浠?..';
      _largeFiles = [];
    });
    try {
      final result = await _diskAnalyzerService.findLargeFiles(
        _selectedDisk!.driveLetter,
        _largeFileMinSize,
        progressCallback: (current, total, status) {
          setState(() {
            _analysisProgress = total > 0 ? (current * 100) ~/ total : 0;
            _analysisStatus = status;
          });
        },
      );
      setState(() {
        _largeFiles = result;
        _isAnalyzing = false;
        _analysisStatus = '鏌ユ壘瀹屾垚';
      });
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _analysisStatus = '鏌ユ壘错误: $e';
      });
      final logManager = LogManager();
      await logManager.logError('澶ф枃浠舵煡鎵惧け璐? $e', 'DiskManagementPage');
    }
  }
  // 寮€濮嬮噸澶嶆枃浠舵煡鎵?
  Future<void> _startDuplicateFileSearch() async {
    if (_selectedDisk == null || _isAnalyzing) {
      return;
    }
    setState(() {
      _isAnalyzing = true;
      _analysisProgress = 0;
      _analysisStatus = '姝ｅ湪鍑嗗鏌ユ壘閲嶅文件...';
      _duplicateFileGroups = [];
    });
    try {
      final result = await _diskAnalyzerService.findDuplicateFiles(
        _selectedDisk!.driveLetter,
        progressCallback: (current, total, status) {
          setState(() {
            _analysisProgress = total > 0 ? (current * 100) ~/ total : 0;
            _analysisStatus = status;
          });
        },
      );
      setState(() {
        _duplicateFileGroups = result;
        _isAnalyzing = false;
        _analysisStatus = '鏌ユ壘瀹屾垚';
      });
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _analysisStatus = '鏌ユ壘错误: $e';
      });
      final logManager = LogManager();
      await logManager.logError('閲嶅文件鏌ユ壘错误: $e', 'DiskManagementPage');
    }
  }
  // 寮€濮嬫枃浠剁被鍨嬪垎鏋?
  Future<void> _startFileTypeAnalysis() async {
    if (_selectedDisk == null || _isAnalyzing) {
      return;
    }
    setState(() {
      _isAnalyzing = true;
      _analysisProgress = 0;
      _analysisStatus = '姝ｅ湪鍑嗗分析文件绫诲瀷...';
      _fileTypeDistributions = [];
    });
    try {
      final result = await _diskAnalyzerService.analyzeFileTypes(
        _selectedDisk!.driveLetter,
        progressCallback: (current, total, status) {
          setState(() {
            _analysisProgress = total > 0 ? (current * 100) ~/ total : 0;
            _analysisStatus = status;
          });
        },
      );
      setState(() {
        _fileTypeDistributions = result;
        _isAnalyzing = false;
        _analysisStatus = '分析瀹屾垚';
      });
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _analysisStatus = '分析错误: $e';
      });
      final logManager = LogManager();
      await logManager.logError('文件绫诲瀷分析错误: $e', 'DiskManagementPage');
    }
  }
  // 鑾峰彇文件鍒嗙被鍚嶇О
  String _getFileCategoryName(FileTypeCategory category) {
    switch (category) {
      case FileTypeCategory.document:
        return '鏂囨。';
      case FileTypeCategory.image:
        return '鍥剧墖';
      case FileTypeCategory.video:
        return '瑙嗛';
      case FileTypeCategory.audio:
        return '闊抽';
      case FileTypeCategory.archive:
        return '鍘嬬缉鍖?;
      case FileTypeCategory.executable:
        return '鍙墽琛屾枃浠?;
      case FileTypeCategory.system:
        return '系统文件';
      case FileTypeCategory.other:
        return '鍏朵粬文件';
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('磁盘绠＄悊'),
        elevation: 0,
        toolbarHeight: 48,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: '磁盘姒傝', icon: Icon(Icons.storage)),
            Tab(text: '鐩綍分析', icon: Icon(Icons.folder_open)),
            Tab(text: '澶ф枃浠舵煡鎵?, icon: Icon(Icons.file_download)),
            Tab(text: '閲嶅文件', icon: Icon(Icons.copy_all)),
            Tab(text: '文件绫诲瀷', icon: Icon(Icons.insert_drive_file)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 磁盘姒傝
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '磁盘姒傝',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount: _disks.length,
                    itemBuilder: (context, index) {
                      final disk = _disks[index];
                      return Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${disk.driveLetter} ${disk.name}',
                                    style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    disk.fileSystem,
                                    style: TextStyle(
                                        fontSize: 14, color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '鎬诲閲? ${_formatFileSize(disk.totalSize)}',
                                          style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.grey[700]),
                                        ),
                                        Text(
                                          '宸蹭娇鐢? ${_formatFileSize(disk.usedSize)} (${disk.usagePercent.toStringAsFixed(1)}%)',
                                          style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.grey[700]),
                                        ),
                                        Text(
                                          '鍙敤: ${_formatFileSize(disk.freeSize)}',
                                          style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.grey[700]),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  SizedBox(
                                    width: 120,
                                    child: Column(
                                      children: [
                                        Text(
                                          '${disk.usagePercent.toStringAsFixed(1)}%',
                                          style: const TextStyle(
                                              fontSize: 24,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 8),
                                        LinearProgressIndicator(
                                          value: disk.usagePercent / 100,
                                          backgroundColor: Colors.grey[200],
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            disk.usagePercent > 80
                                                ? Colors.red
                                                : disk.usagePercent > 60
                                                    ? Colors.orange
                                                    : Colors.green,
                                          ),
                                          minHeight: 10,
                                        ),
                                      ],
                                    ),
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
            ),
          ),
          // 鐩綍分析
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '鐩綍分析',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<DiskInfo>(
                        initialValue: _selectedDisk,
                        decoration: InputDecoration(
                          labelText: '閫夋嫨磁盘',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        items: _disks.map((disk) {
                          return DropdownMenuItem<DiskInfo>(
                            value: disk,
                            child: Text('${disk.driveLetter} ${disk.name}'),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedDisk = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _startDirectoryAnalysis,
                      child: _isAnalyzing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('寮€濮嬪垎鏋?),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_isAnalyzing) ...[
                  LinearProgressIndicator(
                    value: _analysisProgress / 100,
                    backgroundColor: Colors.grey[200],
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.blue),
                    minHeight: 8,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$_analysisStatus ($_analysisProgress%)',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 16),
                ],
                if (_directoryAnalysisResult != null) ...[
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '鐩綍: ${_directoryAnalysisResult!.path}',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '鎬诲ぇ灏? ${_formatFileSize(_directoryAnalysisResult!.size)}, 文件鏁? ${_directoryAnalysisResult!.fileCount}, 瀛愮洰褰曟暟: ${_directoryAnalysisResult!.subdirectoryCount}',
                            style: TextStyle(
                                fontSize: 14, color: Colors.grey[700]),
                          ),
                          const SizedBox(height: 16),
                          if (_directoryAnalysisResult!
                              .children.isNotEmpty) ...[
                            const Text(
                              '瀛愮洰褰曞ぇ灏忓垎甯?',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount:
                                  _directoryAnalysisResult!.children.length,
                              itemBuilder: (context, index) {
                                final child =
                                    _directoryAnalysisResult!.children[index];
                                final percentage = (child.size /
                                        _directoryAnalysisResult!.size) *
                                    100;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            path.basename(child.path),
                                            style:
                                                const TextStyle(fontSize: 14),
                                          ),
                                          Text(
                                            '${_formatFileSize(child.size)} (${percentage.toStringAsFixed(1)}%)',
                                            style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.grey[700]),
                                          ),
                                        ],
                                      ),
                                      LinearProgressIndicator(
                                        value: percentage / 100,
                                        backgroundColor: Colors.grey[200],
                                        valueColor:
                                            const AlwaysStoppedAnimation<Color>(
                                                Colors.blue),
                                        minHeight: 6,
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          // 澶ф枃浠舵煡鎵?
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '澶ф枃浠舵煡鎵?,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<DiskInfo>(
                        initialValue: _selectedDisk,
                        decoration: InputDecoration(
                          labelText: '閫夋嫨磁盘',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        items: _disks.map((disk) {
                          return DropdownMenuItem<DiskInfo>(
                            value: disk,
                            child: Text('${disk.driveLetter} ${disk.name}'),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedDisk = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _startLargeFileSearch,
                      child: _isAnalyzing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('鏌ユ壘'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_isAnalyzing) ...[
                  LinearProgressIndicator(
                    value: _analysisProgress / 100,
                    backgroundColor: Colors.grey[200],
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.blue),
                    minHeight: 8,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$_analysisStatus ($_analysisProgress%)',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 16),
                ],
                if (_largeFiles.isNotEmpty) ...[
                  Expanded(
                    child: ListView.builder(
                      itemCount: _largeFiles.length,
                      itemBuilder: (context, index) {
                        final file = _largeFiles[index];
                        return Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  file.name,
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  file.path,
                                  style: TextStyle(
                                      fontSize: 14, color: Colors.grey[600]),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '澶у皬: ${_formatFileSize(file.size)}',
                                      style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[700]),
                                    ),
                                    Text(
                                      '淇敼时间: ${file.modifiedTime.toString().substring(0, 19)}',
                                      style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[700]),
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
              ],
            ),
          ),
          // 閲嶅文件
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '閲嶅文件鏌ユ壘',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<DiskInfo>(
                        initialValue: _selectedDisk,
                        decoration: InputDecoration(
                          labelText: '閫夋嫨磁盘',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        items: _disks.map((disk) {
                          return DropdownMenuItem<DiskInfo>(
                            value: disk,
                            child: Text('${disk.driveLetter} ${disk.name}'),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedDisk = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _startDuplicateFileSearch,
                      child: _isAnalyzing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('鏌ユ壘'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_isAnalyzing) ...[
                  LinearProgressIndicator(
                    value: _analysisProgress / 100,
                    backgroundColor: Colors.grey[200],
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.blue),
                    minHeight: 8,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$_analysisStatus ($_analysisProgress%)',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 16),
                ],
                if (_duplicateFileGroups.isNotEmpty) ...[
                  Expanded(
                    child: ListView.builder(
                      itemCount: _duplicateFileGroups.length,
                      itemBuilder: (context, index) {
                        final group = _duplicateFileGroups[index];
                        return Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '閲嶅文件缁?(澶у皬: ${_formatFileSize(group.size)}, 鏁伴噺: ${group.files.length})',
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 12),
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: group.files.length,
                                  itemBuilder: (context, fileIndex) {
                                    final file = group.files[fileIndex];
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            file.name,
                                            style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500),
                                          ),
                                          Text(
                                            file.path,
                                            style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.grey[600]),
                                          ),
                                          Text(
                                            '淇敼时间: ${file.modifiedTime.toString().substring(0, 19)}',
                                            style: TextStyle(
                                                fontSize: 13,
                                                color: Colors.grey[600]),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          // 文件绫诲瀷分析
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '文件绫诲瀷分析',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<DiskInfo>(
                        initialValue: _selectedDisk,
                        decoration: InputDecoration(
                          labelText: '閫夋嫨磁盘',
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        items: _disks.map((disk) {
                          return DropdownMenuItem<DiskInfo>(
                            value: disk,
                            child: Text('${disk.driveLetter} ${disk.name}'),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedDisk = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _startFileTypeAnalysis,
                      child: _isAnalyzing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('分析'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_isAnalyzing) ...[
                  LinearProgressIndicator(
                    value: _analysisProgress / 100,
                    backgroundColor: Colors.grey[200],
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.blue),
                    minHeight: 8,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$_analysisStatus ($_analysisProgress%)',
                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 16),
                ],
                if (_fileTypeDistributions.isNotEmpty) ...[
                  Expanded(
                    child: ListView.builder(
                      itemCount: _fileTypeDistributions.length,
                      itemBuilder: (context, index) {
                        final distribution = _fileTypeDistributions[index];
                        return Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _getFileCategoryName(distribution.category),
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '文件鏁伴噺: ${distribution.count}',
                                      style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[700]),
                                    ),
                                    Text(
                                      '鎬诲ぇ灏? ${_formatFileSize(distribution.totalSize)}',
                                      style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.grey[700]),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '鎵╁睍鍚? ${distribution.extension}',
                                  style: TextStyle(
                                      fontSize: 14, color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
