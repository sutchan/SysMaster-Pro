// 文件: system_cleanup_screen.dart
// 版本: 1.0.0
// 更新日期: 2025-12-27 16:00
// 作者: Sut
// 描述: 系统清理屏幕组件，提供系统垃圾文件扫描和清理功能

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/modules/system_cleanup.dart';
import 'package:sysmaster_pro/services/log_manager.dart';

/// 系统清理屏幕组件
class SystemCleanupScreen extends StatefulWidget {
  const SystemCleanupScreen({Key? key}) : super(key: key);

  @override
  SystemCleanupScreenState createState() => SystemCleanupScreenState();
}

/// 系统清理屏幕状态类
class SystemCleanupScreenState extends State<SystemCleanupScreen> {
  /// 系统清理服务实例
  final SystemCleanupService _cleanupService = SystemCleanupService();

  /// 日志管理器实例
  final LogManager _logManager = LogManager();

  /// 扫描进度值 (0-100)
  int _scanProgress = 0;

  /// 清理进度值 (0-100)
  int _cleanupProgress = 0;

  /// 是否正在扫描
  bool _isScanning = false;

  /// 是否正在清理
  bool _isCleaning = false;

  /// 扫描进度消息
  String _progressMessage = '';

  /// 扫描到的垃圾文件列表
  List<JunkFile> _junkFiles = [];

  /// 清理结果
  CleanupResult? _cleanupResult;

  /// 是否已扫描完成
  bool _scanCompleted = false;

  /// 选中的垃圾类型
  Set<JunkType> _selectedTypes = {};

  /// 加载状态
  bool _isLoading = true;

  /// 错误消息
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeService();
  }

  /// 初始化服务
  Future<void> _initializeService() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _cleanupService.initialize();
      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = '初始化清理服务失败: $e';
      });
      await _logManager.logError('Failed to initialize cleanup service: $e', 'SystemCleanupScreen');
    }
  }

  /// 开始扫描垃圾文件
  Future<void> _startScan() async {
    setState(() {
      _isScanning = true;
      _scanProgress = 0;
      _progressMessage = '正在初始化扫描...';
      _junkFiles = [];
      _scanCompleted = false;
      _cleanupResult = null;
      _errorMessage = null;
      _selectedTypes = {};
    });

    try {
      await _cleanupService.scanJunkFiles(
        onProgress: (progress, message) {
          setState(() {
            _scanProgress = progress;
            _progressMessage = message;
          });
        },
      );

      final junkFiles = await _cleanupService.getJunkFiles();
      setState(() {
        _junkFiles = junkFiles;
        _isScanning = false;
        _scanCompleted = true;
        _progressMessage = '扫描完成，发现 ${junkFiles.length} 个垃圾文件';
        _selectedTypes = Set.from(JunkType.values);
      });

      await _logManager.logInfo('Scan completed, found ${junkFiles.length} junk files', 'SystemCleanupScreen');
    } catch (e) {
      setState(() {
        _isScanning = false;
        _errorMessage = '扫描失败: $e';
      });
      await _logManager.logError('Failed to scan junk files: $e', 'SystemCleanupScreen');
    }
  }

  /// 开始清理选中的垃圾文件
  Future<void> _startCleanup() async {
    if (_selectedTypes.isEmpty) {
      setState(() {
        _errorMessage = '请选择要清理的垃圾类型';
      });
      return;
    }

    setState(() {
      _isCleaning = true;
      _cleanupProgress = 0;
      _progressMessage = '正在清理...';
      _cleanupResult = null;
      _errorMessage = null;
    });

    try {
      final result = await _cleanupService.cleanupJunkFiles(
        types: _selectedTypes.toList(),
        onProgress: (progress, message) {
          setState(() {
            _cleanupProgress = progress;
            _progressMessage = message;
          });
        },
      );

      setState(() {
        _cleanupResult = result;
        _isCleaning = false;
        _progressMessage = '清理完成';
      });

      await _logManager.logInfo('Cleanup completed, freed ${_formatBytes(result.freedSpace)}', 'SystemCleanupScreen');

      if (mounted) {
        _showCleanupResultDialog(result);
      }
    } catch (e) {
      setState(() {
        _isCleaning = false;
        _errorMessage = '清理失败: $e';
      });
      await _logManager.logError('Failed to cleanup junk files: $e', 'SystemCleanupScreen');
    }
  }

  /// 显示清理结果对话框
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
                const Text('错误信息:'),
                ...result.errors.take(5).map((e) => Text('- $e', style: TextStyle(color: Colors.red[600], fontSize: 12))),
                if (result.errors.length > 5) ...[
                  Text('... 共 ${result.errors.length} 个错误', style: TextStyle(color: Colors.red[600], fontSize: 12)),
                ],
              ],
            ],
          ),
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

  /// 格式化字节大小
  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';

    const k = 1024;
    final units = ['B', 'KB', 'MB', 'GB', 'TB'];
    final i = (log(bytes.abs().toDouble()) / log(k)).floor();

    return '${(bytes.abs() / pow(k, i)).toStringAsFixed(2)} ${units[i]}';
  }

  /// 获取垃圾类型的中文名称
  String _getJunkTypeName(JunkType type) {
    switch (type) {
      case JunkType.temporaryFiles:
        return '临时文件';
      case JunkType.cacheFiles:
        return '缓存文件';
      case JunkType.logFiles:
        return '日志文件';
      case JunkType.recycleBin:
        return '回收站';
      case JunkType.browserCache:
        return '浏览器缓存';
      case JunkType.windowsUpdateTemp:
        return '系统更新临时文件';
      case JunkType.appTempFiles:
        return '应用程序临时文件';
      case JunkType.diagnosticLogs:
        return '诊断日志';
      case JunkType.eventLogs:
        return '事件日志';
      case JunkType.downloadCache:
        return '下载缓存';
    }
  }

  /// 获取垃圾类型的图标
  IconData _getJunkTypeIcon(JunkType type) {
    switch (type) {
      case JunkType.temporaryFiles:
        return Icons.temporary_avail;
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

  /// 获取选中类型的总文件数和大小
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

  /// 获取文件类型的颜色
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

  /// 切换选择垃圾类型
  void _toggleTypeSelection(JunkType type) {
    setState(() {
      if (_selectedTypes.contains(type)) {
        _selectedTypes.remove(type);
      } else {
        _selectedTypes.add(type);
      }
    });
  }

  /// 选择所有类型
  void _selectAllTypes() {
    setState(() {
      _selectedTypes = Set.from(JunkType.values);
    });
  }

  /// 取消选择所有类型
  void _deselectAllTypes() {
    setState(() {
      _selectedTypes.clear();
    });
  }

  /// 构建扫描进度指示器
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

  /// 构建操作按钮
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

  /// 构建扫描结果摘要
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

  /// 构建类型选择列表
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
            color: isSelected ? typeColor.withOpacity(0.1) : Colors.white,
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
                            '${files.length} 个文件 (${_formatBytes(totalSize)})',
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

  /// 构建错误消息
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
        title: const Text('系统清理'),
        actions: [
          IconButton(
            onPressed: _isScanning || _isCleaning ? null : _startScan,
            icon: const Icon(Icons.refresh),
            tooltip: '重新扫描',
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
                          color: Colors.grey.withOpacity(0.2),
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
