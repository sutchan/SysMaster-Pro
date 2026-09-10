# 跨文件重名类型检测 —— 测试计划（Q8）

> 配套 Q15 防复发护栏（重名检测脚本）。本计划作为**独立测试**，不混入架构重构提交。

## 背景与目标

Q11 审计发现 `lib/` 存在多组跨文件同名的顶层类型（`NetworkAdapter` ×3、
`NetworkSpeed` ×2+、`CleanupHistory` ×2、磁盘分析 5 组真重复），易引发
"评审拦不住、编译期才炸"的隐患。Q15 新增 `scripts/check_duplicate_types.dart`
在 CI 阻断重名；Q8 为其补**自动化测试覆盖**，使护栏本身可被验证、可回归。

## 被测对象

检测核心已抽离为 `lib/utils/duplicate_type_scanner.dart`（package 可导入）：

- `scanTopLevelTypes(rootPath)` → `Map<类型名, List<路径:行号>>`
- `findCrossFileDuplicates(rootPath, {allowlist})` → 仅返回跨文件重复且非白名单项

`scripts/check_duplicate_types.dart` 退化为薄 CLI 包装（调用核心 + 退出码）。

## 用例矩阵

| # | 场景 | 期望 |
|---|------|------|
| 1 | 两个文件各声明同名 `class` | `scanTopLevelTypes` 计 2 处 |
| 2 | 单文件多处声明 | 各计 1 处，不判重复 |
| 3 | `*.g.dart` / `*.freezed.dart` | 跳过，不计重复 |
| 4 | `enum` / `mixin` / `extension` / `extension type` | 均被正确识别 |
| 5 | `abstract` / `sealed` 修饰符 | 不影响识别 |
| 6 | 跨文件重名且不在白名单 | `findCrossFileDuplicates` 返回该名+位置 |
| 7 | 重名但在白名单 | 不计入结果 |
| 8 | **真实 `lib/` 全量扫描（带默认白名单）** | 结果为空（回归护栏，Q13 已收敛网络域） |
| 8b | **真实 `lib/` 关闭白名单** | 恰好为 5 组已知待收敛重名（基线，见下） |

## 覆盖判据

- 正则覆盖：`class`/`enum`/`mixin`/`extension` + `extension type` + 修饰符。
- 负向覆盖：生成产物跳过、单文件声明不误报、白名单豁免。
- 端到端护栏：用例 8 在每次 `flutter test` 时复扫真实 `lib/`，一旦重现重名即失败。

## 运行方式

```bash
flutter test test/check_duplicate_types_test.dart
# 或全量
flutter test
# 单独跑 CI 护栏脚本（等价断言）
dart run scripts/check_duplicate_types.dart
```

## 历史重名收敛记录（Q16 已完成）

Q11 审计补全发现的 **5 组历史 split-brain 重名** 已在 Q16 专项收敛完成：

| 类型 | 规范声明（保留） | 重复声明（已收敛） | 收敛方式 |
|------|----------------|------------------|----------|
| `OptimizationSuggestion` | models/optimization_result.dart | providers/performance_optimizer_models.dart | 按域重命名为 `OptimizerSuggestion` |
| `LogLevel` | modules/log_manager.dart | screens/log_viewer/log_models.dart | 删除死代码 `log_models.dart`（0 引用） |
| `LogEntry` | modules/log_manager.dart | screens/log_viewer/log_models.dart | 删除死代码 `log_models.dart`（0 引用） |
| `MemoryUsage` | services/system/memory_cleanup_models.dart | services/system/performance_optimization_models.dart | 按域重命名为 `PerfMemoryUsage` |
| `MemoryCleanupResult` | services/system/memory_cleanup_models.dart | services/system/performance_optimization_models.dart | 按域重命名为 `PerfMemoryCleanupResult` |

收敛后 `lib/utils/duplicate_type_scanner.dart` 的默认白名单已清空（`<String>{}`），
用例 8 / 8b 均直接断言 `lib/` 无跨文件重名（含关闭白名单场景），恢复硬门禁。

## 不在本计划范围

- 模型类（`SystemNetworkAdapter` 等）的业务单测归各模块测试，不在本文件。
- 架构重命名本身（Q13 已收敛网络域 6 个重名）随用例 8 的空结果被间接守护；
  日志/内存域 5 组待 Q16 收敛。
