# SysMaster-Pro 全面审查报告

> 审查日期：2026-10-15 | 基准版本：`pubspec.yaml` v1.8.166
> 方法：4 条并行审查线（架构 / 代码质量 / 功能完整性 / 安全·性能·依赖）只读静态审查，交叉验证
> 上轮关联：`docs/code_review/ci-cd-workflow-audit-2026-10-05.md`（CI/CD 专项，其中 2 项结论已被本轮更正，见 §5）

## 1. 总评

| 维度 | 评级 | 一句话结论 |
|---|---|---|
| 架构 | B | 分层方向正确、无循环依赖，但控制器层是上帝对象，平台边界在 `killPid` 处渗漏 |
| 代码质量 | B+ | 错误处理诚实、注释文化浓厚、零死代码；短板在维护性纪律末端（文件头版本号、技术债清单） |
| 功能实现 | C | 采集层真实且失败语义严谨，**执行层大面积空心化**（4 项操作类功能只改内存态） |
| 测试 | D | 11 个文件对 94 个源文件；**最危险的删除链路与整个 controllers 层零覆盖** |
| 安全 | C+ | PowerShell 注入面治理优秀；**发布包里带着一个未接线、可被自满足鉴权的 SYSTEM 级提权二进制** |
| 性能 | B- | 定时器/图表边界干净；启动即 5 分钟级全盘扫描 + 常驻进程派生是两处硬伤 |
| 依赖 | A- | 依赖面极简干净（无第三方插件）；SDK 约束过宽、无签名 |
| 文档 | C- | 规范/架构/任务文档大面积描述已不存在的结构，README 宣称 4 项不存在的功能 |

**一句话**：工程质量（诚实失败语义、门禁、注释）高于平均，但**产品完成度被文档系统性高估**——README 与 dev-tasks 描述的能力中，执行层、持久化、告警三类大面积缺失，而最接近真实用户数据的两条链路（清理删除、提权代理）恰好是测试与安全论证最薄弱的。

## 2. 架构审查

### 2.1 分层实测（import 关系验证）

```
main.dart (63 行，仅主题/全局偏好 + MaterialApp 装配)
└─ lib/ui/            导航壳（编排层）
   ├─ main_shell / main_shell_layout / main_shell_screens（唯一组合根）
   └─ lib/screens/ 12 文件（props+回调为主）
lib/controllers/      状态层（AppController = 基类 + 7 mixins，2026-10-01 新增，文档未覆盖）
   ├─ lib/services/  平台层（13 个 *_io.dart 收口 PowerShell/Process.run + *_script.dart 常量）
   ├─ lib/models/   纯数据（barrel = system_models.dart）
   └─ lib/mock/seed_data.dart（演示数据仍供 5/9 个列表）
windows/elevated_helper/  C++ 提权代理（构建并分发，但 Dart 侧无调用方——孤儿）
```

依赖方向 `screens/ui → controllers → services → models`；services 反向 import 上层 0 命中；无文件 import main.dart。

### 2.2 架构问题清单

| # | 问题 | 证据 | 风险 | 建议 |
|---|---|---|---|---|
| A1 | **AppController 上帝对象 + 全树无选择器重建** | `lib/controllers/app_controller.dart:48-145`（20+ 字段）、`:157-167`（9 个抽象桩）；`lib/ui/main_shell_layout.dart:44-46`（根级 `ListenableBuilder` 无 selector）；`app_controller_sampling.dart:49-52`（2s 采样即 `notifyListeners`） | 中 | 按 mixin 域拆 `MetricsController`/`CleanerController` 等（mixin 已按域切好，成本低）；短期把 logs/history 高频字段与壳级状态分离 |
| A2 | **提权代理孤儿且鉴权可被自满足** | `windows/CMakeLists.txt:160` 仍 add_subdirectory；`c469e64` 删 Dart 通道、`41b0bcf` 只加回 C++；`elevated_helper.cpp:222-233` token 与两文件路径全由 argv 提供；`:132` `CreateProcessW(NULL, cmd)` 应用目录劫持 | **高** | 接线前必须加固：token 改为用户会话绑定（CryptProtectData 或请求文件 ACL+主程序签名校验）、`sc/taskkill` 改绝对路径、拒停安全服务名单；**接线前先从 release 产物移除** |
| A3 | **全局偏好分裂状态 + 4 层钻取 + 3 个死开关** | `lib/main.dart:24-30` 持 6 个偏好 vs 其余状态全在控制器；`settings_screen.dart:111-114` 自述 autoStart/minimizeToTray/confirmBeforeClean 均未接入 | 中 | 偏好并入 AppPrefs/AppController 下发；死开关要么接真实实现（注册表 Run 键/托盘/确认弹窗）要么 UI 置灰标注 |
| A4 | **平台边界渗入控制器层** | `lib/controllers/app_controller_process.dart:5,81` `Process.killPid`；而 `docs/architecture/architecture.md:16` 只禁 UI 层 spawn，未覆盖 controllers | 中 | 下沉为 `ProcessTerminateService.kill(pid)`（复核+白名单+kill 一体），控制器移除 `dart:io` |
| A5 | 架构文档描述的结构不存在 | `docs/architecture/architecture.md:15-16,30`（`lib/modules/`、`lib/providers/`、`base_service.dart` 均 0 命中）；`docs/standards/state-management.md:117-178` 描述的 Provider 包未引入 | 中 | 以 controllers + 手写 ChangeNotifier 现实为基准重写 §分层 |

次要观察：`about_screen.dart:31` UI 直连 services 静态方法；`tasks_screen.dart:56` UI 层改控制器列表；`models/cleaner.dart:7` import material（模型层依赖 Flutter）；`dispose()` 双定义（基类+mixin）；9 个 screens 在 ALLOWLIST。

## 3. 代码质量审查

### 3.1 量化事实

| 指标 | 数值 |
|---|---|
| lib/ dart | 94 个；>200 行 **8 个**（全在 screens，最大 `process_screen.dart` 450 行） |
| 文件头注释 | 84/94 覆盖；版本号 v1.8.142~v1.8.166 **失控**（`main.dart` 头 v1.8.163 滞后 3 版；`tasks_screen` 头 v1.8.142 滞后 24 版） |
| 错误处理 | `on Object catch` 14 处（过宽）、裸 `catch (e)` 2 处（均有处理）、`print(` **0**、`TODO/FIXME` **0**、注释代码块 **0** |
| 死代码 | **0**（barrel 双架构，94 文件全部可达） |
| Widget key | 全库无 `ValueKey`（模型层 id 齐全，仅未用） |

### 3.2 质量问题清单

| # | 问题 | 位置 | 风险 |
|---|---|---|---|
| Q1 | **幽灵门禁**：`check_duplicate_types.dart` / `duplicate_type_scanner.dart` / `check_duplicate_types_test.dart` 三文件均不存在（`c469e64` 删除），但 `.gitignore:125-127` 称其为"必须入库的 CI 门禁脚本"、`docs/code_review/duplicate-type-detection-test-plan.md` 整篇以其为前提。Q16 收敛的 5 组 split-brain 重名现无任何护栏 | `.gitignore`、该测试计划文档 | **高** |
| Q2 | **"未测得=0"反模式复发**：`system_load_io.dart:25` 采样失败回退 0，而 `idle_trigger_service` 触发条件 `cpu < 10%` → 采样失败时条件恒真，空闲 15 分钟即触发内存整理 | `system_load_io.dart:25`、`idle_trigger_service.dart` | 中 |
| Q3 | 8 个屏幕文件超限依赖 ALLOWLIST 容身；ALLOWLIST 含 2 个已不超限的陈旧条目（`hardware_service_io` 168、`process_service_io` 178） | `scripts/check_large_files.mjs:47-48` | 中 |
| Q4 | 文件头版本号无门禁、无维护纪律；10 个文件无文件头（恰为 8 个最大文件 + app_theme） | 全库 | 低 |
| Q5 | `on Object catch` 14 处连带捕获 `Error`；文档规范要求具体异常类型优先 | 见 §3.1 统计 | 低 |
| Q6 | Widget 层零 `ValueKey`，长列表重排序时状态错位理论风险 | process/logs/network screens | 低 |

**亮点（须保持）**：service 层统一"失败即 `ok=false` + 中文结论消息"；注释为"为什么"导向；`format.dart` 对 `?? 0` 反模式的明文批判说明团队有反模式识别力；ALLOWLIST 门禁对清单外新增文件真实阻断（exit 1）。

## 4. 功能完整性与测试审查

### 4.1 功能矩阵（核心）

| 功能 | 实现 | 测试 | 与文档一致性 |
|---|---|---|---|
| CPU/内存/磁盘/网络采集 | 真实（三态契约） | 部分 | 一致 |
| 进程管理（枚举+结束） | 真实+白名单+TOCTOU 复核 | 有（10 例） | 一致 |
| 垃圾清理/大文件删除 | 真实（回收站软删+base64 通道） | **零** | README 一致 |
| 启动项管理 | 枚举真实；**启用/禁用只改内存态** | **零** | **README FAQ 不实** |
| 优化建议 o1~o6 | **纯种子数据，开关不落库不执行** | **零** | **README"一键全面优化"夸大** |
| 定时维护任务 | 仅内存态；schedule 字符串无解析、从不按点触发 | 仅执行器桩 | **README"下次运行时间"不存在** |
| 日志查看器 | 数据源=应用自身审计流水；导出=剪贴板 | **零** | **README"系统日志/导出"名不副实** |
| 内存整理 | 真实（EmptyWorkingSet） | 桩 | 一致 |
| 设置项 | 主题/周期真实；自启/托盘/确认=死开关；**全部不持久化** | **零** | **README"SharedPreferences"不实** |
| 性能告警/通知、重复文件检测、清理历史页 | **不存在** | 零 | **README 宣称 4 项功能缺失** |
| 硬件+SSD SMART、Ctrl+K 命令面板 | 真实 | 零 | README 未提（实现反超文档） |

### 4.2 测试缺口（按风险排序）

1. `junk_clean_service_io.dart`——真实删除 + base64 通道，**全仓最危险、零测试**；CHANGELOG 自证曾 100% 失效、修 3 轮才正确
2. `controllers/` 8 文件零覆盖（handleClean/handleToggleStartup/handleToggleOptimization）
3. `startup_service_io` / `large_file_service_io` / `system_metrics_io`（健康分公式与文档不符）/ `memory_trim` / `log_archive` / `hardware_service` / `ping_service` 零测试
4. 12 个屏幕零 Widget 测试；`widget_test.dart` 冒烟仅断言品牌文字

### 4.3 文档差异（摘录）

- dev-tasks.md 声称 `test/` 25 个文件、`test/security/security_regression_test.dart` 存在——实际 11 个文件、无安全测试；T-05 健康分公式（CPU25%+内存25%+磁盘50%）与实现（CPU/RAM 各 50%）不符
- 两份任务文档 T 编号冲突（dev-tasks T-15/16/17 = 启动项/磁盘/网络 ⬜ vs docs/tasks.md T-15/16/17 = 已完成 ✅）
- 原型 15 屏 → lib 10 屏（屏幕折损 53%），T-22 视觉差距扫描仍 ⬜

## 5. 安全 / 性能 / 依赖审查

| # | 问题 | 位置 | 风险 | 建议 |
|---|---|---|---|---|
| S1 | 提权 helper token 校验可被调用方自满足（token 与文件路径全来自 argv），真正拦截只剩 UAC | `elevated_helper.cpp:222-233` | 高 | 会话绑定凭据 + 请求文件 ACL/签名校验；安全服务拒停名单 |
| S2 | `CreateProcessW(NULL, cmd)` 应用目录劫持（发布 ZIP 解到可写目录即中招） | `elevated_helper.cpp:104-132` | 中 | 绝对路径 `C:\Windows\System32\sc.exe` / `taskkill.exe` |
| S3 | PowerShell 注入面：**已治理**（base64 JSON 通道、int 插值均有守卫）——无现存高危 | junk_clean/process/log_archive/memory_trim | 低 | 保持；新增替换点时重新评估"守卫而非类型系统"模式 |
| S4 | 日志未脱敏：ProcessException.toString() 含完整命令行/base64 负载，可经剪贴板导出 | `app_controller_data.dart:47-59`、各 catch 块 | 低 | addLog 统一脱敏（截断、剔除 token 路径/base64） |
| S5 | server/index.js 默认仅绑回环（良好）；`.env.example` 示范 `HOST=0.0.0.0` 会变全网暴露；Flutter 应用不调用该 server | `server/index.js:25-30`、`.env.example:2` | 低 | 示例改 127.0.0.1 |
| S6 | 安全设计文档与实现脱节且含硬编码密钥示例 | `docs/technical/安全设计.md:49-71` | 低 | 随 A2 决策同步重写 |
| P1 | **启动即全盘递归扫描（实测 314.6s），无 opt-in、无取消** | `app_controller_data.dart:37-38` → `large_file_service_io.dart:42-53`（超时 420s） | 中 | 进入大文件页才扫描；`Process.start` 持柄可 kill；结果缓存 |
| P2 | 常驻派生 PowerShell（1s 档 ~60 次/分钟），窗口最小化/遮挡不暂停 | `app_controller_sampling.dart:49-76`、`main_shell.dart:50-60` | 中 | AppLifecycleListener，仅 resumed 采样 |
| P3 | 定时器/流/图表边界干净：三个 Timer + idleTrigger 均 dispose 取消，重入守卫齐全，图表截断 10 条 | `app_controller.dart:171-176` 等 | — | 无动作 |
| P4 | 审计日志无上限（长时间挂机可达数千条） | `app_controller_data.dart:49-58` | 低 | 封顶 500~1000 |
| P5 | 垃圾清理 60s 超时对 TEMP 巨量机器可能整批失败 | `junk_clean_service_io.dart:133` | 低 | 分批+进度 |
| D1 | SDK 约束 `>=3.0.0` 宽于 lock 实际要求（3.9.0）；仅因 CI 钉 3.38.5 未暴露 | `pubspec.yaml:6-7` vs `pubspec.lock:225` | 低 | 收紧 `>=3.9.0 <4.0.0` |
| D2 | dependabot 仅覆盖 github-actions；npm/pub 无覆盖 | `.github/dependabot.yml` | 低 | 补 npm ecosystem |
| D3 | 产物未签名（SmartScreen 拦截）；elevated_helper `/W3` 关 `/WX` + `_HAS_EXCEPTIONS=0` 与 std::string 并用 | `release.yml:127-133`、`elevated_helper/CMakeLists.txt:17` | 中低 | EV/OV 签名；修编译标志 |

**依赖面本身干净**：pubspec 仅 flutter/flutter_localizations/cupertino_icons/flutter_lints，无第三方插件、无重复功能包；express/cors 仅为原型 mock server 服务。

## 6. 与上轮 CI/CD 审查的交叉更正

| 上轮结论（10-05） | 本轮核实（10-15） |
|---|---|
| `check_large_files.mjs` 只警告不阻断 | **已升级为阻断**（v1.8.162，ALLOWLIST 10 项存量）——上轮结论作废 |
| 10 个文件超限（含 main.dart 719 行） | main.dart 已瘦身至 63 行（T-23）；超限集中于 8 个 screens |
| `check_duplicate_types.dart` 幽灵门禁 | 三线独立再次确认不存在；`.gitignore` 与文档仍在引用（升级为 P0） |

## 7. 修复路线图（按"先止血、再补课、后治理"）

### P0 止血（本周）
1. **A2/S1/S2 提权代理决策**：删除（CMake 160 行 + 目录 + 文档）或加固后接线——不应维持"分发中未接线"现状
2. **Q2 空闲触发器"未测得=0"**：`cpuUsagePercent()` 返回 `double?`，未测得跳过触发
3. **Q1 幽灵门禁**：恢复三件套（continue-on-error 挂上）或删除全部引用
4. **P1 大文件扫描改按需** + 可取消

### P1 补课（两周内）
5. **junk_clean 零测试补齐**（最高危链路）：分类映射、base64 编解码、失败语义
6. **controllers 最小单测**（handleClean/handleToggleStartup 为主）
7. **执行层空心化决策**：启动项禁用/优化开关/定时调度/设置持久化——接真实实现或 UI 置灰
8. README 去夸大（删 4 项不存在的功能宣称、修正 4 处名不副实描述）

### P2 治理（排期）
9. AppController 域拆分 + selector 粒度订阅（A1）
10. 8 个 screens 拆分出 ALLOWLIST（Q3）
11. 文件头版本号门禁化或取消（Q4）；addLog 脱敏 + 日志封顶（S4/P4）
12. 文档全量校准（A5 + dev-tasks 重写 + 安全设计.md）；SDK 约束收紧、dependabot 补 npm、产物签名（D1/D2/D3）

## 8. 本次审查执行记录

- 4 个并行只读子代理（架构/质量/功能/安全性能依赖），全部结论以实际读取+执行为据
- 更正了上轮 CI/CD 审查 2 项结论（大文件门禁已阻断、main.dart 已瘦身）
- 未修改任何仓库文件
