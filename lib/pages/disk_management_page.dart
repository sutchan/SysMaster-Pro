/// : disk_management_page.dart
/// : 1.0.7
/// : 2025-11-30
/// : 
/// : Sut

import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import '../services/disk_analyzer_service.dart';
import '../services/system_info_service.dart';
import '../modules/log_manager.dart';
import '../models/disk_info.dart';

/// 
class DiskManagementPage extends StatefulWidget {
  const DiskManagementPage({super.key});

  @override
  State<DiskManagementPage> createState() => _DiskManagementPageState();
}

class _DiskManagementPageState extends State<DiskManagementPage> with SingleTickerProviderStateMixin {
  final DiskAnalyzerService _diskAnalyzerService = DiskAnalyzerService();
  final SystemInfoService _systemInfoService = SystemInfoService();
  
  // 
  late TabController _tabController;
  
  // 
  List<DiskInfo> _disks = [];
  // 
  DiskInfo? _selectedDisk;
  // 
  DirectorySizeInfo? _directoryAnalysisResult;
  // 
  List<LargeFile> _largeFiles = [];
  // 
  List<DuplicateFileGroup> _duplicateFileGroups = [];
  // 
  List<FileTypeDistribution> _fileTypeDistributions = [];
  
  // 
  bool _isAnalyzing = false;
  // 
  int _analysisProgress = 0;
  // 
  String _analysisStatus = '';
  
  // 100MB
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

  /// 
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
      await logManager.logError(': $e', 'DiskManagementPage');
    }
  }

  /// 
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

  /// 
  Future<void> _startDirectoryAnalysis() async {
    if (_selectedDisk == null || _isAnalyzing) {
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _analysisProgress = 0;
      _analysisStatus = '...';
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
        _analysisStatus = '';
      });
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _analysisStatus = ': $e';
      });
      final logManager = LogManager();
      await logManager.logError(': $e', 'DiskManagementPage');
    }
  }

  /// 
  Future<void> _startLargeFileSearch() async {
    if (_selectedDisk == null || _isAnalyzing) {
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _analysisProgress = 0;
      _analysisStatus = '...';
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
        _analysisStatus = '';
      });
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _analysisStatus = ': $e';
      });
      final logManager = LogManager();
      await logManager.logError(': $e', 'DiskManagementPage');
    }
  }

  /// 
  Future<void> _startDuplicateFileSearch() async {
    if (_selectedDisk == null || _isAnalyzing) {
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _analysisProgress = 0;
      _analysisStatus = '...';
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
        _analysisStatus = '';
      });
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _analysisStatus = ': $e';
      });
      final logManager = LogManager();
      await logManager.logError(': $e', 'DiskManagementPage');
    }
  }

  /// 
  Future<void> _startFileTypeAnalysis() async {
    if (_selectedDisk == null || _isAnalyzing) {
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _analysisProgress = 0;
      _analysisStatus = '...';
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
        _analysisStatus = '';
      });
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
        _analysisStatus = ': $e';
      });
      final logManager = LogManager();
      await logManager.logError(': $e', 'DiskManagementPage');
    }
  }

  /// 
  String _getFileCategoryName(FileTypeCategory category) {
    switch (category) {
      case FileTypeCategory.document:
        return '';
      case FileTypeCategory.image:
        return '';
      case FileTypeCategory.video:
        return '';
      case FileTypeCategory.audio:
        return '';
      case FileTypeCategory.archive:
        return '';
      case FileTypeCategory.executable:
        return '';
      case FileTypeCategory.system:
        return '';
      case FileTypeCategory.other:
        return '';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(''),
        elevation: 0,
        toolbarHeight: 48,
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: '', icon: Icon(Icons.storage)),
            Tab(text: '', icon: Icon(Icons.folder_open)),
            Tab(text: '', icon: Icon(Icons.file_download)),
            Tab(text: '', icon: Icon(Icons.copy_all)),
            Tab(text: '', icon: Icon(Icons.insert_drive_file)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '',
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
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${disk.driveLetter} ${disk.name}',
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    disk.fileSystem,
                                    style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          ': ${_formatFileSize(disk.totalSize)}',
                                          style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                                        ),
                                        Text(
                                          ': ${_formatFileSize(disk.usedSize)} (${disk.usagePercent.toStringAsFixed(1)}%)',
                                          style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                                        ),
                                        Text(
                                          ': ${_formatFileSize(disk.freeSize)}',
                                          style: TextStyle(fontSize: 14, color: Colors.grey[700]),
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
                                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                                        ),
                                        const SizedBox(height: 8),
                                        LinearProgressIndicator(
                                          value: disk.usagePercent / 100,
                                          backgroundColor: Colors.grey[200],
                                          valueColor: AlwaysStoppedAnimation<Color>(
                                            disk.usagePercent > 80 ? Colors.red : 
                                            disk.usagePercent > 60 ? Colors.orange : Colors.green,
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
          // 
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<DiskInfo>(
                        initialValue: _selectedDisk,
                        decoration: InputDecoration(
                          labelText: '',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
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
                      child: _isAnalyzing ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      ) : const Text(''),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_isAnalyzing) ...[
                  LinearProgressIndicator(
                    value: _analysisProgress / 100,
                    backgroundColor: Colors.grey[200],
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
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
                            ': ${_directoryAnalysisResult!.path}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            ': ${_formatFileSize(_directoryAnalysisResult!.size)}, : ${_directoryAnalysisResult!.fileCount}, : ${_directoryAnalysisResult!.subdirectoryCount}',
                            style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                          ),
                          const SizedBox(height: 16),
                          if (_directoryAnalysisResult!.children.isNotEmpty) ...[
                            const Text(
                              ':',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _directoryAnalysisResult!.children.length,
                              itemBuilder: (context, index) {
                                final child = _directoryAnalysisResult!.children[index];
                                final percentage = (child.size / _directoryAnalysisResult!.size) * 100;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            path.basename(child.path),
                                            style: const TextStyle(fontSize: 14),
                                          ),
                                          Text(
                                            '${_formatFileSize(child.size)} (${percentage.toStringAsFixed(1)}%)',
                                            style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                                          ),
                                        ],
                                      ),
                                      LinearProgressIndicator(
                                        value: percentage / 100,
                                        backgroundColor: Colors.grey[200],
                                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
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
          // 
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<DiskInfo>(
                        initialValue: _selectedDisk,
                        decoration: InputDecoration(
                          labelText: '',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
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
                      child: _isAnalyzing ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      ) : const Text(''),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_isAnalyzing) ...[
                  LinearProgressIndicator(
                    value: _analysisProgress / 100,
                    backgroundColor: Colors.grey[200],
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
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
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  file.name,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  file.path,
                                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      ': ${_formatFileSize(file.size)}',
                                      style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                                    ),
                                    Text(
                                      ': ${file.modifiedTime.toString().substring(0, 19)}',
                                      style: TextStyle(fontSize: 14, color: Colors.grey[700]),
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
          // 
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<DiskInfo>(
                        initialValue: _selectedDisk,
                        decoration: InputDecoration(
                          labelText: '',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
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
                      child: _isAnalyzing ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      ) : const Text(''),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_isAnalyzing) ...[
                  LinearProgressIndicator(
                    value: _analysisProgress / 100,
                    backgroundColor: Colors.grey[200],
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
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
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ' (: ${_formatFileSize(group.size)}, : ${group.files.length})',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            file.name,
                                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                                          ),
                                          Text(
                                            file.path,
                                            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                                          ),
                                          Text(
                                            ': ${file.modifiedTime.toString().substring(0, 19)}',
                                            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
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
          // 
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<DiskInfo>(
                        initialValue: _selectedDisk,
                        decoration: InputDecoration(
                          labelText: '',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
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
                      child: _isAnalyzing ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      ) : const Text(''),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (_isAnalyzing) ...[
                  LinearProgressIndicator(
                    value: _analysisProgress / 100,
                    backgroundColor: Colors.grey[200],
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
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
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _getFileCategoryName(distribution.category),
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      ': ${distribution.count}',
                                      style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                                    ),
                                    Text(
                                      ': ${_formatFileSize(distribution.totalSize)}',
                                      style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                //  FileTypeDistribution  percentage 
                                Text(
                                  ': ${distribution.extension}',
                                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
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