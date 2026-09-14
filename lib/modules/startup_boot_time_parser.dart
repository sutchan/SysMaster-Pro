// 启动耗时真实解析：从 Windows 事件日志
// （Microsoft-Windows-Diagnostics-Performance/Operational，EventID=100
// “系统启动完成”）的文本输出中解析上次启动耗时。纯函数，便于单元测试。

/// 真实启动耗时解析结果（毫秒级 [Duration]）。
class BootDurationResult {
  /// 总启动耗时（事件字段 BootTime）。
  final Duration bootTime;

  /// 关键路径（主路径）启动耗时（事件字段 MainPathBootTime）。
  final Duration mainPathBootTime;

  const BootDurationResult(this.bootTime, this.mainPathBootTime);
}

/// 解析 wevtutil 文本输出，提取 [BootTime] 与 [MainPathBootTime]。
///
/// wevtutil `/f:text` 的 EventData 形如 `BootTime = 12345` 或 `BootTime: 12345`。
/// 返回 null 表示输出中未解析到任何有效数值。
BootDurationResult? parseBootDuration(String raw) {
  final bootMatch =
      RegExp(r'^\s*BootTime\s*[:=]\s*(\d+)', multiLine: true).firstMatch(raw);
  final mainMatch = RegExp(r'^\s*MainPathBootTime\s*[:=]\s*(\d+)',
          multiLine: true)
      .firstMatch(raw);
  final bootMs = bootMatch != null ? int.tryParse(bootMatch.group(1)!) : null;
  final mainMs =
      mainMatch != null ? int.tryParse(mainMatch.group(1)!) : null;
  if (bootMs == null && mainMs == null) return null;
  return BootDurationResult(
    Duration(milliseconds: bootMs ?? mainMs!),
    Duration(milliseconds: mainMs ?? bootMs!),
  );
}
