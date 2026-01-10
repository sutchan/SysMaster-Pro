// 鏂囦欢: system_cleanup_screen.dart
// 鐗堟湰: 1.0.1
// 鏇存柊鏃ユ湡: 2025-12-28 10:30
// 浣滆€? Sut
// 鎻忚堪: 绯荤粺娓呯悊灞忓箷缁勪欢锛屾彁渚涚郴缁熷瀮鍦炬枃浠舵壂鎻忓拰娓呯悊鍔熻兘
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/models/system_cleanup.dart';
import 'package:sysmaster_pro/modules/system_cleanup_impl.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';

typedef ProgressCallback = void Function(int current, int total, String status);

class SystemCleanupScreen extends StatefulWidget {
  const SystemCleanupScreen({super.key});

  @override
  SystemCleanupScreenState createState() => SystemCleanupScreenState();
}

class SystemCleanupScreenState extends State<SystemCleanupScreen> {
  final SystemCleanupImpl _cleanupService = SystemCleanupImpl();
  final LogManager _logManager = LogManager();

  int _scanProgress = 0;
  int _cleanupProgress = 0;
  bool _isScanning = false;
  bool _isCleaning = false;
  String _progressMessage = '';
  List<JunkFile> _junkFiles = [];
  bool _scanCompleted = false;
  Set<JunkType> _selectedTypes = {};
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeService();
  }

  Future<void> _initializeService() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      _cleanupService.setProgressCallback((progress) {
        if (mounted) {
          setState(() {
            _cleanupProgress = (progress * 100).toInt();
          });
        }
      });
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = '鍒濆鍖栨竻鐞嗘湇鍔″け璐? $e';
      });
      await _logManager.logError(
          'Failed to initialize cleanup service: $e', 'SystemCleanupScreen');
    }
  }

  Future<void> _startScan() async {
    setState(() {
      _isScanning = true;
      _scanProgress = 0;
      _progressMessage = '姝ｅ湪鎵弿鍨冨溇鏂囦欢...';
      _junkFiles = [];
      _scanCompleted = false;
      _errorMessage = null;
      _selectedTypes = {};
    });

    try {
      final junkTypes =
          JunkType.values.where((type) => type != JunkType.recycleBin).toList();
      final junkFiles = await _cleanupService.scanJunkFiles(junkTypes);
      setState(() {
        _junkFiles = junkFiles;
        _isScanning = false;
        _scanCompleted = true;
        _progressMessage = '扫描完成，发现 ${junkFiles.length} 个垃圾文件';

        _selectedTypes =
            Set.from(JunkType.values.where((t) => t != JunkType.recycleBin));
      });

      await _logManager.logInfo(
          'Scan completed, found ${junkFiles.length} junk files',
          'SystemCleanupScreen');
    } catch (e) {
      setState(() {
        _isScanning = false;
        _errorMessage = '鎵弿澶辫触: $e';
      });
      await _logManager.logError(
          'Failed to scan junk files: $e', 'SystemCleanupScreen');
    }
  }

  Future<void> _startCleanup() async {
    if (_selectedTypes.isEmpty) {
      setState(() {
        _errorMessage = '璇烽€夋嫨瑕佹竻鐞嗙殑鍨冨溇绫诲瀷';
      });
      return;
    }

    setState(() {
      _isCleaning = true;
      _cleanupProgress = 0;
      _progressMessage = '姝ｅ湪娓呯悊...';
      _errorMessage = null;
    });

    try {
      final filesToClean =
          _junkFiles.where((f) => _selectedTypes.contains(f.type)).toList();
      final result = await _cleanupService.cleanupJunkFiles(filesToClean);

      setState(() {
        _isCleaning = false;
        _progressMessage = '娓呯悊瀹屾垚';
      });

      await _logManager.logInfo(
          'Cleanup completed, freed ${_formatBytes(result.freedSpace)}',
          'SystemCleanupScreen');

      if (mounted) {
        _showCleanupResultDialog(result);
      }
    } catch (e) {
      setState(() {
        _isCleaning = false;
        _errorMessage = '娓呯悊澶辫触: $e';
      });
      await _logManager.logError(
          'Failed to cleanup junk files: $e', 'SystemCleanupScreen');
    }
  }

  void _showCleanupResultDialog(CleanupResult result) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('清理完成'),
        content: SingleChildScrollView(
          child: ListBody(
            children: [
              Text('成功清理 ${result.successCount} 个文件'),
              Text('释放空间: ${_formatBytes(result.freedSpace)}'),
              Text('耗时: ${result.duration.inSeconds} 秒'),
              if (result.failedCount > 0) ...[
                const SizedBox(height: 8),
                Text(
                  '失败 ${result.failedCount} 个文件',
                  style: TextStyle(color: Colors.red[700]),
                ),
              ],
              if (result.errors.isNotEmpty) ...[
                const SizedBox(height: 8),
                const Text('閿欒淇℃伅:'),
                ...result.errors.take(5).map((e) => Text('- $e',
                    style: TextStyle(color: Colors.red[600], fontSize: 12))),
                if (result.errors.length > 5) ...[
                  Text('... 共 ${result.errors.length} 个错误',
                      style: TextStyle(color: Colors.red[600], fontSize: 12)),
                ],
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('纭畾'),
          ),
        ],
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';

    const k = 1024;
    final units = ['B', 'KB', 'MB', 'GB', 'TB'];
    final i = (math.log(bytes.abs().toDouble()) / math.log(k)).floor();

    return '${(bytes.abs() / math.pow(k, i)).toStringAsFixed(2)} ${units[i]}';
  }

  String _getJunkTypeName(JunkType type) {
    switch (type) {
      case JunkType.temporaryFiles:
        return '临时文件';
      case JunkType.cacheFiles:
        return '缓存文件';
      case JunkType.logFiles:
        return '鏃ュ織鏂囦欢';
      case JunkType.recycleBin:
        return '回收站';
      case JunkType.browserCache:
        return '浏览器缓存';
      case JunkType.windowsUpdateTemp:
        return '绯荤粺鏇存柊涓存椂鏂囦欢';
      case JunkType.appTempFiles:
        return '搴旂敤绋嬪簭涓存椂鏂囦欢';
      case JunkType.diagnosticLogs:
        return '璇婃柇鏃ュ織';
      case JunkType.eventLogs:
        return '浜嬩欢鏃ュ織';
      case JunkType.downloadCache:
        return '涓嬭浇缂撳瓨';
    }
  }

  IconData _getJunkTypeIcon(JunkType type) {
    switch (type) {
      case JunkType.temporaryFiles:
        return Icons.archive;
      case JunkType.cacheFiles:
        return Icons.storage;
      case JunkType.logFiles:
        return Icons.description;
      case JunkType.recycleBin:
        return Icons.delete;
      case JunkType.browserCache:
        return Icons.web;
      case JunkType.windowsUpdateTemp:
        return Icons.system_update;
      case JunkType.appTempFiles:
        return Icons.apps;
      case JunkType.diagnosticLogs:
        return Icons.analytics;
      case JunkType.eventLogs:
        return Icons.event_note;
      case JunkType.downloadCache:
        return Icons.download;
    }
  }

  ({int count, int size}) _getSelectedStats() {
    int count = 0;
    int size = 0;

    for (final file in _junkFiles) {
      if (_selectedTypes.contains(file.type)) {
        count++;
        size += file.size;
      }
    }

    return (count: count, size: size);
  }

  Color _getJunkTypeColor(JunkType type) {
    final colors = {
      JunkType.temporaryFiles: Colors.blue,
      JunkType.cacheFiles: Colors.cyan,
      JunkType.logFiles: Colors.grey,
      JunkType.recycleBin: Colors.orange,
      JunkType.browserCache: Colors.purple,
      JunkType.windowsUpdateTemp: Colors.teal,
      JunkType.appTempFiles: Colors.indigo,
      JunkType.diagnosticLogs: Colors.amber,
      JunkType.eventLogs: Colors.brown,
      JunkType.downloadCache: Colors.pink,
    };
    return colors[type] ?? Colors.grey;
  }

  void _toggleTypeSelection(JunkType type) {
    setState(() {
      if (_selectedTypes.contains(type)) {
        _selectedTypes.remove(type);
      } else {
        _selectedTypes.add(type);
      }
    });
  }

  void _selectAllTypes() {
    setState(() {
      _selectedTypes =
          Set.from(JunkType.values.where((t) => t != JunkType.recycleBin));
    });
  }

  void _deselectAllTypes() {
    setState(() {
      _selectedTypes.clear();
    });
  }

  Widget _buildProgressIndicator() {
    return Column(
      children: [
        if (_isScanning || _isCleaning) ...[
          LinearProgressIndicator(
            value: _isScanning ? _scanProgress / 100 : _cleanupProgress / 100,
            minHeight: 8,
            backgroundColor: Colors.grey[200],
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
          ),
          const SizedBox(height: 8),
          Text(
            _progressMessage,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
          Text(
            '${_isScanning ? _scanProgress : _cleanupProgress}%',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 24,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _isScanning || _isCleaning ? null : _startScan,
            icon: const Icon(Icons.search),
            label: const Text('扫描垃圾文件'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _isScanning || _isCleaning || _junkFiles.isEmpty
                ? null
                : _startCleanup,
            icon: const Icon(Icons.cleaning_services),
            label: const Text('开始清理'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _junkFiles.isEmpty ? Colors.grey : Colors.green,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildScanSummary() {
    final stats = _getSelectedStats();
    final totalBytes = _junkFiles.fold<int>(0, (sum, f) => sum + f.size);

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '扫描结果摘要',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                TextButton(
                  onPressed: _scanCompleted ? _startScan : null,
                  child: const Text('重新扫描'),
                ),
              ],
            ),
            const Divider(),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '总文件数',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '${_junkFiles.length}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '总大小',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        _formatBytes(totalBytes),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '选中清理',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '${stats.count} 个 (${_formatBytes(stats.size)})',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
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
  }

  Widget _buildTypeSelectionList() {
    final typeGroups = <JunkType, List<JunkFile>>{};
    for (final file in _junkFiles) {
      typeGroups.putIfAbsent(file.type, () => []).add(file);
    }

    final sortedTypes = typeGroups.entries.toList()
      ..sort((a, b) => b.value.length.compareTo(a.value.length));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '选择清理类型',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Row(
                children: [
                  TextButton(
                    onPressed: _selectAllTypes,
                    child: const Text('全选'),
                  ),
                  TextButton(
                    onPressed: _deselectAllTypes,
                    child: const Text('全不选'),
                  ),
                ],
              ),
            ],
          ),
        ),
        ...sortedTypes.map((entry) {
          final type = entry.key;
          final files = entry.value;
          final totalSize = files.fold<int>(0, (sum, f) => sum + f.size);
          final isSelected = _selectedTypes.contains(type);
          final typeColor = _getJunkTypeColor(type);

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            elevation: isSelected ? 2 : 0,
            color: isSelected ? typeColor.withValues(alpha: 0.1) : Colors.white,
            child: InkWell(
              onTap: () => _toggleTypeSelection(type),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Checkbox(
                      value: isSelected,
                      onChanged: (_) => _toggleTypeSelection(type),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      _getJunkTypeIcon(type),
                      color: typeColor,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getJunkTypeName(type),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${files.length} 涓枃浠?(${_formatBytes(totalSize)})',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      isSelected
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: isSelected ? typeColor : Colors.grey[400],
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildErrorMessage() {
    if (_errorMessage == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.error, color: Colors.red[700]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _errorMessage!,
              style: TextStyle(color: Colors.red[700]),
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _errorMessage = null),
            icon: Icon(Icons.close, color: Colors.red[700]),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('绯荤粺娓呯悊'),
        actions: [
          IconButton(
            onPressed: _isScanning || _isCleaning ? null : _startScan,
            icon: const Icon(Icons.refresh),
            tooltip: '閲嶆柊鎵弿',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildProgressIndicator(),
                _buildErrorMessage(),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_scanCompleted) ...[
                          _buildScanSummary(),
                          _buildTypeSelectionList(),
                          const SizedBox(height: 16),
                        ],
                      ],
                    ),
                  ),
                ),
                if (_scanCompleted)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.2),
                          blurRadius: 4,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: _buildActionButtons(),
                  ),
              ],
            ),
    );
  }
}
