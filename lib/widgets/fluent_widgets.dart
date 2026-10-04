// lib/widgets/fluent_widgets.dart v1.8.149
// 组件库统一出口（barrel）。
//
// 保留本文件名是为了让既有 10 处 `import '.../fluent_widgets.dart'` 零改动即可继续工作——
// 拆分只重组文件，不改变任何对外可见的类名、构造参数与默认值。
//
// 新增组件时：放入独立文件（按"一个组件一个文件"），然后在此追加一行 export。
// 组件清单：
//   glass_card          基础容器卡片（其余组件的底座）
//   status_badge        状态徽章
//   sparkline           迷你趋势线绘制器
//   metric_card         指标卡
//   health_score_dial   健康分仪表盘
//
// 注意：MetricCard 与 HealthScoreDial 依赖 glass_card / status_badge，
// 它们的 import 关系由各自文件负责，barrel 只做对外统一出口。
export 'glass_card.dart';
export 'health_score_dial.dart';
export 'metric_card.dart';
export 'sparkline.dart';
export 'status_badge.dart';
