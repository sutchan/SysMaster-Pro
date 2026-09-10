import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sysmaster_pro/modules/log_manager.dart';

/// 窗口状态快照：位置、尺寸与最大化标记。
///
/// 反序列化时对非法数据保持宽容：尺寸异常时回退到默认值，
/// 整体缺失或解析失败时返回 null，由调用方使用原生默认窗口参数。
class WindowStateData {
  /// 窗口左上角 X 坐标（可为负，多显示器场景合法）
  final double x;

  /// 窗口左上角 Y 坐标
  final double y;

  /// 窗口宽度
  final double width;

  /// 窗口高度
  final double height;

  /// 是否处于最大化状态
  final bool isMaximized;

  /// 恢复窗口时允许的最小尺寸
  static const double minWidth = 640;

  /// 恢复窗口时允许的最小高度
  static const double minHeight = 400;

  const WindowStateData({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.isMaximized = false,
  });

  /// 序列化为 JSON
  Map<String, dynamic> toJson() => {
    'x': x,
    'y': y,
    'width': width,
    'height': height,
    'isMaximized': isMaximized,
  };

  /// 从 JSON 反序列化；字段缺失或非法时返回 null
  static WindowStateData? fromJson(dynamic decoded) {
    if (decoded is! Map<String, dynamic>) return null;
    final x = _toDouble(decoded['x']);
    final y = _toDouble(decoded['y']);
    final width = _toDouble(decoded['width']);
    final height = _toDouble(decoded['height']);
    if (x == null || y == null || width == null || height == null) {
      return null;
    }
    // 尺寸过小视为脏数据，钳制到最小可用尺寸
    return WindowStateData(
      x: x,
      y: y,
      width: width < minWidth ? minWidth : width,
      height: height < minHeight ? minHeight : height,
      isMaximized: decoded['isMaximized'] == true,
    );
  }

  /// 安全转换数值字段，非有限数字返回 null
  static double? _toDouble(dynamic value) {
    if (value is num && value.isFinite) return value.toDouble();
    return null;
  }

  /// 返回仅更新最大化标记的副本（保留正常态位置与尺寸）
  WindowStateData withMaximized(bool value) => WindowStateData(
    x: x,
    y: y,
    width: width,
    height: height,
    isMaximized: value,
  );
}

/// 窗口状态持久化服务：负责加载与保存窗口位置/尺寸/最大化状态。
///
/// 状态独立存储于文档目录的 window_state.json，
/// 与应用设置分离，避免「重置设置」误清窗口布局。
class WindowStateService {
  static final WindowStateService _instance = WindowStateService._internal();

  /// 工厂构造函数，返回单例实例
  factory WindowStateService() {
    return _instance;
  }

  // 私有构造函数
  WindowStateService._internal();

  // 窗口状态文件名
  static const String _fileName = 'window_state.json';
  final LogManager _logManager = LogManager();

  // 获取窗口状态文件
  Future<File> _getFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_fileName');
  }

  /// 加载窗口状态；文件不存在或数据非法时返回 null
  Future<WindowStateData?> loadWindowState() async {
    try {
      final file = await _getFile();
      if (!await file.exists()) return null;
      return WindowStateData.fromJson(jsonDecode(await file.readAsString()));
    } on Object catch (e) {
      await _logManager.logError('加载窗口状态错误: $e', 'WindowStateService');
      return null;
    }
  }

  /// 保存窗口状态，成功返回 true
  Future<bool> saveWindowState(WindowStateData state) async {
    try {
      final file = await _getFile();
      await file.writeAsString(jsonEncode(state.toJson()));
      return true;
    } on Object catch (e) {
      await _logManager.logError('保存窗口状态错误: $e', 'WindowStateService');
      return false;
    }
  }
}
