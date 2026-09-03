# SysMaster-Pro 长期记忆（MEMORY.md）

> 跨会话稳定事实与用户偏好。短期工作细节见 `YYYY-MM-DD.md`。

## 用户偏好（全局规则）

### 文档拆分范围（2026-08-20 明确）
- **文档（.md）不拆分**，即使单文件超 200 行。
- 超长文件 ≤200 行拆分规则**仅适用于代码文件**（.dart/.ts/.js/.tsx/.jsx/.vue/.py 等）。
- 曾误将超长 `docs/features/*`（1590-1591 行）拆分，用户纠正后已全部合并回单文件。**后续勿再拆分 .md 文档**，除非用户明确要求。

## 项目事实

### SysMaster-Pro 现状（2026-08-21 核实，v1.8.21）
- 版本权威源：pubspec.yaml version（当前 v1.8.19，无 VERSION 文件）。
- lib/screens 16 个接入导航的 screen（main.dart 注册 + `AppSettings.createDefaultNavigationItems` 全部路由，无悬空引用）：system_info/component_showcase/dashboard/performance_monitor/memory_optimizer/disk_management/c_drive_cleaner/system_optimization/performance_optimizer/process_manager/startup_manager/network_monitor/cleanup_history/log_viewer/settings/about（about 默认隐藏）。
- **v1.8.17 代码清理**：删除大量从未接入导航的孤儿死代码（见 2026-08-21 日志），包括 system_info_screen/system_cleanup_screen/system_optimizer_screen/disk_analyzer_screen/maintenance_task_screen/maintenance_result_screen（+ maintenance_result/ 子目录）、scheduled_task 整条链（12 文件）、system_cleanup_* 链、maintenance_* 链、孤儿 service、card_widget/custom_app_bar widget。组件库保留（alert/brand_mark/empty_state/table/accordion）。
- 原型侧栏 14 条目中，Flutter 此前缺 4（系统信息/计划任务/维护任务/ 组件库）；**v1.8.19 补齐 系统信息（复用 SystemInfoMonitor）+ 组件库（纯展示）**，**v1.8.20 补齐 计划任务（schtasks 集成）+ 维护任务（只读命令执行引擎）**。至此原型侧栏 14 条目全部有对应 Flutter screen，功能完整性对齐闭环。
- **坑（已踩并纠正）**：子代理曾误导"system_info_screen.dart 等文件不存在"。**实际这些孤儿文件一直存在于 git 且被跟踪（v1.7.1/v1.8.4 提交）**，只是从未被 main.dart 导航接入。故判断文件是否存在/被引用，须以 `search_content`/`read_file` 实际输出为准，勿轻信子代理描述；"被 main.dart 接入"才等于有效 screen。
- 导航项分组对齐原型 3 组：监控中心(monitoring)/系统工具(tools)/日志与设置(settings)，由 `AppSettings.createDefaultNavigationItems` + `navigationGroupLabels` 定义，`side_navigation.dart` 渲染分组标题。
- 组件库（shadcn/ui 风格）：SysButton/Badge/Card/Switch/TextField/Progress/Skeleton/Toast/Alert/EmptyState/Table/BrandMark/Accordion，统一由 `lib/widgets/sysmaster_widgets.dart` 导出；令牌源自 `lib/theme/sysmaster_theme.dart`（ExtraTokens 含品牌渐变 brand/brand2/brand3）。
- **文档脱节已闭环（v1.8.19 批次，docs 已落地）**：已删除 openspec/specs 下 system-info/disk-analyzer/system-cleaner/maintenance-tasks/scheduled-tasks 五篇 spec，及 docs/features 下系统信息监控/磁盘空间分析/系统清理/维护任务/维护结果/计划任务 六篇文档；并收敛架构说明文档：docs/architecture/spec.md（§5 表/§4.1 流程/框图）、docs/项目架构规范.md（§3.2 表）、docs/模块详细设计规范.md（删 §2 系统信息监控/§4 磁盘空间分析/§7 任务调度，修正 §9 依赖图）。保留 system-optimizer spec 与 `system_cleaner.dart`（无 up，清理聚合模块，仍有效）。版本号以 pubspec 权威源为准（当前 v1.8.19）。
- **命名陷阱**：`system_cleanup*.dart`（带 up，对应已删 system_cleanup_screen）是孤儿，已删；`system_cleaner.dart`（不带 up）是有效清理聚合模块，**仍存在**，勿混淆。

### 编码审计事实（2026-08-26 核实，v1.8.40）
- **全仓库 294 个文本文件均为合法 UTF-8，无乱码、无 GBK 误存、无双重编码 Mojibake、无 BOM。**
- 误报来源：非中文 ARB（app_ar 阿拉伯/ko 韩/ru 俄）+ 纯英文 `.trae/` 技能文件会被 GBK 解码启发式误判为"中文乱码"，实为正常 UTF-8。
- **唯一格式隐患：19 个文件 CRLF+LF 换行符混用**（11 个 ARB：ar/de/en/es/fr/ja/ko/pt_BR/ru/zh/zh_TW；7 个 Dart：performance_monitor/startup_manager/system_hardware_io_query/system_os_query/system_perf_query/command_result 等；2 个文档）。低风险，跨平台 diff 噪声，非内容错误。
- 审计脚本判定逻辑：`invalidUtf8`（字节非法）、`bom`、`gbkSuspect`（isCJK(u)<0.5 且 gbk 解码汉>50）、`mojibake`（utf8 无中文但 gbk-decode-of-utf8 汉>20）、`crlfMix`（同时含 `\r\n` 与孤立 `\n`）。
- 报告产出：`docs/code_review/encoding-audit-2026-08-26.md`。

### 提交信息 UTF-8 防乱码规则（2026-09-01 生效）
- **根因**：Git 仓库内提交信息本身始终是 UTF-8（字节存储，无损坏）。历史"乱码"（如 `绉婚櫎…`）只发生在 **Agent 命令回显/stdout 传输层**（PowerShell/终端 GBK↔UTF-8 错配），**非数据损坏，禁止因此重写提交历史**。
- **已固化 git 本地配置**（项目级，`git config --local`）：`core.quotepath=false`、`core.pager=cat`（禁用 less 避免 pager GBK 解读）、`i18n.commitencoding=utf-8`、`i18n.logoutputencoding=utf-8`。
- **Agent/CI 执行 git 命令前必做**：PowerShell 设 `$OutputEncoding = [System.Text.UTF8Encoding]::new()` 与 `[Console]::OutputEncoding` 同为 UTF-8；调用 git 时优先 `git -c core.pager=cat log ...`。Windows 终端先 `chcp 65001`。
- **规范文档**：`docs/命名与代码风格规范.md` 第 9 节「编码与提交信息规范（UTF-8）」含完整约束与校验方法（字节级核验 `[System.Text.Encoding]::UTF8.GetBytes` 中文应为 3 字节序列）。
- **复核乱码**：出现乱码回显时，用 UTF-8 终端 `git -c core.pager=cat log -1 --format=%B <hash>` 复核，仓库数据无误。
- **⚠️ Agent 回显硬性约束（已多次踩坑，强制）**：CodeBuddy 命令沙箱的 stdout 捕获层**固定以 GBK 解读 git 子进程的 UTF-8 输出**——即 git 的真实 UTF-8 字节被当 GBK 转发，任何直接回显都乱码。设 `$OutputEncoding`/`[Console]::OutputEncoding`=UTF-8 或 `git -c core.pager=cat` 均无效。Agent **严禁直接粘贴 git 等命令的中文 stdout**。正确通道（实测可用）：①`git ... | Out-File -Encoding UTF8 _last_commit.txt`；②**.NET 逆向还原**：`$wrong=ReadAllText(_last_commit.txt,UTF8); $correct=UTF8.GetString(GBK.GetBytes($wrong)); WriteAllText(_last_commit_utf8.txt,$correct,UTF8)`（因文件里是"UTF-8 字节被当 GBK 字符串"的乱码，需 UTF8读→GBK编码回字节→UTF8解码）；③`read_file` 读 `_last_commit_utf8.txt` 仅粘贴其正确中文。此约束已写入 `docs/命名与代码风格规范.md` 第 9.5 节。注意：提交信息里**避免"中文+数字+点"组合**（如 `第9.5节`）易被沙箱 GBK 输入截断，改用 `第 9.5 节`（加空格）或英文 `Section 9.5`。
- **⚠️ 写入通道安全分级（2026-09-02 实测新增，优先级高于上条"仅显示问题"结论）**：上条说"仓库内提交信息始终正确"仅在**中文来自安全通道**时成立。实测踩坑：用 `node -e "fs.writeFileSync(msg文件, '含中文...')"` 内联传参写提交信息，中文经 shell→node 时被二次编码（UTF-8 字节被当 GBK 解读后重新编码），**乱码被真实写入仓库**（`git log` 取字节解码就是乱码，非回显问题）。
  - ✅ **安全通道**：`write_to_file` / `replace_in_file` 写文件（实测 CHANGELOG.md 与提交信息中文均正确入库，无 BOM）。**提交中文信息一律先用 `write_to_file` 写消息文件，再 `git commit -F <file>`**。
  - ❌ **不安全通道**：`node -e "..."`、`echo`、`powershell -Command "..."` 等把中文放进命令行参数的方式。
  - PowerShell 内联 `-Command` 还会吞掉 `$var`（外层插值），需改写成 `.ps1` 文件再 `powershell -File` 执行。
- **CI 报错重复出现的排查第一步**：先 `git status` 确认修复是否已提交推送。工作区已改但未 push 时，CI 跑远程旧代码，会产出**完全相同（连行号都一样）**的报错，极易误判为"修复无效"。

### gitignore 宽通配吞掉构建必需文件（2026-09-02，v1.8.75）
- 根 `.gitignore` 的 `*.txt` 曾把 `windows/elevated_helper/CMakeLists.txt` 一并忽略，文件从未入库 → CI Windows 构建 `add_subdirectory(elevated_helper)` 找不到文件而失败；本地存在能构建、CI 检出后没有。已加例外 `!windows/**/CMakeLists.txt` 并入库该文件。
- **长期规则**：新增构建/配置文件后必须 `git ls-files <path>` 核实已跟踪；「本地能跑、CI 报文件不存在」优先查 gitignore 与跟踪状态。
- 用户会在会话间隙自行提交并 bump 版本号（如 adbd7de 升 1.8.75）——改 pubspec 版本前先 `git log --oneline -3` + `git show HEAD:pubspec.yaml` 确认真实 HEAD，勿按旧会话记忆盲改。

### Windows 11 已移除 wmic（2026-09-03 实测，v1.8.85）
- **事实**：Windows 11 22H2+ 默认不再预装 `wmic.exe`（微软已弃用），依赖 `wmic` 的系统命令（内存/CPU 负载/磁盘/温度采集、优化服务统计）在该环境 `Process.run` 抛 `ProcessException` → exitCode!=0 → 永远返回默认值 0（不崩溃，因为 `CommandExecutor.run` 已 `on Object` 捕获）。
- **正确替代**：统一用 PowerShell `Get-CimInstance -ClassName Win32_OperatingSystem/Win32_Processor/Win32_VideoController`（Win10/11/PS5.1/PS7 均可用）；性能计数器（CPU/磁盘/网络瞬时值）用 `typeperf`/`Get-Counter`（仍在 Win11）但参数**不要带外层引号**（runInShell:false 时引号会作为计数器路径一部分导致找不到）。
- **typeperf 输出格式**：`-sc 1` 仅 2 行——第 0 行 header（含 `\计数器路径` 与接口名），第 1 行数据（时间戳,值1,值2...）；解析时从 header 行取接口名、从数据行取数值，且行索引用 `lines[1]` 而非 `lines[2]`。
- **监听竞态坑**：broadcast `StreamController` 无监听时 `add` 数据会丢弃（不缓存）；`_updatePerformanceData`（Timer 回调，fire-and-forget）若先于 stream 监听注册发射首帧，数据即丢失 → 表现为"无数据"。务必先注册监听再启动 timer。
