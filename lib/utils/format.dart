// lib/utils/format.dart v1.8.161
// 共享时间格式化工具，消除 main.dart 中重复的内联时间戳拼接。
import '../models/system_metric.dart';

/// 统一时间戳格式：`YYYY-MM-DD HH:mm`。
String formatTimestamp(DateTime t) {
  final y = t.year;
  final m = t.month.toString().padLeft(2, '0');
  final d = t.day.toString().padLeft(2, '0');
  final hh = t.hour.toString().padLeft(2, '0');
  final mm = t.minute.toString().padLeft(2, '0');
  return '$y-$m-$d $hh:$mm';
}

// ---------------------------------------------------------------------------
// T-21：指标展示格式化辅助
// ---------------------------------------------------------------------------
//
// ## 为什么需要这一层
//
// T-21 把 [SystemMetric] 的字段改为可空后，UI 侧有 50+ 处消费点
// （`metric.cpuPercent.toStringAsFixed(0)`、`metric.cpuPercent > 80` 等）。
// 若在每个消费点手写 `?? 0`，会出现一个**危险且不报错**的模式：
//
//     metric.cpuPercent ?? 0        // 编译通过！
//     metric.cpuPercent ?? 0 > 80   // 于是「未测得」被当成 0% 参与判断
//
// 空安全运算符让「无数据」悄无声息地退化成「实测为 0」，即**把没测到
// 重新伪装成测到了**——正是本项目要消灭的反模式。
//
// 故把「可空指标 → 可渲染字符串 / 进度」集中到下列函数：每个函数都显式
// 区分 null，且**签名上就不提供「回退到 0 的数字」的入口**
//（唯一例外是 [metricProgress]，其 0.0 是「画空进度条」的绘制语义，
//  文档已强制要求调用方同时用 [fmtMetric] 渲染 '--'）。

/// 可空 double → 定点字符串；[v] 为 null 时返回 `kMetricUnavailable`。
String fmtMetric(double? v, {int digits = 1}) {
  if (v == null) return kMetricUnavailable;
  return v.toStringAsFixed(digits);
}

/// 可空 double → 整数字符串；null 时返回占位符。
String fmtMetricInt(double? v) {
  if (v == null) return kMetricUnavailable;
  return v.toInt().toString();
}

/// 可空 int → 字符串；null 时返回占位符。
String fmtMetricIntOrNull(int? v) {
  if (v == null) return kMetricUnavailable;
  return v.toString();
}

/// 可空指标 → 进度条比例（0~1）。
///
/// [scale] 为满量程（CPU 用 100、网速用 [kNetFullScaleMBs] 等）。[v] 为 null
/// 时返回 0.0，含义是**「不绘制进度」**，不代表「占用率为 0」；调用方**必须**
/// 同时用 [fmtMetric] 把数值渲染成 `kMetricUnavailable`，否则空条会被误读为 0%。
double metricProgress(double? v, {double scale = 100.0}) {
  if (v == null || scale <= 0) return 0.0;
  return (v / scale).clamp(0.0, 1.0).toDouble();
}

/// 网络吞吐的**唯一满量程**（MB/s）。
///
/// v1.8.163 审查修复：此前同一条网络指标存在**三个互不一致的满量程**——
/// 仪表盘进度条 `scale: 15.0`、网络页进度条 `scale: 20.0`、而喂给趋势线的
/// 历史序列按 `down / 10.0 * 100` 归一。于是**同一张卡片上**：
/// 进度条与右下角趋势线描述的是两条不同标定的曲线（10 MB/s 时进度条走 67%
/// 而折线已顶到 100%），用户无法判断哪条反映真实速率。
///
/// 这属「字段存在 ≠ 字段口径正确」：数值都是实测的，但**刻度是各屏自行发明的**。
/// 现收敛为单一常量，所有网络吞吐的归一化都必须引用它。
const double kNetFullScaleMBs = 20.0;

/// 实测网络吞吐（MB/s）→ 0~100 的趋势线纵坐标。
///
/// 与 [metricProgress(v, scale: kNetFullScaleMBs)] 使用**同一**满量程，
/// 保证「进度条」与「趋势线」对同一条数据给出同比例读数。
double netThroughputToTrend(double? mbs) {
  if (mbs == null) return 0;
  return (mbs / kNetFullScaleMBs * 100.0).clamp(0.0, 100.0).toDouble();
}
