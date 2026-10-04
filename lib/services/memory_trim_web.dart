// 内存整理 · Web 平台桩（无 dart:io 依赖）
// path: lib/services/memory_trim_web.dart v1.8.153
import 'memory_trim.dart';

/// Web 无法调用 kernel32；按 T-16 决策如实返回失败，不伪造释放量。
class MemoryTrimService {
  static Future<MemoryTrimResult> trim() async {
    return const MemoryTrimResult(
      ok: false,
      freedGB: 0,
      message: '当前平台不支持真实内存整理（仅 Windows 桌面端可用）',
    );
  }
}