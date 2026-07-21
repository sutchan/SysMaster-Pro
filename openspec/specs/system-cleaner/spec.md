# System Cleaner 规范

**feature**: system-cleaner
**原型屏幕**: `screen-system-clean`
**Flutter 文件**: 模块 `lib/modules/system_cleanup.dart`（`SystemCleanup` 抽象）、`system_cleanup_impl.dart`（`SystemCleanupImpl`）、`system_cleaner_optimizer.dart`；Screen `lib/screens/system_cleanup_screen.dart`
**依赖**: `design_system.md` §2.2、`component_library.md` §3（CleanupCategoryCheck/ReleaseEstimateRing/StreamLogList）、§1.5 Progress、`interaction_standards.md` §1/§8

## Requirements

### Requirement: 类别扫描与预估
清理前按类别扫描并实时预估释放空间。

#### Scenario: 扫描
- **Given** 用户勾选清理类别
- **When** 调用 `scanJunkFiles(List<JunkType>)`
- **Then** 返回 `JunkFile` 列表，右侧环形进度（`ReleaseEstimateRing`）实时显示预估 X GB / Y 项

### Requirement: 执行清理（进度+流式日志）
执行清理须展示真实进度与流式日志，可取消。

#### Scenario: 执行
- **Given** 用户确认清理
- **When** 调用 `cleanupJunkFiles(List<JunkFile>)`，并经 `setProgressCallback` 注册回调
- **Then** `Progress` 从 0→100%（determinate），`StreamLogList` 逐条淡入追加日志；提供取消按钮

#### Scenario: 命令白名单
- **Given** 执行底层清理命令（如 `cleanmgr` / `wmic pagefile`）
- **When** 调用系统命令
- **Then** 仅允许配置内的子命令，`runInShell:false`（SEC-003），不拼接用户输入

### Requirement: 清理历史与报告
系统应记录清理历史并支持导出报告。

#### Scenario: 历史持久化
- **Given** 清理完成
- **When** 调用 `saveCleanupHistory(CleanupHistory)` / `getCleanupHistory()`
- **Then** 历史写入本地存储并可在历史页读取

#### Scenario: 报告导出
- **Given** 用户导出报告
- **When** 触发导出（建议 JSON 报告）
- **Then** 路径经扩展名白名单 `.log/.json/.txt` 校验（SEC-007），失败输入框红框+脱敏提示

### Requirement: 结果摘要
清理结束应给出结构化摘要。

#### Scenario: 摘要
- **Given** 清理流程结束
- **When** 渲染摘要
- **Then** 显示已清理/失败 N 项，并附"可下载 JSON 报告"入口；强语义色 ≤3
