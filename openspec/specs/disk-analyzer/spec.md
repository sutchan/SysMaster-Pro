# Disk Analyzer 规范

**feature**: disk-analyzer
**原型屏幕**: `screen-disk`
**Flutter 文件**: 模块 `lib/modules/disk_space_analyzer.dart`（`DiskSpaceAnalyzer`）；Screen `lib/screens/disk_analyzer_screen.dart`
**依赖**: `design_system.md` §2.2、`component_library.md` §2.5 DiskUsageSegment/§3、`interaction_standards.md` §2/§3

## Requirements

### Requirement: 磁盘概览
系统应提供各磁盘与分区信息。

#### Scenario: 磁盘信息
- **Given** 磁盘分析页打开
- **When** 调用 `getDiskInfo(simulate:false)` / `getDiskPartitions(driveLetter)`
- **Then** 返回 `DiskInfo` / `DiskPartition` 列表，渲染 `DiskUsageSegment`（彩色分段 + label）

### Requirement: 大文件分析
系统应列出指定盘的大文件供清理决策。

#### Scenario: 大文件列表
- **Given** 用户选定盘符
- **When** 调用 `getLargeFiles(driveLetter, threshold)`
- **Then** 返回 `LargeFile` 列表，按大小降序；以 `LargeFileRow` 展示

#### Scenario: 无大文件空状态
- **Given** 扫描完成且无大文件
- **When** 渲染列表
- **Then** 显示 success 色空状态"未发现大文件"+ [导出报告]

### Requirement: 重复文件与类型分布
系统应支持重复文件识别与文件类型占用分布。

#### Scenario: 重复文件
- **Given** 用户查看重复项
- **When** 调用 `getDuplicateFiles(driveLetter)`
- **Then** 返回 `DuplicateFileGroup`，以 `DuplicateGroupCard` 展示，删除前二次确认

#### Scenario: 类型分布
- **Given** 渲染占用分布
- **When** 调用 `getFileTypeDistribution(driveLetter)`
- **Then** 返回 `FileTypeDistribution`，驱动 `DiskUsageSegment` 分段与图例

### Requirement: 删除操作安全
删除文件/目录必须二次确认并做路径校验。

#### Scenario: 删除确认
- **Given** 用户点击删除某文件/目录
- **When** 调用 `deleteFile(path)` / `deleteDirectory(path)`
- **Then** 先经 `PathValidator.isPathSafe`（SEC-006）校验，再弹确认 Dialog（默认聚焦 Cancel），执行后 Toast 反馈；失败脱敏（SEC-009）
