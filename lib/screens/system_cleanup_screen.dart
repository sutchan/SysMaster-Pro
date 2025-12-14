// 文件鍚? system_cleanup_screen.dart
/// 版本: 1.0.8
/// 更新日期: 2025-12-13
/// 作者? Sut
/// 描述: 系统清理灞忓箷组件锛岀敤浜庢竻鐞嗙郴缁熷瀮鍦炬枃浠躲€佷复鏃舵枃浠剁瓑
import 'package:flutter/material.dart';
import '../models/system_cleanup.dart';
import '../modules/system_cleaner.dart';
import '../modules/log_manager.dart';
import '../widgets/card_widget.dart';
/// 系统清理灞忓箷组件
/// 鐢ㄤ簬清理系统鍨冨溇文件銆佷复鏃舵枃浠剁瓑
class SystemCleanupScreen extends StatefulWidget {
  const SystemCleanupScreen({Key? key}) : super(key: key);
  @override
  SystemCleanupScreenState createState() => SystemCleanupScreenState();
}
class SystemCleanupScreenState extends State<SystemCleanupScreen> {
  final SystemCleaner _systemCleanup = SystemCleaner();
  List<JunkFile> _junkFiles = [];
  List<JunkType> _selectedJunkTypes = [];
  bool _isScanning = false;
  bool _isCleaning = false;
  String _statusMessage = '灏辩华';
  double _progress = 0.0;
  @override
  void initState() {
    super.initState();
    LogManager().logInfo('系统清理灞忓箷初始化, 'SystemCleanupScreen');
    // 榛樿閫夋嫨鎵€鏈夊瀮鍦剧被鍨?
    _selectedJunkTypes = JunkType.values.toList();
  }
  @override
  void dispose() {
    LogManager().logInfo('系统清理灞忓箷鍏抽棴', 'SystemCleanupScreen');
    super.dispose();
  }
  /// 鎵弿鍨冨溇文件
  Future<void> _scanJunkFiles() async {
    if (_isScanning || _isCleaning) return;
    setState(() {
      _isScanning = true;
      _statusMessage = '姝ｅ湪鎵弿鍨冨溇文件...';
      _progress = 0.0;
    });
    try {
      // 设置杩涘害鍥炶皟
      _systemCleanup.setProgressCallback((progress) {
        setState(() {
          _progress = progress;
        });
      });
      final junkFiles = await _systemCleanup.scanJunkFiles(_selectedJunkTypes);
      setState(() {
        _junkFiles = junkFiles;
        _statusMessage = '鎵弿瀹屾垚锛屾壘鍒?${junkFiles.length} 涓瀮鍦炬枃浠?;
        _progress = 0.0;
      });
      LogManager().logInfo(
          '系统清理鎵弿瀹屾垚锛屾壘鍒?${junkFiles.length} 涓瀮鍦炬枃浠?, 'SystemCleanupScreen');
    } catch (error) {
      setState(() {
        _statusMessage = '鎵弿鍑洪敊: $error';
        _progress = 0.0;
      });
      LogManager().logError('系统清理鎵弿閿欒: $error', 'SystemCleanupScreen');
    } finally {
      setState(() {
        _isScanning = false;
      });
    }
  }
  /// 鎵ц清理鎿嶄綔
  Future<void> _performCleanup() async {
    if (_isCleaning || _isScanning) return;
    setState(() {
      _isCleaning = true;
      _statusMessage = '姝ｅ湪鎵ц清理鎿嶄綔...';
      _progress = 0.0;
    });
    try {
      // 设置杩涘害鍥炶皟
      _systemCleanup.setProgressCallback((progress) {
        setState(() {
          _progress = progress;
        });
      });
      final result = await _systemCleanup.cleanupJunkFiles(_junkFiles);
      setState(() {
        _statusMessage = '清理瀹屾垚锛岄噴鏀剧┖闂? ${_formatBytes(result.freedSpace)}';
        _progress = 0.0;
        // 清空宸叉竻鐞嗙殑文件鍒楄〃
        _junkFiles = [];
      });
      LogManager().logInfo('系统清理鎵ц瀹屾垚锛岄噴鏀剧┖闂? ${_formatBytes(result.freedSpace)}',
          'SystemCleanupScreen');
      // 鏄剧ず清理鎴愬姛鐨勬秷鎭?
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('清理鎴愬姛锛侀噴鏀剧┖闂? ${_formatBytes(result.freedSpace)}')));
      }
    } catch (error) {
      setState(() {
        _statusMessage = '清理鍑洪敊: $error';
        _progress = 0.0;
      });
      LogManager().logError('系统清理鎵ц閿欒: $error', 'SystemCleanupScreen');
    } finally {
      setState(() {
        _isCleaning = false;
      });
    }
  }
  /// 鏍煎紡鍖栧瓧鑺傛暟鏄剧ず
  String _formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }
  /// 鍒囨崲鍨冨溇绫诲瀷閫夋嫨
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
        title: const Text('系统清理'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 清理閫夐」
            CardWidget(
              title: '清理閫夐」',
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
            const SizedBox(height: 16.0),
            // 缁熻信息
            CardWidget(
              title: '缁熻信息',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('鎵惧埌文件: ${_junkFiles.length}'),
                  Text('閫変腑绫诲瀷: ${_selectedJunkTypes.length}'),
                  Text(
                      '鎬诲ぇ灏? ${_formatBytes(_junkFiles.fold(0, (sum, file) => sum + file.size))}'),
                ],
              ),
            ),
            const SizedBox(height: 16.0),
            // 杩涘害鏉?
            if (_isScanning || _isCleaning) ...[
              LinearProgressIndicator(value: _progress),
              const SizedBox(height: 16.0),
            ],
            // 鎿嶄綔鎸夐挳
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed:
                        (_isScanning || _isCleaning) ? null : _scanJunkFiles,
                    child: _isScanning
                        ? const Row(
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
                                  Text('鎵弿涓?..'),
                            ],
                          )
                        : const Text('鎵弿文件'),
                  ),
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: ElevatedButton(
                    onPressed:
                        (_isScanning || _isCleaning || _junkFiles.isEmpty)
                            ? null
                            : _performCleanup,
                    child: _isCleaning
                        ? const Row(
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
                                  Text('清理涓?..'),
                            ],
                          )
                        : const Text('寮€濮嬫竻鐞?),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16.0),
            // 鐘舵€佹秷鎭?
            Card(
              elevation: 1.0,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Colors.blue),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: Text(
                        _statusMessage,
                        style: const TextStyle(fontSize: 16.0),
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
  /// 鑾峰彇鍨冨溇绫诲瀷鏍囩
  String _getJunkTypeLabel(JunkType type) {
    // 浣跨敤map鏇夸唬switch锛岄伩鍏嶄笉鍙揪浠ｇ爜
    const typeLabels = {
      JunkType.temporaryFiles: '涓存椂文件',
      JunkType.cacheFiles: '缂撳瓨文件',
      JunkType.logFiles: '鏃ュ織文件',
      JunkType.recycleBin: '鍥炴敹绔欐枃浠?,
      JunkType.browserCache: '娴忚鍣ㄧ紦瀛?,
      JunkType.windowsUpdateTemp: '系统更新涓存椂文件',
      JunkType.appTempFiles: '搴旂敤绋嬪簭涓存椂文件',
      JunkType.diagnosticLogs: '璇婃柇鏃ュ織',
      JunkType.eventLogs: '浜嬩欢鏃ュ織',
      JunkType.downloadCache: '下载缂撳瓨',
    };
    return typeLabels[type] ?? type.toString().split('.').last;
  }
}
