# 已完成任务归档 (Tasks Done)

> 记录**本轮（第 9 轮治理，v1.8.164，2026-10-14）**收尾完成的任务详情。
> 历史已完成任务（T-01 ~ T-24 全表）见 [`tasks.md`](./tasks.md)。
> **🟢 Rust 重构（2026-10-15 启动）**：进行中任务为 `tasks.md` **§0 的 M-01~M-24**；本文件只归档已完成项，M 任务完成后同样在此追加。
>
> **最后更新时间戳**: 2026-10-15 (UTC+8)　**项目版本**: v1.8.167　**当前进度**: Flutter 任务 24/24 完成 · Rust 重构 0/24 完成（M-01 脚手架已落盘，🟡 验证待 Rust 工具链，**尚未归档**）

---

## T-21 · 启动项 / 大文件 / 任务状态 · 接入本机真实数据

- **状态**: ✅ 已完成（v1.8.164，2026-10-14）
- **优先级**: P1（高）
- **完成人**: 第 9 轮治理

### 本轮完成项
- **启动项明细接入真实采集**：新增 `lib/services/startup_service.dart`（沿用 `process_service` 的 `_io`/`_web` 双实现 + 条件导出范式）。真实枚举四类来源：注册表 Run / RunOnce（HKCU / HKLM + Wow6432Node）、启动文件夹（当前用户 + 公共）、计划任务（Logon 触发且未禁用）、系统服务（Automatic）。输出 JSON 数组由 Dart 侧 `jsonDecode` 解析，规避路径分隔符冲突。
- **大文件枚举接入真实磁盘**：新增 `lib/services/large_file_service.dart`，`Get-ChildItem -Recurse -File` 遍历系统盘，按 `Size >= 1GB` 过滤，限量前 200 个（`-ErrorAction SilentlyContinue` 跳过不可访问目录）。
- **控制器接入**：`AppControllerData` 新增 `refreshStartupItems()` / `refreshLargeFiles()`（对齐 `refreshProcesses` 范式），`initData` 触发；新增 `startupListOk`/`startupListMessage` 与 `largeFileListOk`/`largeFileListMessage` 字段；`initData` 中**移除 `seed.startupItems` 与 `seed.largeFiles` 两处种子数据**，改为空列表 + 真实采集填充。
- **屏幕接入**：`startup_screen` / `cleaner_screen` 移除 `DemoDataNotice`，改按 `listOk` 切换提示——采集成功如实标注为真实数据，失败 / 未完成显示未采集结论，**空列表不伪装成「本机无自启项 / 无大文件」**。

### 未接入 / 后续（如实说明）
- **应用流量排名**：判定为「不接入」并保留——Windows 网络计数器只到网卡级、无按进程维度。
- **开机延迟秒数**：本工具无开机耗时采集能力，`bootDelaySeconds` 统一置 0，界面显示「未接入」，不伪装成实测值。
- **大文件分类**：`category` 统一标注「未知」，不臆造「虚拟机 / 镜像」。
- **分类体积**（`cleanCategories.sizeMB`）：仍来自种子数据（尚未接入真实盘扫描），清理页已就此单独标注，不作为规划依据。

### 验证与风险
- `read_lints` 对全部改动文件返回 **0 诊断**。
- ⚠️ **未经真机运行验证**：PowerShell 注册表 / 计划任务 / 服务枚举与 >1GB 文件遍历的逻辑，首次真机需复核（本机 Flutter 工具链损坏，无法本地 `flutter analyze`/`test`）。

---

## T-16 · 系统清理项 · 真实磁盘清理（回收站软删）

- **状态**: ✅ 已完成（v1.8.164，2026-10-14）
- **优先级**: P0
- **完成人**: 第 9 轮治理

### 本轮完成项
- **junkCleanup 接入真实回收站软删除**（落实 T-20 决策）：新增 `lib/services/junk_clean_service.dart`（`_io`/`_web` 双实现）。用 Shell.Application COM 回收站命名空间 `(0x0a).MoveHere($f, 20)` 将文件移入回收站（可恢复），**先算体积再移动**，按真实释放量累加 `cumulativeDiskCleanedGB`。
- **控制器接入**：`handleClean` / `handleDeleteLargeFiles` 由「内存态标记 + 谎报释放」改为真实回收站软删；失败时保留列表条目、不标记已清理，并如实上报原因。
- **安全白名单**：仅针对系统 Temp（用户 + `C:\Windows\Temp`）、浏览器缓存（Chrome / Edge / Firefox）、Windows Update 下载目录等**已知安全目录**，不触碰用户文档；`c4` 回收站残留 / `c5` 分散应用日志**本轮回避**，避免误删。
- **屏幕接入**：`cleaner_screen._startClean` 移除「不删除任何文件」等过时谎报文案，改为如实描述「移入回收站（可恢复）」。

### 既有保留项
- 内存整理（v1.8.153 `EmptyWorkingSet`）、启动项巡检 / 日志归档（v1.8.155 只读真实化）保持不变。

### 验证与风险
- `read_lints` 对全部改动文件返回 **0 诊断**。
- ⚠️ **未经真机验证**：`MoveHere` 的 COM 行为跨 Windows 版本有差异，首次真机运行可能需调整；失败会如实上报，不会伪造释放量。

---

## 收尾清单（v1.8.164）
- 版本 bump：1.8.163 → 1.8.164，`check_version_consistency.mjs` 13 项全部通过。
- 新增 9 文件（3 组 `_io`/`_web` 服务），改动 6 文件（控制器基类 / 数据 / handlers、两屏、主壳屏装配）均同步头注释至 v1.8.164。
- CHANGELOG 新增 `[1.8.164]` 小节。
