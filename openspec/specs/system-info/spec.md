# System Info 规范

**feature**: system-info
**原型屏幕**: `screen-system-info`
**Flutter 文件**: 模块 `lib/modules/system_info_monitor.dart`（`SystemInfoMonitor`）；Screen `lib/screens/system_info_screen.dart`
**依赖**: `design_system.md` §2.2、`component_library.md` §3（InfoSection/HealthStatusBadge）、`interaction_standards.md` §2

## Requirements

### Requirement: 系统概览
系统应提供聚合的系统概览信息。

#### Scenario: 获取概览
- **Given** 系统信息监控已初始化
- **When** 调用 `getSystemOverview()`
- **Then** 返回 `SystemOverview`（含 CPU/内存/磁盘概要）

### Requirement: 分类硬件与软件信息
系统应分项提供 CPU、内存、磁盘、主板、GPU、网卡、操作系统、已装程序、系统服务信息。

#### Scenario: 分类查询
- **Given** 用户在对应分区查看
- **When** 调用 `getCpuInfo()` / `getMemoryInfo()` / `getDisksInfo()` / `getMotherboardInfo()` / `getGpusInfo()` / `getNetworkAdapters()` / `getOsInfo()` / `getInstalledPrograms()` / `getSystemServices()`
- **Then** 返回各 `Info` 模型，按 `InfoSection` 卡片分组展示

### Requirement: 健康状态与告警
系统应计算健康评分并按阈值给出状态，超阈值用警告色。

#### Scenario: 健康评估
- **Given** 监控运行中
- **When** 调用 `getSystemHealthStatus()`
- **Then** 返回 `SystemHealthStatus`（含评分与建议）

#### Scenario: 温度告警
- **Given** CPU/组件温度或磁盘占用超过阈值
- **When** 渲染健康状态
- **Then** 以 `warning` 语义色（非强色堆叠）提示，不计入页面强语义色超限

### Requirement: 实时单项指标
系统应支持单独查询瞬时指标。

#### Scenario: 实时指标
- **Given** 需轻量刷新某指标
- **When** 调用 `getCpuUsage()` / `getMemoryUsage()` / `getDiskUsage()` / `getNetworkSpeed()` / `getCpuTemperature()`
- **Then** 返回对应瞬时数值，用于轻量轮询（2s）
