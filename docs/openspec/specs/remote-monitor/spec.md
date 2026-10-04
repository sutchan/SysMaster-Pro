# 远程监控 规范（占位）

**feature**: remote-monitor
**状态**: planned（尚未启动，路线图中 R-06）
**原型屏幕**: 待定
**Flutter 文件**: 待定
**依赖**: `design-system`、`../../../ROADMAP.md` R-06

> 本 spec 为**占位**，仅描述目标与约束。启动开发前需补全 Requirements/Scenarios。

## 目标

在同局域网内汇总多台机器的状态（CPU/内存/磁盘/进程）到集中看板，便于批量运维。

## 约束（安全基线）

- 节点间通信强制 mTLS 或预共享密钥（见 `security_best_practices_report.md` 攻击面 B）。
- 默认仅监听回环或指定网段，不暴露公网。
- 传输内容不得携带凭据。

## Requirements（规划中）

### Requirement: 节点发现与注册
系统应支持在同网段内发现并注册被监控节点。

#### Scenario: 注册节点
- **Given** 用户在主机端
- **When** 输入节点预共享密钥
- **Then** 节点出现在监控列表且连接状态可见

### Requirement: 指标聚合展示
系统应在看板汇总各节点核心指标。

#### Scenario: 查看看板
- **Given** 至少 1 个已注册节点在线
- **When** 用户打开远程监控视图
- **Then** 展示各节点 CPU/内存/磁盘实时状态
