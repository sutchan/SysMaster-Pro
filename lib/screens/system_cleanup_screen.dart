/// 文件名: system_cleanup_screen.dart
/// 版本: 1.0.8
/// 更新日期: 2025-12-03
/// 作者: Sut
/// 描述: 系统清理屏幕组件
import 'package:flutter/material.dart';
import '../models/system_cleanup.dart';
import '../modules/system_cleanup.dart';
import '../modules/log_manager.dart';
import '../widgets/card_widget.dart';
/// 系统清理屏幕组件
/// 用于清理系统垃圾文件、临时文件等
class SystemCleanupScreen extends StatefulWidget {
  @override
  _SystemCleanupScreenState createState() => _SystemCleanupScreenState();
}
class _SystemCleanupScreenState extends State<SystemCleanupScreen> {
  final SystemCleanup _systemCleanup = SystemCleanup();
  List<JunkFile> _junkFiles = [];
  List<JunkType> _selectedJunkTypes = [];
  bool _isScanning = false;
  bool _isCleaning = false;
  String _statusMessage = '就绪';
  double _progress = 0.0;
  @override
  void initState() {
    super.initState();
    LogManager().logInfo('系统清理屏幕初始化', 'SystemCleanupScreen');
    // 默认选择所有垃圾类型
    _selectedJunkTypes = JunkType.values.toList();
  }
  @override
  void dispose() {
    LogManager().logInfo('系统清理屏幕关闭', 'SystemCleanupScreen');
    super.dispose();
  }
  /// 扫描垃圾文件
  Future<void> _scanJunkFiles() async {
    if (_isScanning || _isCleaning) return;
    setState(() {
      _isScanning = true;
      _statusMessage = '正在扫描垃圾文件...';
      _progress = 0.0;
    });
    try {
      // 设置进度回调
      _systemCleanup.setProgressCallback((progress) {
        setState(() {
          _progress = progress;
        });
      });
      final junkFiles = await _systemCleanup.scanJunkFiles(_selectedJunkTypes);
      setState(() {
        _junkFiles = junkFiles;
        _statusMessage = '扫描完成，找到 ${junkFiles.length} 个垃圾文件';
        _progress = 0.0;
      });
      LogManager().logInfo(
          '系统清理扫描完成，找到 ${junkFiles.length} 个垃圾文件', 'SystemCleanupScreen');
    } catch (error) {
      setState(() {
        _statusMessage = '扫描出错: $error';
        _progress = 0.0;
      });
      LogManager().logError('系统清理扫描错误: $error', 'SystemCleanupScreen');
    } finally {
      setState(() {
        _isScanning = false;
      });
    }
  }
  /// 执行清理操作
  Future<void> _performCleanup() async {
    if (_isCleaning || _isScanning) return;
    setState(() {
      _isCleaning = true;
      _statusMessage = '正在执行清理操作...';
      _progress = 0.0;
    });
    try {
      // 设置进度回调
      _systemCleanup.setProgressCallback((progress) {
        setState(() {
          _progress = progress;
        });
      });
      final result = await _systemCleanup.cleanupJunkFiles(_junkFiles);
      setState(() {
        _statusMessage = '清理完成，释放空间: ${_formatBytes(result.freedSpace)}';
        _progress = 0.0;
        // 清空已清理的文件列表
        _junkFiles = [];
      });
      LogManager().logInfo('系统清理执行完成，释放空间: ${_formatBytes(result.freedSpace)}',
          'SystemCleanupScreen');
      // 显示清理成功的消息
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('清理成功！释放空间: ${_formatBytes(result.freedSpace)}')));
    } catch (error) {
      setState(() {
        _statusMessage = '清理出错: $error';
        _progress = 0.0;
      });
      LogManager().logError('系统清理执行错误: $error', 'SystemCleanupScreen');
    } finally {
      setState(() {
        _isCleaning = false;
      });
    }
  }
  /// 格式化字节数显示
  String _formatBytes(int bytes) {
    if (bytes < 1024)
      return '$bytes B';
    else if (bytes < 1024 * 1024)
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    else if (bytes < 1024 * 1024 * 1024)
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    else
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
  /// 切换垃圾类型选择
  void _toggleJunkType(JunkType type) {
    setState(() {
      if (_selectedJunkTypes.contains(type)) {
        _selectedJunkTypes.remove(type);
      } else {
        _selectedJunkTypes.add(type);
      }
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('系统清理'),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 清理选项
            CardWidget(
              title: '清理选项',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...JunkType.values
                      .map((type) => CheckboxListTile(
                            title: Text(_getJunkTypeLabel(type)),
                            value: _selectedJunkTypes.contains(type),
                            onChanged: (bool? value) {
                              if (value != null) {
                                _toggleJunkType(type);
                              }
                            },
                          ))
                      .toList(),
                ],
              ),
            ),
            SizedBox(height: 16.0),
            // 统计信息
            CardWidget(
              title: '统计信息',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('找到文件: ${_junkFiles.length}'),
                  Text('选中类型: ${_selectedJunkTypes.length}'),
                  Text(
                      '总大小: ${_formatBytes(_junkFiles.fold(0, (sum, file) => sum + file.size))}'),
                ],
              ),
            ),
            SizedBox(height: 16.0),
            // 进度条
            if (_isScanning || _isCleaning) ...[
              LinearProgressIndicator(value: _progress),
              SizedBox(height: 16.0),
            ],
            // 操作按钮
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed:
                        (_isScanning || _isCleaning) ? null : _scanJunkFiles,
                    child: _isScanning
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white)),
                              ),
                              SizedBox(width: 8),
                              Text('扫描中...'),
                            ],
                          )
                        : Text('扫描文件'),
                  ),
                ),
                SizedBox(width: 16.0),
                Expanded(
                  child: ElevatedButton(
                    onPressed:
                        (_isScanning || _isCleaning || _junkFiles.isEmpty)
                            ? null
                            : _performCleanup,
                    child: _isCleaning
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white)),
                              ),
                              SizedBox(width: 8),
                              Text('清理中...'),
                            ],
                          )
                        : Text('开始清理'),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.0),
            // 状态消息
            Card(
              elevation: 1.0,
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue),
                    SizedBox(width: 8.0),
                    Expanded(
                      child: Text(
                        _statusMessage,
                        style: TextStyle(fontSize: 16.0),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  /// 获取垃圾类型标签
  String _getJunkTypeLabel(JunkType type) {
    switch (type) {
      case JunkType.temporaryFiles:
        return '临时文件';
      case JunkType.cacheFiles:
        return '缓存文件';
      case JunkType.logFiles:
        return '日志文件';
      case JunkType.recycleBin:
        return '回收站文件';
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
      default:
        return type.toString();
    }
  }
}
