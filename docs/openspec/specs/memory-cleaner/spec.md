# Memory Cleaner 规范

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../../tasks.md) M-24）前仍有效；v2.0 切换后按 Rust 工序收口。

**feature**: memory-cleaner
**原型屏幕**: `screen-memory`
**Flutter 文件**: 模块 `lib/modules/system_cleaner.dart`（`SystemCleaner`）、`lib/modules/process_manager.dart`；Screen `lib/screens/memory_optimizer_screen.dart`
**依赖**: `design_system.md` §2、`component_library.md` §2.3 CleanupLevelCard/§2.7、§1.5 Progress、`interaction_standards.md` §1/§8

## Requirements

### Requirement: 清理级别选择
内存清理应提供"轻度 / 中度 / 深度"三档选择，单选且选中态可辨识。

#### Scenario: 选择级别
- **Given** 用户在内存清理页
- **When** 点击某 `CleanupLevelCard`
- **Then** 该卡 `border-color:primary; background:primary/.10`，其余取消选中；联动更新"预计释放量"

### Requirement: Simulate 模式预览
清理前应先以 simulate 模式预览可释放资源，避免误操作。

#### Scenario: 预览扫描
- **Given** 用户选定清理级别
- **When** 触发预览（如 `getProcessList(simulate:true)` / `scanJunkFiles` 预览）
- **Then** 展示将被清理的对象与预计释放量，不实际释放；提供"确认清理"与"取消"

### Requirement: 执行清理与进度
确认后执行清理，并展示真实进度与可取消能力。

#### Scenario: 执行清理
- **Given** 用户确认清理
- **When** 调用 `cleanJunkFiles(List<JunkFile>)`（或对应内存释放）
- **Then** 通过 `setProgressCallback` 实时更新 `Progress`（determinate），并提供取消按钮；完成触发 success Toast "已释放 X GB"

#### Scenario: 清理失败回退
- **Given** 清理过程中某项失败
- **When** 流程结束
- **Then** 摘要中标注失败项数，错误以脱敏提示（SEC-009），不阻断其余项

### Requirement: 内存趋势可视化
清理前后应可对比内存占用趋势。

#### Scenario: 趋势图
- **Given** 内存清理页渲染
- **When** 绘制趋势
- **Then** 使用 `fl_chart` 迷你 `LineChart`，令牌配色（primary/success），数据来自内存历史
