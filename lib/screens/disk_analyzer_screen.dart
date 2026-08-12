// lib/screens/disk_analyzer_screen.dart v1.6.3
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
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
    final l10n = AppLocalizations.of(context)!;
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
        _showError(l10n.diskLoadFailed(e.toString()));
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
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isAnalyzing = true;
      _analyzeStatus = l10n.searchingLargeFiles;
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
        _showSuccess(l10n.foundLargeFiles(files.length));
      }
    } catch (e, stackTrace) {
      if (mounted) {
        setState(() => _isAnalyzing = false);
        _showError(l10n.searchLargeFilesFailed(e.toString()));
      }
    }
  }

  Future<void> _findDuplicateFiles() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isAnalyzing = true;
      _analyzeStatus = l10n.findingDuplicates;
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
        _showSuccess(l10n.foundDuplicates(duplicates.length));
      }
    } catch (e, stackTrace) {
      if (mounted) {
        setState(() => _isAnalyzing = false);
        _showError(l10n.findDuplicatesFailed(e.toString()));
      }
    }
  }

  Future<void> _analyzeFileTypes() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isAnalyzing = true;
      _analyzeStatus = l10n.analyzingTypes;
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
        _showSuccess(l10n.analysisCompleteTypes(distributions.length));
      }
    } catch (e, stackTrace) {
      if (mounted) {
        setState(() => _isAnalyzing = false);
        _showError(l10n.analyzeTypesFailed(e.toString()));
      }
    }
  }

  Future<void> _analyzeDirectory(String path) async {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isAnalyzing = true;
      _analyzeStatus = l10n.analyzingDirectories;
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
        _showSuccess(l10n.directoryAnalysisComplete);
      }
    } catch (e, stackTrace) {
      if (mounted) {
        setState(() => _isAnalyzing = false);
        _showError(l10n.directoryAnalysisFailed(e.toString()));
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
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      key: const Key('screen-disk-analyzer'),
      appBar: AppBar(
        title: Text(l10n.diskAnalysis),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.diskOverview),
            Tab(text: l10n.largeFiles),
            Tab(text: l10n.duplicateFiles),
            Tab(text: l10n.fileTypes),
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
    final l10n = AppLocalizations.of(context)!;
    if (_isLoading) {
      return const Center(child: SysSkeleton());
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text(l10n.selectDisk,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: _selectedDrive,
                items: _disks.map((disk) {
                  return DropdownMenuItem(
                    value: disk.driveLetter,
                    child: Text(
                        '${disk.driveLetter} (${disk.name.isEmpty ? l10n.localDisk : disk.name})'),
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
                label: l10n.analyzeDirectory,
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
              ? const Center(child: Text(l10n.noDiskInfo))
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
                                        '${disk.driveLetter} (${disk.name.isEmpty ? l10n.localDisk : disk.name})',
                                        style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        '${l10n.fileSystem}: ${disk.fileSystem}',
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
                                        '${l10n.used} ${disk.usagePercent.toStringAsFixed(1)}%',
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
                                        '${l10n.free} ${_formatSize(disk.freeSize)}',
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
                                Text('${l10n.totalCapacity}: ${_formatSize(disk.totalSize)}'),
                                Text('${l10n.used}: ${_formatSize(disk.usedSize)}'),
                                Text('${l10n.free}: ${_formatSize(disk.freeSize)}'),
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
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text('${l10n.diskColon}$_selectedDrive',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              SysButton(
                onPressed: _isAnalyzing ? null : _findLargeFiles,
                leadingIcon: const Icon(Icons.search),
                label: l10n.searchLargeFiles,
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
                    children: [
                      const Icon(Icons.file_copy, size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      Text(l10n.clickToSearchLargeFiles,
                          style: const TextStyle(color: Colors.grey)),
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
                            Text('${l10n.size}: ${_formatSize(file.size)}',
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
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text('${l10n.diskColon}$_selectedDrive',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              SysButton(
                onPressed: _isAnalyzing ? null : _findDuplicateFiles,
                leadingIcon: const Icon(Icons.find_replace),
                label: l10n.findDuplicates,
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
                    children: [
                      const Icon(Icons.content_copy, size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      Text(l10n.clickToFindDuplicates,
                          style: const TextStyle(color: Colors.grey)),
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
                        title: Text(l10n.duplicateFileGroup(group.files.length)),
                        subtitle: Text('${l10n.eachFileSize}${_formatSize(group.size)}'),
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
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text('${l10n.diskColon}$_selectedDrive',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const Spacer(),
              SysButton(
                onPressed: _isAnalyzing ? null : _analyzeFileTypes,
                leadingIcon: const Icon(Icons.pie_chart),
                label: l10n.analyzeTypes,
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
                    children: [
                      const Icon(Icons.insert_drive_file,
                          size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      Text(l10n.clickToAnalyzeTypes,
                          style: const TextStyle(color: Colors.grey)),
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
                                    l10n.countFiles(distribution.count),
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
