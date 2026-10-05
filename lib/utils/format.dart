// lib/utils/format.dart v1.8.154
// 共享时间格式化工具，消除 main.dart 中重复的内联时间戳拼接。

/// 统一时间戳格式：`YYYY-MM-DD HH:mm`。
String formatTimestamp(DateTime t) {
  final y = t.year;
  final m = t.month.toString().padLeft(2, '0');
  final d = t.day.toString().padLeft(2, '0');
  final hh = t.hour.toString().padLeft(2, '0');
  final mm = t.minute.toString().padLeft(2, '0');
  return '$y-$m-$d $hh:$mm';
}
