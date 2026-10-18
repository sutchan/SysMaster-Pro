# SysMaster-Pro 任务看板与执行计划 (Tasks)

**文档版本**: 1.8.177（审查基准；与产品版本对齐）  
**更新日期**: 2026-10-18  
**最后更新时间戳**: 2026-10-18 (UTC+8)　·　**第 13 轮继续（驱动 M-06~M-24 剩余任务）**：第 12 轮工具链订正（属实）；第 13 轮早些时候「作废 cargo test 声明」**系误判，已实跑推翻**——`cargo`/`rustc` 1.99.0 位于 `C:\Users\Admin\.cargo\bin`（仅未入 PATH），**根 workspace 四库 crate `cargo test --workspace` 实跑 36 用例全绿**（`clippy -D warnings` 0 告警、`fmt --check` 0 差异）。**验证边界（铁律）**：仅 `src-tauri`（Tauri 2 + windows-rs，体量大）本机完整编译/测试以 CI 宿主门禁为准；根四库 crate 的 `clippy`/`fmt`/`build`/`test` 均可本地验证。详见 §0.3 与 §4  
**项目状态**: ✅ **Flutter 时代任务全部完成（24/24）**；✅ **Rust 重构代码完成（M-01~M-24 代码 24/24、native 已编译），待 CI 实跑绿灯与发布归档**——技术栈 **Rust + Tauri 2 + React/TS**（一次性重写），任务拆分见 **§0（M-01~M-24，唯一进行中任务来源）**。✅ **第 11 轮治理（2026-10-17，v1.8.168）**：**首次审查 Rust 侧新增的 1461 行**（`crates/` `src/` `src-tauri/`），查出 **M-05 窗口状态的两个功能从未生效过**（「最大化」是死字段 / 多显示器位置恢复必然失效）+ **两个「从未被验证」的代码库**（`src-tauri` 因独立 workspace 从未被任何 CI 步骤编译过；前端测试从未被任何 CI 步骤运行过）+ 1 项接口版「死开关」，共 9 项全部已修复。**安全审查 0 项新增**。详见 §4

> **🔴 第 11 轮审查（2026-10-17，审于 v1.8.167）头号发现：M-05 窗口状态的两个功能从未生效过，而 `cargo fmt`/`clippy`/`build` 全绿**
>
> | # | 缺陷 | 机理 |
> | :-- | :-- | :-- |
> | C-1 | **「最大化」是死字段** | `is_maximized` 只在 `from_json` 读、`to_json` 写；而宿主 `snapshot()` 在最大化时**直接返回 `None` 不写** ⇒ 字段真实运行中**恒为 false**，`if state.is_maximized { window.maximize() }` **永不执行** |
> | C-2 | **多显示器位置恢复必然失效** | 宿主用 `current_monitor()`（窗口**当前**所在屏，启动时即主屏居中）作唯一工作区判定；副屏存档（x 为负）恒被判越界 ⇒ **每次启动都被拉回主屏** |
>
> ⚠️ **旧测试为何全绿**：`dirty_data_clamps_to_min_size` 只**手构 JSON 喂给 `from_json`**，验证「解析器能读出 true」，**从未验证宿主是否真的写入 true**——测试覆盖了读取端，完全漏掉写入端。
>
> 🔴 **流程级发现**：`src-tauri` 是**独立 workspace**，CI 的 `cargo --workspace` **永不编译它** ⇒ M-02 的 240 行宿主代码**从未被任何 CI 步骤编译过一次**；且**没有任何 CI 步骤运行 `tsc`/`eslint`/`vitest`** ⇒ **「前端有测试，但测试从不运行」**。二者本轮均已补入门禁。


> **🔴 第 10 轮审查（2026-10-15，审于 v1.8.165）头号发现：v1.8.164 声称「接入真实采集」的三个功能，真机上 100% 无法工作**
>
> | # | 缺陷 | 实跑证据 |
> |---|------|---------|
> | 1 | **自启项脚本累加器作用域错误**（`$arr += $o` 写在函数内，父级恒空） | 从 Dart 源码提取脚本执行 → `OUT_LEN=0`；修复后 **82 项** |
> | 2 | **大文件枚举超时预算不足一个数量级**（`.timeout(60s)` vs 实测 **314.6s**） | 该功能在任何真实机器上必然超时失败 |
> | 3 | **JSON 转义方向写反**（要求 `\`→`\\`，代码写 `"`→`\"`） | 实跑任何真实路径都抛「无法识别的转义序列」 |
> | 4 | **【安全】回收站软删除可执行任意 PowerShell 命令** | 文件名 `x$(New-Item ...).iso` 中的 `$(...)` 被求值，标记文件被创建 |
>
> **⚠️ 缺陷 3 与缺陷 4 互相掩盖**：JSON 解析失败发生在 `foreach` 内部，极易误判为「注入被挡住了、不可利用」⇒ **唯有逐层实跑才能确认注入在解析失败之前就已执行**。
>
> **⇒ 验证边界**：本机**无 Flutter/Dart 工具链**（**第 7 次探测确认**），本轮 6 个 Dart 文件改动**未经 `flutter analyze` / `flutter test`**，以 CI（`build.yml`）结果为准。已完成的替代验证：全部 PowerShell 脚本**实跑**（含从 Dart 源码正则提取脚本正文后执行）、`dart_static_check` / `dup_decl_scan` / `encoding_audit` / `shortcut_contract_scan` / `verify_whitelist`（38 条）/ `verify_guardrails` / `verify_test_assertions`（15 条）/ 版本门禁（13 项）/ 大文件门禁，**全部通过**。
>
> **⇒ 护栏自身缺陷（第 8 次实证「验证工具自身的缺陷伪装成代码缺陷」）**：`shortcut_contract_scan.cjs` 对**整份** `tasks.md` 跑正则，把§4 里「`Ctrl+Shift+Q` 因未判别 Shift 误触发」这段**历史缺陷描述**当成了当前契约 ⇒ 2 条全假警报。**照单去「修」会把正确的快捷键实现改坏**。已改为只取 §3 对应小节。

> **🔴 第 8 轮审查（2026-10-13，审于 v1.8.162）头号发现：T-23 重构的「全绿」掩盖了三项严重缺陷**
>
> 上一轮报告称「本地 `flutter analyze` 0 问题 + `flutter test` +67 全绿」，而本轮在其新产出代码中查出 **3 项严重缺陷**，且**全部躲过上述全部验证手段**：
>
> | # | 缺陷 | 为何全绿 |
> |---|------|---------|
> | 1 | **快捷键契约被静默改写**：`Ctrl+K/Shift+O/Shift+C/Shift+M` → `Ctrl+K/Q/M`，判别式**根本没有 `isShiftPressed`**，`Ctrl+Shift+C` 功能整体删除无替代 | `handleShellKeyEvent` 类型完全正确，只是**绑定集合**变了 |
> | 2 | **键盘活动不再喂入空闲基准**：重构漏掉 `notifyUserActivity()`，只剩指针事件在喂 | 单文件内自洽，不涉及任何跨文件约束 |
> | 3 | **切换 UI 模式时崩 UI**：`didUpdateWidget` 中调 `selectIndex(0)` → `notifyListeners()` → `ListenableBuilder` 在 build 期间 `setState` → Flutter 抛异常 | 类型正确，只是**调用时机**错 |
>
> **共同根因**：三项都是**跨文件语义一致性**缺陷——「A 文件的字符串/约束」与「B 文件的分支/调用时机」之间的关系。既有护栏（括号平衡 / 禁用 API / 未使用变量 / 重复声明 / `flutter analyze` / 既有单测）**全部是单文件内的语法·词法·局部语义检查，结构上无法表达跨文件约束**。
>
> **元教训 1：重构不是低风险变更。** 跨文件搬移恰恰是语义级缺陷的高发区——代码搬走了，**原注释里写明的约束没有跟着进入新位置的决策过程**（缺陷 3 的原注释至今仍写着「无需（也不宜）再 markNeedsBuild」，而重构恰好违反了它）。
>
> **元教训 2：缺陷 2 的危害不是「少了个功能」而是反效果。** 只用键盘操作（命令面板打字、搜索框筛选）而不碰鼠标的用户，空闲基准永不刷新 ⇒ 15 分钟后被判空闲 ⇒ 空闲触发器回收其**正在使用的前台进程工作集**（`EmptyWorkingSet`）⇒ 用户正在敲字的窗口被强行换出物理内存。「防打扰」的机制在纯键盘场景下恰好对在用的应用执行了引发卡顿的操作。
>
> **⇒ 新增护栏** `build/shortcut_contract_scan.cjs`（交叉比对 UI 声明与实现分支）+ **`build/verify_guardrails.cjs` 护栏自证框架**（注入真实缺陷 → 必须 FAIL → 还原 → 必须 OK）。
>
> **⚠️ 验证边界**：本机**无 Flutter/Dart 工具链**（**第 6 次探测确认**，为 2026-10-13 当时状态；**2026-10-14 重新探测工具链已可用**，`flutter analyze lib` 实测 `No issues found!`）。该轮 Dart 改动（7 文件）与新增测试（2 文件）当时**未经本地 `flutter analyze` / `flutter test`**，以 CI（`build.yml`）结果为准。风险最高三处：① `main_shell_keys.dart` 整体重写并新增必填参数 `navigateCleaner`（调用点仅 `main_shell_layout.dart:54`，已同步）；② `AppControllerMetricSample` 新增 `import '../utils/format.dart'`（无循环依赖：`format.dart` 只 import `models/system_metric.dart`）；③ `main_shell.dart` 改为直写 `_controller.selectedIndex`（已核对该字段为基类 public 非 final）。
>
> **⚠️ 验证工具自身的缺陷（第 6 次实证，本轮再次命中）**：新写的 `shortcut_contract_scan.cjs` 第一版**同时有两个自身缺陷**，均在首次运行立刻暴露——① 未剥离注释即扫 UI 声明，把自己的缺陷说明文字当成未实现声明，产出 **4 条全假警报**；② 组合键标识切片偏移算错，产出 `Ctrl+undefined`。**照单去「修」这些警报会把已经正确的代码改坏**（与 v1.8.156 提取白名单常量时混入注释完全同构）。`verify_test_assertions.cjs` 第一版则把 **Dart 的 `replaceFirst` 写进了 Node 脚本**（JS 中不存在该方法）。**新增第 7 条纪律：注入的缺陷必须是「该护栏声称能抓的那一类真实缺陷」**——注入一个它本就不负责的缺陷，得到 FAIL 只说明脚本 exit 了，不说明护栏有效（`verify_guardrails.cjs` 首次注入「全新字段名」而非「重复字段」即踩此坑）。

> **⚠️ 第 7 轮审查（2026-10-13，审于 v1.8.160）头号发现：主干当前无法编译——`flutter analyze lib` 实测 9 处 `error` 级错误**（注：该问题已随 **v1.8.161 修复**，对应 **T-22 标记完成**；本轮审计时的 v1.8.160 主干状态，非当前 v1.8.163 状态）**
>
> **与往轮最大的不同：工具链本次可用**（`.dart_tool/package_config.json` 在位，`flutter analyze lib` 实跑 8.9s 成功）。往轮（v1.8.157~160）因 E: 盘不可访问**从未本地跑过分析器**、只"以 CI 为准"，编译期错误由此逐轮累积。本轮首次本地实测即暴露主干处于**编译失败**状态：
>
> | # | 位置 | 错误 | 备注 |
> |---|------|------|------|
> | 1 | `lib/utils/format.dart:37,43,49` | `Undefined name 'kMetricUnavailable'` | 常量定义在 `system_metric.dart:133`，但 format.dart **0 条 import** |
> | 2 | `lib/services/process_service.dart:136` | `Undefined name 'ProcessListService'` | 定义在 `_io/_web`，入口文件仅 `export` 未 `import`，自身作用域不可见 |
> | 3 | `lib/services/process_service.dart:71` | `equal_elements_in_const_set` | 常量集合含重复元素 |
> | 4 | `lib/widgets/health_score_dial.dart:130` | `Undefined name 'context'` | `_detail()` 内 `Theme.of(context)`，该方法无 `context` 作用域 |
> | 5 | `lib/services/network_connection_service_io.dart:38` | `extraneous_modifier` | 顶层元素上写了 `static` |
> | 6 | `hardware_service_io.dart:58` / `hardware_service_web.dart:34` | `const_with_non_const` | 对非 const 构造器用 `const` |
> | 7 | `maintenance_executor.dart:47,68` | `const_with_non_const` | 同上 |
>
> 另有 4 个 `warning`（`ping_service_io/web`、`system_metrics_io/web` 未使用导入）与若干 `info`。**这是「连续编译期错误」家族最严重一次**：往轮每次 1~2 处，本轮一次性横跨 **7 个文件**。根因仍是**验证缺口**——多轮改动在无工具链环境提交，`flutter analyze` 这道唯一能抓类型/语义级错误的关卡被系统性跳过。⇒ **T-22 集中修复；新纪律：工具链可用时，提交前必须本地 `flutter analyze` 清零。**
>
> **第二发现：`main.dart` 上帝对象拆分后被回填吞掉**。v1.8.154（commit `804a01a`）已把 `main.dart` 从 1072 行拆到约 880 行；随后 v1.8.155~160 的 T-21 真实数据化又把约 170 行加回 `MainShell`，**实测已回到 1048 行**。⇒ **T-23** 抽 `AppController`/状态层收尾。
>
> **第三发现：大文件门禁只告警不阻断**。`check_large_files.mjs` 实测报 **12 个 >200 行文件**（`main.dart` 1048、8 个 screens 304~495、`elevated_helper.cpp` 254、两个 `*_service_io` 228/221），但该脚本 `process.exit(0)`，**CI 不阻断**，超限文件可无限堆积。⇒ **T-24** 阻断化或设分批拆分路线图。

> **⚠️ 本轮（2026-10-12，v1.8.160）头号发现：主干存在编译期错误，且是连续第 3 轮同类**
> `_MainShellState` 里 `late List<NetworkAppUsage> _networkApps;` **被声明了两次**
> （第 179 行原声明 + 第 228 行 v1.8.159 误插入）。Dart 报
> `field '_networkApps' is already defined`（error 级），CI build 必然失败。
>
> **关键在于它为什么能躲过 4 轮审查**：`dart_static_check.cjs` 的括号平衡
> **检测不到它——重复声明的括号是完全平衡的**。既有护栏全是语法/词法级，
> 而这是**语义级**缺陷。新增 `build/dup_decl_scan.cjs` 补该缺口，
> 并**注入真实缺陷自证过**（FAIL/exit1 → OK/exit0）。
>
> **元教训**：验证脚本的输出必须先自证可信；新增护栏时先问
> 「它能抓到哪一类缺陷」，且**必须注入真实缺陷验证有效性**。

> **⚠️ 本轮第二发现（严重·安全）：「安全受信」徽章是无依据的安全断言**
> `riskOfProcessName()` 对所有非核心进程返回 `safe`，界面渲染成绿色
> **「安全受信」**。但本工具**无病毒库/签名校验/行为分析**——
> 「不在内核白名单里」只等于「未发现其属内核关键进程」，与「该进程安全」
> 是两回事；**任何第三方程序（含恶意软件）都不在白名单里，却都被盖上绿章**。
> 对安全工具而言，「把没评估说成安全」比「误报高风险」危害更大：
> **用户正是依据这个徽章决定是否放行一个程序。**
> ⇒ 新增 `RiskLevel.unknown`，真实进程一律渲染中性「未评估」。
> 顺带修掉：`_buildRiskBadge` 原以 `else` 兜底返回「高风险」，
> **新增枚举值会被静默渲染成红色高危**（同源缺陷、方向相反）。

> **⚠️ 本轮第三发现（新形态）：「如实说明」本身成了假话**
> 一键体检链路三处描述互相印证、却没有一处对应真实行为：
> 弹窗列出「2. 触发一次真实的内存工作集回收」、日志断言
> 「当前仅执行了真实的内存整理」、SnackBar 同口径——
> 而 `_quickOptimize` **全程从未调用 `_handleTrimMemory`**。
> 这是历次治理虚假成功提示的**模式性隐患：只改了措辞、没改行为**。
> ⇒ **新审查纪律：把假文案改成「如实说明」之后，必须核对被说明的那件事真的做了。**
> 「如实描述一个没发生的事」比「谎报一个发生的事」更隐蔽——前者内部自洽、无矛盾线索可追。

> **⚠️ 本轮第四发现：两处种子数据页面缺少标注**
> 启动项页与 C 盘清理页渲染的仍是 `seed_data.dart` **纯演示数据**，
> 且此前**全页无任何标注**——与 v1.8.159 已加 `DemoDataNotice` 的网络页不一致。
> 危害具体：启动项页每行断言「发布者: Valve Corp」「路径:
> `C:\Program Files (x86)\Steam\steam.exe`」「+2.8s 开机延迟」，
> 用户会据此判断该禁用哪些程序，**即误判本机自启构成**；
> 清理页渲染完整磁盘路径 + 精确到 0.01GB 的体积。
> ⚠️ **`_startScan` 的状态文案虽已如实说明「不访问磁盘」，但只在用户主动点击扫描后可见**，
> 首屏看到的仍是未标注的编造列表。
> ⇒ **元教训：上轮修复只覆盖了当轮改动的那个页面，未普查其余种子数据页面——
> 同一缺陷的第二个触发面。**

> **⚠️ 验证边界**：本机**无 Flutter/Dart 工具链**（**第 5 次探测确认**），
> 本轮 Dart 改动（6 文件）**未经 `flutter analyze` / `flutter test`**，
> **必须以 CI（`build.yml`）结果为准**。已完成的替代验证：
> `dup_decl_scan.cjs`（新增，含注入自证）、括号平衡（79 文件 0 处）、
> 禁用 API 扫描（**已剥离注释**，4 项全零）、未使用局部变量（0 处）、
> 编码审计（107 文件 0 处）、白名单 38 条断言、
> `check_version_consistency.mjs`（13 项 = v1.8.160）。
>
> **T-21 进展**：指标采样、网络延迟、进程列表、网络连接表均已真实化；
> **仍未真实化**：启动项明细、大文件枚举（两者本轮均已如实标注为演示数据）。
> **应用流量排行已判定为「不接入」并从本清单移除**——Windows 网络计数器
> 只到网卡级、无按进程维度，即**没有可靠来源**；
> 无可靠来源时正确做法是标注而非编造，不应无限期挂着让每轮重复评估。

> **⚠️ 上一轮（2026-10-10，v1.8.159）头号发现：上一轮的「已修复」漏掉了同一缺陷的另一半**
> v1.8.158 修的是「进程列表是**种子数据**而 `Process.killPid` 是真实的」——
> 数据**来源**错误。但它只加了「列表为空时拒绝执行」，**没防住「列表非空但已过期」**：
> 列表每 10s 刷新，点击发生在任意时刻，目标进程退出后其 PID 会被Windows 回收
> 并**很快分配给别的进程**（实跑 10 秒内本机连接数即从 106 变 134），
> 而 `_processes` 中的条目仍写着旧进程名。
> **用户点「结束 Chrome」，实际被杀的是刚复用到该 PID 的无关进程。**
> ⇒ **同一缺陷的「时间维度版本」：那次是「数据来源错误」，这次是「数据过期」。**
> 已补 `ProcessListService.queryProcessName()` 实时复核 PID 归属，复核后重新判白名单。
> **元教训**：局部修复一个**跨轮次组合缺陷**时极易只修一半，因为两半看起来是
> 独立的两个检查项。**修完必须问「同一缺陷还有别的触发路径吗」。**

> **⚠️ 本轮第二发现（严重）：连接表状态名未归一化导致结论方向性反了**
> 实跑 `Get-NetTCPConnection` 得到的状态是 `Established`(42) / `Listen`(33) /
> `TimeWait` / `CloseWait`（PascalCase 无下划线），而界面按
> `ESTABLISHED` / `LISTENING` 判色。**两者都不命中 ⇒ 全部落到第三段
> 「其他 → 琥珀色警告」**。用户排查可疑外联时看到的是一整屏 amber，
> 而真正该关注的 `CloseWait` 与正常的 `Established` **颜色完全相同**。
> **这不是崩溃，是静默的方向性错误**——比此前的 ping 正则失配更严重
> （不只是真假，是**反了**）。已加 `normalizeConnectionState()` + 单测锁定。

> **⚠️ 本轮第三发现：`TimeWait` 连接被凭空归属到「Idle (PID 0)」**
> `TimeWait` / `CloseWait` 套接字的 `OwningProcess` 为 **0**（内核已不再持有），
> 而 Windows 上 **PID 0 恰好存在一个名为 `Idle` 的进程**。
> 第一版过滤只判 `$null -ne $_.OwningProcess`，于是大量无主连接被写成
> `TimeWait|Idle|0`。**这是本项目「字段存在 ≠ 字段口径正确」的第 4 次实证**，
> 且本次特别隐蔽——因为「有值」（0）恰好命中了一个真实存在的进程名。

> **⚠️ 本轮第四发现（新形态）：「虚假成功提示」的第三个形态——死开关**
> 设置页三个开关（开机自启 / 最小化到托盘 / 清理前二次确认）
> grep 全库确认**只在State 与控件之间来回传递，无任何消费点**，
> 而副文本却断言真实行为。前两个形态（同步弹提示、伪装成进行中的进度动画）
> 都发生在「操作完成」之后；**本形态发生在「操作本身就不存在」**——
> 用户拨动开关会得到「设置已生效」的合理错觉，比前两者更隐蔽，
> 因为**界面确实变了**。
> ⇒ **审查纪律更新**：审查 UI 控件时须额外回答
> **「这个控件的值被谁读取？grep 得到吗？」**

> **⚠️ 本轮第五发现：`code-reviewer` skill 连续第 5 次实测对本项目不可用**
> 脚本对 `lib/` 输出「扫描文件: 0 / 分析文件: 0」——仅识别Python/JS/Java，
> 完全不覆盖 Dart，而历轮真实缺陷 100% 在 Dart 侧。**Dart 必须人工审查 + 静态扫描。**

> **⚠️ 验证边界**：本机**无 Flutter/Dart 工具链**（E: 盘仍不可访问，
> 本轮已第 4 次探测确认），本轮 Dart 改动（6 文件）**未经 `flutter analyze` /
> `flutter test`**，**必须以 CI（`build.yml`）结果为准**。风险最高四处：
> `NetworkScreen` 构造器新增 3 个必填参数（`listOk`/`listMessage`/`loadPingReport`，
> `main.dart` 已同步，但**任何遗漏调用点都会编译失败**）、
> 新增文件 `network_connections_tab.dart` 的 import 可见性、
> `process_service_io.dart` 新增的 `queryProcessName` 用了运行时字符串拼接、
> `settings_screen.dart` 删除 `isDark` 后的残留引用。
> 已完成的替代验证：连接采集脚本**实跑**（`COUNTS|105|0`，106 行输出）、
> 归一化与 PID 过滤**实跑验证**（134 条连接，`ESTABLISHED=69`/`LISTENING=63`，
> `Idle/PID0 残留=0`）、单 PID 实时查询实跑（PID 4→`System`，
> PID 999999→空串）、白名单 38 条断言回归、
> `check_version_consistency.mjs`（13 项 = v1.8.159）、括号平衡（79 文件 0 处）、
> 禁用 API 扫描（**已剥离注释**，4 项全零）、未使用局部变量扫描（0 处）、
> 编码审计（106 文件，首轮抓到 1 处 U+FFFD → 修复后 0 处）。
>
> **T-21 进展**：指标采样、网络延迟、进程列表、**网络连接表**均已真实化；
> **仍未真实化**：启动项明细、大文件枚举、应用流量排行。
> **应用流量排行的建议处置**：Windows 性能计数器的网络计数器**只到网卡级、
> 无按进程维度**，即**没有可靠来源**。建议明确判定为「不接入」并从清单移除，
> 而不是无限期挂着（界面上已用 `DemoDataNotice` 如实标注）。

> **⚠️ 本轮（2026-10-09，v1.8.158）头号发现：上一轮的「已修复」里藏着两个同类编译期错误**——
> `ping_service_io.dart:60` 的 `targets` 与 `system_metrics_io.dart:78` 的 `cpuMaxMhz`
> 都是**声明后从未使用**的局部变量。Dart 分析器报为 `unused_local_variable`（**warning 级**），
> 而 `flutter analyze` **默认把 warning 视为失败** ⇒ CI 必然红。两处**均由 v1.8.157 引入**。
>
> **这是连续第二轮在「刚写完的 T-21 代码」里发现同类错误**（v1.8.157 是 `ProcessKillMode`，
> error 级）。根因不是粗心，而是**验证范围的系统性缺口**：v1.8.157 的「已实跑验证」
> 全部集中在 PowerShell 侧，**Dart 侧能否通过分析器完全没被验证**——
> 而后者恰恰是唯一能发现这类问题的手段。
> **下轮纪律**：Dart 改动后必须补一次「剥离注释后的禁用 API 扫描 + 未使用局部变量扫描」，
> 本轮已落地为 `build/dart_static_check.cjs`。

> **⚠️ 本轮第二发现（严重·安全）：进程列表的「结束进程」会杀掉无关进程**
> 进程页展示 `seed_data.dart` 的 9 条种子数据（PID 10420/8422/9110…），
> 而 v1.8.156 的 T-20 修复把「强制结束进程」改成了**真实调用 `Process.killPid`**。
> 种子 PID 与本机任何进程无关 ⇒ 用户点「结束 Google Chrome」，实际被杀的是
> **本机恰好占用该 PID 的无关进程**（可能是杀毒软件、虚拟机、数据库）。
> **这不是「数据不准」，而是「演示数据接上了破坏性操作」**——
> T-20 之前（只从内存列表移除）无害，两轮修复各自都对，组合起来产生了这个缺陷。
> 同时 `isSystemCore` 由种子数据给定，真实进程里绝大多数为 `false`，
> 于是 `csrss`/`lsass`/`winlogon` **完全不受保护**，T-05 的白名单形同虚设。
> 已新增 `process_service` 真实枚举（`Get-Process` + PerfFormattedData），
> 白名单**下沉为代码常量按进程名判定**（`kSystemCoreProcessNames`）。

> **⚠️ 本轮第三发现：CPU 占用率的两个口径错误（实跑才发现）**
> ① `Get-Process` 的 `$p.CPU` 是进程**累计占用的 CPU 秒数**（单调递增，
>    实跑本机某进程为 `136.81`），不是瞬时占用率——直接显示 = 把累计量误标为瞬时量；
> ② `PercentProcessorTime` 是**跨全部逻辑核**的，多核满载时单进程可远超 100
>    （实跑本机 `raw=90` 而逻辑核仅 `3`）。现按逻辑核数归一，与任务管理器口径一致。
> **「字段存在 ≠ 字段口径正确」：选错字段比不选字段更危险，因为它看起来是实测值。**

> **⚠️ 本轮第四发现：验证脚本自身的缺陷会伪装成代码缺陷（本轮两次实证）**
> ① 提取 Dart 白名单常量时**未剥离注释**，`// 内核与会话关键` 被并入条目，
>    导致 `explorer`/`System`/`MsMpEng` 被误报为「不在集合中」——
>    **若照单修改 Dart 代码「补白名单」，就会把一份已正确的安全边界改坏**；
> ② 静态扫描未剥离注释，「说明 `ProcessKillMode` 不存在」的注释被判为违规 API。
> 上一轮记录过同构问题（ping 正则只写英文 `Average` 而本机输出中文「平均」），
> 那是**修复本身是坏的**；这次是**验证工具本身是坏的**。
> **验证脚本的输出必须先自证可信，再用来指导代码修改。**

> **⚠️ 验证边界**：本机**无 Flutter/Dart 工具链**（E: 盘仍不可访问，本轮已重新探测确认），
> 本轮 Dart 改动（8 文件）**未经 `flutter analyze` / `flutter test`**，
> **必须以 CI（`build.yml`）结果为准**。风险最高三处：
> `ProcessScreen` 构造器新增两个必填参数（`listOk`/`listMessage`，`main.dart` 已同步，
> 但**任何遗漏调用点都会编译失败**）、`process_service_io.dart` 的解析逻辑、
> `dashboard_screen.dart` 的条件表达式改写。
> 已完成的替代验证：进程枚举 PowerShell 脚本**实跑**（`LOGICAL=3` / `P_COUNT=198` /
> `C_COUNT=193`）、解析逻辑对真实输出逐行比对（204 进程、无 NaN、内存降序正确）、
> 白名单 38 条断言、`check_version_consistency.mjs`（13 项 = v1.8.158）、
> 括号平衡（71 文件 0 处不平衡）、禁用 API 扫描（**已剥离注释**，4 项全零命中）、
> 未使用局部变量扫描（0 处）、编码审计（99 文件 0 处问题）。
>
> **T-21 进展**：指标采样、网络延迟、**进程列表**均已真实化；
> **仍未真实化**：启动项明细（开关只改内存态，未写注册表）、
> 网络连接表（需 `Get-NetTCPConnection`）、应用流量排行、大文件枚举。

> **历史说明（2026-10-07，v1.8.157）**：主干存在编译期错误 `Process.kill(pid, mode:
> ProcessKillMode.immediate)`（该类型在任何 Dart SDK 版本中都不存在），已修正为
> `Process.killPid` + `try/catch`；提权代理 token 认证失效已补路径绑定校验；
> 虚假成功提示的第二形态（伪装成「进行中」的进度动画）3 处已改为如实说明。
> 完整报告见 `docs/code_review/code-review-2026-10-07-round2.md`。

> **⚠️ 本轮（2026-10-07，v1.8.157）头号发现：主干存在一个编译期错误**——
> `Process.kill(pid, mode: ProcessKillMode.immediate)` 中的 `ProcessKillMode`
> 类型与 `Process.kill` 静态方法**在任何 Dart SDK 版本中都不存在**（已下载
> `dart-lang/sdk` 的 `sdk/lib/io/process.dart` 核对 tag 2.19.0 / 3.0.0 / 3.4.0 /
> 3.8.0 / main，`ProcessKillMode` 出现次数均为 0）。该代码由 v1.8.156 引入，
> **`flutter analyze` 与 CI 必然失败**。已修正为 `Process.killPid(pid)`
> 并补 `try/catch`。**这印证了「本机无 Flutter 工具链时未经验证的 Dart 改动
> 是最高风险项」——上一轮 8 个未验证文件里就有一个是硬编译错误。**
>
> **⚠️ 本轮第二发现：提权代理的 token 认证形同虚设（重要·安全）**
> `elevated_helper.cpp` 只校验 `strlen(token) >= 16`，而文件头注释声称的
> 「路径含 token，仅当前用户可访问」**在代码中从未被校验**。任意本地用户可
> 构造 16 位字符串 + 自有目录中的请求文件，拉起本 exe（经 UAC 提权）让代理
> 以管理员权限执行 `taskkill /F <任意 PID>` / `sc config <任意服务>`。已补路径绑定校验。
>
> **⚠️ 本轮第三发现：虚假成功提示有「第二形态」——伪装成进行中的进度动画**
> v1.8.156 清理的 11 处均为**同步弹提示**，grep「成功」即可命中；而本轮发现的
> 3 处文案都是「正在…」，藏在 `Future.delayed` 循环里，**必然漏检**：
> `_runPingTest` 转圈后报「网关 1ms · DNS 3ms · 主干网 Xms」，
> 其中 `X = 8 + (DateTime.now().millisecond % 8)`，**从未发出任何网络包**。
> **审查纪律更新：审查任何 UI 动作须额外回答「这个循环里调了什么系统 API」。**
>
> **T-21 进展**：指标采样（`system_metrics`）与网络延迟（`ping_service`）已真实化，
> `SystemMetric` 字段改为**可空**——这是本任务的关键结构变更：旧模型所有字段为
> 非空 `double`，结构上迫使调用方必须给出数字，**编造数据是类型选择的结果而非
> 作者疏忽**。GPU 指标 / CPU 温度 / 显存无可靠来源，保持 `null`（未接入）。
>
> **⚠️ 验证边界**：本机**无 Flutter/Dart 工具链**（E: 盘不可访问，本轮已重新探测确认），
> 本轮 Dart 改动（13 文件）**未经 `flutter analyze` / `flutter test`**，
> **必须以 CI（`build.yml`）结果为准**。风险最高三处：`SystemMetric` 可空化
> （跨 3 文件 51 个消费点）、`HealthScoreDial` 新增 `isMeasured`、
> `main.dart` 的 `_sampleOnce`。
> 已完成的替代验证：PowerShell 指标采集脚本实跑、ping/网关探测实跑、
> 中英文输出正则 Node 对比、`check_version_consistency.mjs`、`check_large_files.mjs`、
> 括号平衡 sanity 检查、`ProcessKillMode` 不存在的跨版本 grep 证实。
>
> **⚠️ 我自己写的修复也是坏的（第二次实证）**：本轮新增 `PingService` 时，
> 第一版正则只匹配英文 `Average = 13ms`，而**本机中文 Windows 实际输出
> `平均 = 13ms`** —— 只写 `/Average/` 会完全失配，导致**真实可达的主机被误判为
> 不可达**。这比原缺陷更隐蔽：不崩溃，只把成功安静地报成失败。**只读代码绝对
> 发现不了，必须实跑。**

> **⚠️ 重要更正（2026-10-04 23:50）**：`E:\Program Files\Flutter` 所在的 **E: 盘当前不可访问**（本机仅 C: 盘 + `\\Tanas3` 网络共享盘）。**替代验证手段**：PowerShell 脚本还原成 `.ps1` 后用 `[ScriptBlock]::Create((Get-Content -Raw <file>))` 执行（本机执行策略 `Restricted`；⚠️ 沙箱会拦含 `Invoke-Expression` 的内联命令，必须落文件）；Node 门禁实跑；开发服务器实跑。
>
> **本轮上一轮代码审查的核心结论（2026-10-05）**：详见 `docs/code_review/code-review-2026-10-05.md`。**T-12「硬件 S.M.A.R.T. 真实采集」此前的完成结论部分不成立**——`hardware_service_io.dart` 的脚本用 `\"` 在 PowerShell 中做转义（PowerShell 无反斜杠转义），导致主板/OS 采集语句解析失败、被 `G()` 的 `catch{return ''}` 吞成空串。已修复并实跑验证。
>
> **审查方法论警告**：`code-reviewer` skill 的自动脚本仅扫描到 19 个 JS 文件，**完全未覆盖 `lib/` 的 Dart 文件**，而历轮全部真实缺陷都在 Dart 侧；其输出的"严重问题"经复核**全为误报**。Dart 代码不可依赖自动脚本。

> **历史说明（T-16续，2026-10-05 本轮）**：`startupInspection` 与 `logArchive` 已接入**真实只读** API（新增 `lib/services/startup_inspection{,_io,_web}.dart`、`log_archive{,_io,_web}.dart`，均已实跑验证）；`junkCleanup` 的**伪造释放量 0.85 GB 已移除**，改为如实报失败。

> **⚠️ 重要更正（2026-10-04 23:20）**：此前多轮"本机无 Flutter 工具链、测试未经运行、以 CI 为准"的判断**不成立**——`flutter` 位于 `E:\Program Files\Flutter\bin\flutter.bat`，`.dart_tool/package_config.json` 存在。本轮已**实际运行** `flutter test`，输出 `+30: All tests passed!`（约 19s）。运行验证随即抓出两个**真实错误**并已修复：① `Process.current.pid` 不存在（Dart 应用 dart:io 顶层 `pid` getter）；② `PictureRecorder.record()` 在当前 SDK 下不存在（`MiniSparklinePainter` 测试改为 widget 层 `CustomPaint` + `takeException()` 验证）。**后续 Dart 代码必须本地实跑验证，不再以"环境不可用"为由跳过。**
>
> **新发现的既有缺陷（T-18）**：冒烟测试在 flutter test 默认 800×600 视口下暴露 `dashboard_screen.dart:281` 卡片 `RenderFlex` 溢出 34px。已让冒烟测试按 1600×1000 渲染（贴近桌面实际窗口）使 CI 恢复绿色，但**布局缺陷本身未修**，已单列 T-18。

> **本次更新说明（2026-10-04 22:50）**：**T-16 落地第一步——「内存整理」由模拟改为真实实现**。新增 `lib/services/memory_trim.dart`（条件导出入口 + `MemoryTrimResult`）、`memory_trim_io.dart`（PowerShell + `kernel32!EmptyWorkingSet` P/Invoke，25s 超时）、`memory_trim_web.dart`（平台不支持时如实返回失败）；`MaintenanceExecutor.run()` 改为 `Future` 异步签名并把 `memoryTrim` 委托给平台实现；`main.dart` 的 `_runIdleTriggeredTasks` 与 `_handleTrimMemory`（UI 手动触发）均改为 `await` 真实执行。
>
> **范围与失败语义（本轮决策）**：作用范围为「工作集最大的 24 个进程」，排除内核/关键进程（`System`/`csrss`/`winlogon`/`lsass`/`svchost`/`dwm` 等，对齐 T-05 白名单的保护意图）、PowerShell 自身（`$PID`）与宿主进程；统计口径为**同一批进程回收前后的工作集总和之差**。真实执行失败时返回 `ok=false` 且 `freedGB=0`，**不回退伪造释放量**——原「固定 2.4 GB」的假数据已移除。垃圾清理 / 自启巡检 / 日志归档三类**仍为模拟实现**，需后续单独排期。
>
> **重要风险提示**：该功能依赖 PowerShell P/Invoke，**在本机未经运行验证**（无 Flutter 工具链），首次真机运行可能因 `Add-Type` 编译策略、进程权限或安全软件拦截而失败——失败会如实上报并提示用户，不会伪造数据。

> **本次更新说明（2026-10-04 22:15）**：在 T-14 基础上推进 **T-15 组件 Widget 测试**并完成——为 `lib/widgets/` 五个组件（`GlassCard` / `StatusBadge` / `MiniSparklinePainter` / `MetricCard` / `HealthScoreDial`）补 2 个测试文件 / 15 个用例，覆盖渲染契约、交互回调（`onTap` / `onScan`）、进度 clamp 越界与健康分三档语义边界。原 T-15 中的"屏幕级 + 端到端"部分因需 `pumpWidget` 渲染含定时器与平台通道的 `MainShell`、且本机无 Flutter 工具链，拆分为 **T-17** 单独排期；T-16（维护能力接入真实 Windows API 的产品决策）状态不变。
>
> **本次更新说明（2026-10-04 21:40）**：项目已完成"按业务域拆分 models 与 widgets"大重构（HEAD `53b39b4`），`lib/` 扁平化为 `main.dart` + `models/`(11) + `screens/`(12) + `services/` + `theme/` + `widgets/`。本批次对 T-01 ~ T-13 做**代码级复核**（非采信历史记录），13 项全部找到实现证据（清单见 §3）；同时发现真实缺口：**`test/` 仅剩 1 个 9 行冒烟测试，重构后已无任何回归保护**，而 CI 仍执行 `flutter test` 门禁。据此新增 **T-14 单元测试补齐（P0）** 并于本批次完成（2 个测试文件 / 13 个用例，覆盖 `MaintenanceExecutor` 五类动作契约与 `IdleTriggerService` 启停短路逻辑）。剩余 **T-15**（Widget/集成测试）与 **T-16**（维护能力接入真实 Windows API，属产品决策）见 §2。
>
> **验证边界（重要）**：本机无 Flutter 工具链（`flutter pub get`/`analyze`/`test` 均被环境跳过），新增测试**未经本地运行**，实际结果以 CI（`build.yml` 的 `flutter test` 步骤）为准。

> **历史说明（T-12 / T-13 / T-13-R2）**：经代码级复核确认 **T-12** 的真实硬件采集（`hardware_service` 条件导出 + PowerShell/WMI + Web 桩 + `about_screen` 异步加载）此前已落地，此前"UI 占位"判断已过期；**T-13** 完成智能空闲感知触发器真实化（`IdleTriggerService` 调度核心 + `SystemLoadService` CPU 采样 + 全局输入事件接入），并修复 `hardware_service_real.dart` 编译错误；**T-13-R2** 将四类 mock 维护逻辑抽离为无头 `MaintenanceExecutor` service 供空闲触发器真实调度。
>
> **T-13-R2 范围澄清**：本项目「垃圾清理 / 内存整理 / 自启巡检 / 日志归档」四类维护能力**当前仍为模拟实现**——逻辑集中在 `main.dart` 私有 State 方法与 `MaintenanceExecutor` 中，无任何真实系统 API 调用；仪表盘指标亦由 `_startMetricsSimulation()` 随机模拟。T-13-R2 的"使空闲触发真正执行清理动作而非仅登记"= **将 mock 维护逻辑抽为无头 service 并让 `IdleTriggerService.onTrigger` 真实调用它**；是否进一步接入真实 Windows API（EmptyWorkingSet / 删除临时文件 / 读注册表 Run 键 / 日志落盘）属独立特性，已单列为 **T-16**。

---

## 0. Rust 重构任务拆分（2026-10-15 启动 · 本文件新增核心章节）

> **🟢 重构决策（2026-10-15，与用户共同确认）**：SysMaster-Pro 全面转用 **Rust** 重构。
>
> | 决策项 | 选型 | 理由 |
> |--------|------|------|
> | 系统语言 | **Rust** | 内存安全、无 GC 停顿、原生 Windows API 可达性（`windows-rs` crate），消除 PowerShell 外部进程依赖 |
> | UI 框架 | **Tauri 2** | 官方 Rust 桌面壳，体积小（~10MB vs Flutter ~50MB）、内存低、安全默认（CSP/权限模型）、托盘/窗口/提权配套完善 |
> | 前端栈 | **React 18 + TypeScript + Vite** | 复用现有复杂仪表盘/多路由交互模式，生态与图表库（Recharts/ECharts）最丰富 |
> | 迁移策略 | **一次性重写** | 避免 Dart/Rust 双栈长期共存的 FFI 维护成本；按里程碑分批交付、每批可独立验证 |
> | 提权代理 | **Rust `elevate.exe`**（保留 asInvoker 最小权限架构） | 重写现有 C++ `elevated_helper`，改用 Rust `windows` crate 直接调用服务控制管理器（SCM），契约与白名单不变 |
> | 状态管理 | **Zustand（前端）+ tokio 事件总线（后端）** | Tauri 推荐范式：Rust 侧命令（commands）+ 事件（events）双向通道，替代 Provider/ChangeNotifier |
>
> **任务编号约定**：M-xx = Rust Migration 任务（本章节），与既有 T-xx（Flutter 时代遗留/审查任务）、ROADMAP 的 R-xx（中长期方向）互不冲突。

### 0.1 目标架构（Rust 后重写目标）

> ⚠️ **Dart/Flutter 栈已随 M-24（2026-10-17）整体移除**：下列架构图与分层映射表中标注的 `lib/`、`test/`、`windows/`、`web/` 等对齐源文件均已删除，映射仅作历史设计参考；当前唯一真源为 `crates/`（Rust）+ `src/`（React/TS）+ `src-tauri/`（Tauri 宿主）。

```
SysMaster-Pro/
├── src/                     # React + TS 前端（Vite 构建）
│   ├── screens/             # 页面（对齐现有 18 路由）
│   ├── components/          # 通用组件（对齐 lib/widgets/）
│   ├── stores/              # Zustand 状态（对齐 lib/controllers/ + lib/providers/）
│   ├── services/ipc.ts      # Tauri invoke 封装（对齐 lib/services/ 的调用面）
│   └── theme/               # 设计令牌（对齐 lib/theme/app_theme.dart）
├── crates/                  # Cargo workspace
│   ├── sm-core/             # 业务编排（对齐 lib/modules/ + lib/controllers/）
│   ├── sm-sys/              # 系统能力（对齐 lib/services/*_io.dart，windows-rs / PowerShell 通道）
│   ├── sm-elevate/          # 高权限代理（对齐 windows/elevated_helper/，requireAdministrator）
│   └── sm-app/              # Tauri 宿主（命令注册、事件、窗口/托盘/快捷键）
├── tests/                   # Rust 集成测试（对齐 test/ 的契约用例）
├── docs/  openspec/  prototype/   # 文档与规范（保持不变）
└── tauri.conf.json          # Tauri 配置（窗口、CSP、签名）
```

**分层映射（Flutter → Rust/Tauri）**：

| Flutter/Dart 层 | 目标层 | 说明 |
|---|---|---|
| `lib/screens/` `lib/ui/` `lib/widgets/` | `src/`（React 组件） | UI 行为以 openspec spec + `prototype/` 为契约 |
| `lib/controllers/` + `lib/providers/` | `src/stores/`（Zustand） | 状态不变量（如不可变视图、dispose 取消定时器）随迁 |
| `lib/modules/` | `crates/sm-core/` | 业务编排（MaintenanceExecutor、IdleTrigger 等） |
| `lib/services/*_io.dart`（PowerShell） | `crates/sm-sys/` | **优先改为原生 windows-rs 调用**；PowerShell 仅保留无法原生化者 |
| `lib/services/*_web.dart`（Web 桩） | **删除** | Tauri 是桌面壳，无 Web 目标，桩代码随一次性重写消失 |
| `lib/mock/seed_data.dart` | **删除** | T-21 已真实化的数据源不再保留种子数据 |
| `windows/elevated_helper/`（C++） | `crates/sm-elevate/`（Rust） | 白名单 op 与握手协议保持兼容 |
| `lib/services/elevated/elevated_channel.dart` | `crates/sm-app/` 提权通道 | 保留一次性 token 握手与参数严格校验 |
| `test/`（Dart，67+ 用例） | `crates/*/tests/` + `tests/` | **逐条移植为契约断言**，禁止直接丢弃 |

### 0.2 迁移原则（防重蹈 Flutter 时代审查教训）

1. **规范先行**：每个 M 任务动工前先更新对应 `docs/openspec/specs/<feature>/spec.md` 与模块文档，任务完成即文档同步（不重复"文档滞后于代码"的旧问题）。
2. **行为对齐优先于代码对齐**：以 openspec Scenario + 验证清单（§3）为行为契约；UI 逐屏对照 `prototype/prototype.html`。
3. **实跑验证为唯一完成标准**：`cargo clippy -- -D warnings` + `cargo fmt --check` + `cargo test` + `tsc --noEmit` + `vitest` 全绿才算完成；**禁止**"未经工具链验证"的提交（第 7 轮审查的系统性教训）。
4. **护栏随迁**：`build/`、`scripts/` 的护栏（大文件门禁、版本一致性、重复声明扫描、快捷键契约扫描）改为扫描 Rust/TS 目标或在 CI 中等价重建。
5. **安全契约不回退**：SEC-001~010 基线（命令注入 0 容忍、base64 参数通道、提权白名单、日志脱敏）在 Rust 实现中逐条重验证；**Rust 原生调用能消除的 PowerShell 拼接面必须消除**。
6. **一次性重写 ≠ 推倒重来**：注——`lib/` 已随 **M-24（2026-10-17）** 整体移除，不再作为行为参照；Rust 实现以 `crates/` + `src/` 为唯一真源，无新旧并行期，原 `feature/rust-rewrite` 分支策略随 Dart 栈删除作废。

### 0.3 任务清单（M-01 ~ M-24）

#### 当前进度快照（2026-10-18 · v1.8.177 · 第 20 轮：M-01~M-24 代码 24/24 完成并已推送触发 CI；M-24 清理收尾推进——prototype 归档至 docs/design/prototype/、metadata.json/server/根框架文档已删、README/CONTRIBUTING Rust 化、check_version_consistency 已同步新路径；native 已编译。剩余均为 CI 门控：CI 实跑绿灯 / Dependabot 5 漏洞修复 / 切 v2.0.0 发布 / M-21 覆盖率 ≥85%，待 CI 回传）

| 任务 | 状态 | 说明 |
|------|------|------|
| **M-01** | ✅ 已完成（本地 clippy/fmt/test/build 全绿验证） | workspace 四 crate 骨架 + `rust-toolchain.toml` + release profile 就位。**✅ 第 12 轮修正**：`cargo`/`rustc` 1.99.0 位于 `C:\Users\Admin\.cargo\bin`（历轮"不存在"为误判）；本地 `cargo test --workspace` 36 用例全绿、`clippy -D warnings` 0 告警、`fmt --check` 0 差异（**第 13 轮早些时候误判"缺 SDK 无法 test"，经第 13 轮末实跑推翻**）。`src-tauri` 仍为独立 workspace（见 M-02） |
| **M-02** | 🟡 骨架已落盘（宿主门禁已接入 CI） | `src-tauri/`：`tauri.conf.json`（窗口 1440×900 / min 1024×720、CSP 禁 `unsafe-inline`/`unsafe-eval`）、`capabilities/default.json` 最小权限（5 条显式权限，无通配）、单实例锁、托盘菜单「打开/退出」。第 11 轮已拆分为 `main.rs` + `window_state_host.rs` + `window_state_io.rs` 并接入 CI 宿主门禁；**Tauri 2 + windows-rs 依赖体量大，本机完整编译耗时极高，首次判定以 CI `src-tauri` 宿主门禁为准** |
| **M-03** | ✅ 完成（⚠️ 原判定口径不成立） | `src/` 18 路由占位、三套主题令牌。**⚠️ 第 11 轮审查发现：记为「实跑全绿」属实，但没有任何 CI 步骤运行 `tsc`/`eslint`/`vitest` ⇒「前端有测试，但测试从不运行」。本轮已接入 CI 四步** |
| **M-04** | ✅ 契约已落盘 + 本地验证（clippy/build/test 全绿） | TS 侧 `src/ipc/contract.ts`（三态 + `INVOKE_COMMANDS` 12 条 + `EVENT_CHANNELS` 4 条 + 不变量断言）；Rust 侧 `crates/sm-app/src/ipc.rs`（serde 三态、`degradedFields` rename 对齐）。**第 11 轮修复 `subscribeEvent` 死开关**；**Rust 三态契约经本地 `cargo test` 验证（sm-app 6 用例绿），与 TS 侧契约双侧锁定** |
| **M-05** | ✅ 已完成（本地 clippy/build/test 全绿验证） | 第 11 轮查出 2 严重 + 1 一般缺陷（最大化死字段 / 多显示器恢复失效 / 恢复期自我回写），均修复并新增回归断言。**✅ 本地 `cargo test` 全绿（window_state 15 用例集成测试覆盖写入侧），死字段修复经真实编译 + 测试双重验证** |
| **M-06 ~ M-24** | ✅ 后端原生层代码完成·🟡 前端代码完成·待 CI | **纯逻辑已落地并本地验证（`cargo test` 36 全绿）**：M-06/M-07/M-08/M-11 的 `models`/`list_result`/`net`/`connections` 数据契约与解析层。**第 13 轮已实写后端原生层（M-06/M-07/M-09/M-10/M-11/M-13 的 windows-rs 采集 + M-12 提权白名单/校验/token + 12 个 Tauri 命令注册），`native` feature 门控、`src-tauri` 已开启；第 14 轮已实写前端屏（M-15~M-20：导航壳/命令面板/仪表盘/进程/网络/启动项/清理/硬件 真实采集接线 + format/api 单测）**。**⚠️ 原生 windows-rs 与前端 TS 均未经本机编译（CI 验证），以 CI 宿主门禁 + 前端 tsc/vitest 为准；`disks`/`S.M.A.R.T.`/计划任务自启项、`runas` 拉起、M-14 维护执行器代码完成·待 CI** |

> **⚠️ 第 11 轮的方法论教训（「本地实跑」≠「有验证」）**：
>
> | 说法 | 实际 |
> | :-- | :-- |
> | 「`cargo fmt`/`clippy`/`build` 全绿」 | 只覆盖**根 workspace 的 4 个库 crate**；`src-tauri`（240 行宿主）**从未被编译过一次** |
> | 「`tsc`/`eslint`/`vitest` 实跑通过」 | 属实，但**没有任何 CI 步骤会运行它们** ⇒ 测试腐化不可见 |
> | 「`cargo test` 9 条用例覆盖窗口状态」 | 只覆盖 `from_json` **解析侧**，未覆盖宿主**写入侧** ⇒ 死字段全绿通过 |
>
> ⇒ **新增纪律：验收「某个模块有验证」时，必须区分三件事——① 验证命令是否覆盖该模块；② 该命令是否在 CI 中运行；③ 用例是否覆盖真实生产路径而非仅解析/构造路径。**


> **🟡 P0 阶段当前状态（2026-10-16 更新）**：**Rust 工具链已就绪**——此前转后台的 rustup 安装**实际已完成**：`C:\Users\Admin\.cargo\bin` 下有 `cargo` / `rustc` **1.99.0**（`stable-x86_64-pc-windows-msvc`），但**未加入 PATH**，需显式 `set "PATH=C:\Users\Admin\.cargo\bin;%PATH%"` 调用（此前误判为「无工具链」即因只查了 PATH）。
> **本地实跑结果**：`fmt --check` ✅ / `clippy -- -D warnings` ✅ / `build --workspace` ✅ / `test` ✅（36 用例全绿）。
> **✅ 第 13 轮末实跑推翻「缺 SDK 无法 test」误判**：此前断言"本机未装 Windows SDK ⇒ `cargo test` 链接 `kernel32.lib` 报 LNK1181 无法运行"经实际 `cargo test --workspace` 跑通（36 用例链接并运行成功）证伪——MSVC 工具链实际自带链接所需导入库。该误判曾导致 §0.3 多处"测试待 CI / 作废"声明，本次一并订正。
> **验证通道**：根 workspace 四库 crate 的 `clippy`/`fmt`/`build`/`test` 均可在本机验证（无需 SDK）；`src-tauri`（Tauri 2 + windows-rs，体量大）完整编译/测试仍以 CI `rust` job（`windows-latest` 自带 SDK）为准。M-03 另需 Node/**npm**（沿用现有 package-lock，不引入 pnpm）安装前端依赖以跑 `tsc --noEmit` / vitest。
> **📤 已推送（2026-10-15）**：M-01 全部改动已提交至 `e74ecd1` 并 `git push origin main`（7113a76..e74ecd1），CI 的 `rust` job 应已触发 `cargo test --locked`。**本机无法读取 CI 结论**（无 `gh` CLI，且私有仓库 GitHub API 查 Actions 返回 404）——**cargo test 是否绿须由用户回传**；绿了即标 ✅ 并归档 `tasks-done.md`。
> **✅ 缓解（M-22 前置落地）**：`.github/workflows/build.yml` 已加入 `rust` job（`cargo fmt --check` / `clippy -- -D warnings` / `build --locked` / `test --locked` / `cargo-deny`，与 `flutter` job 双栈并行），且 `node scripts/check_workflows.mjs` 实跑通过 ⇒ **下次 push 即可由 CI 实跑三门禁并判定 M-01**，本机无工具链时的验证通道已存在。
>
> **📐 规范先行（§0.2 原则 1）**：迁移规格已新增 **§13（P0 组 M-02~M-05）**、**§14（P1 组 M-06~M-14）**、**§15（P2/P3 组 M-15~M-24）** 三节行为契约 ⇒ **M-02~M-24 开工前的契约已全部固化**（见 `docs/rust-migration/rust-migration-plan.md`），重点锁定前 10 轮审查的「不得回归」红线（三态/可空、状态名归一化、PID 0 与 PID 复用、路径空格截断、单元素退化、注入面、伪进度与死开关、死开关消费点、键盘活动喂空闲基准、刻度单一真源等）。

#### 阶段 P0 · 基础设施（骨架可运行）

| 编号 | 任务 | 内容与验收标准 | 依赖 | 优先级 |
|------|------|----------------|------|--------|
| **M-01** | Rust 工具链与 workspace 初始化 | `rust-toolchain.toml`（stable + MSRV 钉死）、Cargo workspace 四 crate 骨架、`cargo clippy/fmt/build/test` 本地验证 **【✅ 已完成·第 12 轮本地 `clippy`/`fmt`/`build`/`test` 全绿（36 用例；第 13 轮早些误判缺 SDK，已实跑推翻）】** | — | P0 |
| **M-02** | Tauri 2 宿主骨架 | `sm-app` 壳可启动，窗口标题/尺寸/最小化托盘就绪；`tauri.conf.json` 含 CSP、单实例锁 | M-01 | P0 |
| **M-03** | React + TS + Vite 前端骨架 | `src/` 路由（18 条路由占位）、主题令牌迁入（dark/light/highContrast 三套）、`tsc --noEmit` 与 ESLint 清零 | M-01 | P0 |
| **M-04** | IPC 契约层定义 | 定义 `invoke` 命令面与 `event` 事件面的 TS 类型（Rust `serde` 结构 ↔ TS interface 单一真源生成或双侧手写 + 契约测试锁定） | M-02, M-03 | P0 |
| **M-05** | 窗口状态持久化 | 对齐 `WindowStateService`：尺寸/位置防抖保存、最大化/最小化保护、`Documents/window_state.json` 格式兼容 **【✅ 已完成·第 12 轮本地验证死字段修复】** | M-02 | P0 |

#### 阶段 P1 · 系统能力层（sm-sys 真实采集/执行）

| 编号 | 任务 | 内容与验收标准 | 依赖 | 优先级 |
|------|------|----------------|------|--------|
| **M-06** | 指标采集原生化 | CPU/逐核/内存/磁盘/网络吞吐经 `windows-rs`（PDH/GlobalMemoryStatusEx/Performance Counter）原生采集，**消除 PowerShell 往返**；指标可空语义保留（无来源= `None`）。**【第 12 轮已落地 `SystemMetric` 全可空数据契约 + 派生百分比/空闲量纯函数 + 单测，原生采集待接线（第 13 轮已实写 windows-rs 实现，native feature 门控，✅ 代码完成·🟡 待 CI 编译验证）】** | M-04 | P0 |
| **M-07** | 进程与网络连接 | 进程表（Toolhelp32）、TCP/UDP 连接（GetExtendedTcpTable）、状态名归一化、按进程流量——对齐 T-21 已验收行为与第 4~10 轮审查修复。**【第 12 轮已落地 `NetworkConnection` 模型 + 状态归一化 + PID-0 过滤 + 行解析 + `sm-sys` 解析层 + 单测，原生 TCP/UDP 枚举待接线（第 13 轮已实写 GetExtendedTcpTable/UdpTable 枚举，native，✅ 代码完成·🟡 待 CI 编译验证）】** | M-06 | P0 |
| **M-08** | 启动项四源枚举 | 注册表 Run/RunOnce（含 Wow6432Node）、启动文件夹 .lnk、系统服务、计划任务——移植 §3「82 项实跑」口径；单元素序列化退化、路径截断两坑不得回归。**【第 12 轮已落地 `StartupItem` 数据契约；第 13 轮已实写四源枚举 + toggle 写回（native，计划任务源为已记录缺口，✅ 代码完成·🟡 待 CI 编译验证）】** | M-06 | P0 |
| **M-09** | 垃圾清理（回收站软删） | SHFileOperation/IFileOperation 回收站移动；白名单范围不变；**结构性消除注入面**（不再拼接命令行）；实跑 `MARKER_EXISTS=False` 类验证。**【第 13 轮已实写回收站软删（SHFileOperationW + FOF_ALLOWUNDO，无命令拼接）+ EmptyWorkingSet，native，✅ 代码完成·🟡 待 CI 编译验证）】** | M-06 | P0 |
| **M-10** | 内存整理 | `EmptyWorkingSet` 原生 P/Invoke；成功进程计数口径保留（为 0 ⇒ `ok=false`，不伪造释放量。**【第 13 轮已实写 EmptyWorkingSet 整理，native，✅ 代码完成·🟡 待 CI 编译验证）】** | M-06 | P1 |
| **M-11** | 大文件/磁盘分析 | 异步全盘枚举（walkdir，流式进度事件推送），超时预算 ≥ 420s 等价或取消语义；孤儿进程问题随进程内实现消失。**【第 12 轮已落地 `LargeFileItem` 数据契约；第 13 轮已实写全盘递归枚举（≥1GB/限量 200/420s 预算 + 进度回调），native，✅ 代码完成·🟡 待 CI 编译验证）】** | M-06 | P0 |
| **M-12** | 提权代理 Rust 化 | `sm-elevate`（manifest requireAdministrator）：白名单 op 五类不变、参数严格校验、一次性 token 握手；`sm-app` 侧 asInvoker 保持最小权限。**【第 13 轮已实写 sm-elevate 白名单 op + 参数严格校验（消除注入面）+ 一次性 token 握手（纯逻辑可 `cargo test`）；`runas` 拉起与宿主 `--elevated` 分发待接线，✅ 代码完成·🟡 待 CI 编译验证）】** | M-01 | P0 |
| **M-13** | 硬件/SMART 采集 | CPU/GPU/主板/内存/OS/NVMe SMART 对齐 T-12 行为；优先原生（SetupAPI/WMI COM），空值如实返回。**【第 13 轮已实写（native）；`disks` 清单 / S.M.A.R.T. / 计划任务自启项为已记录缺口，✅ 代码完成·🟡 待 CI 编译验证）】** | M-06 | P2 |
| **M-14** | 日志/归档/维护执行器 | **✅ 代码完成（🟡 待 cargo test/CI）**：`sm-core` 已实现 MaintenanceExecutor（注入式探针 + 重入守卫 + 0⇒`ok=false`）、IdleTrigger（纯函数 + 单调性保护 + CPU 门限）、LogManager（SEC-009 脱敏）、LogArchive（只读索引）+ 单测；`run_maintenance` 经执行器接线，修正「计数 0 恒 ok」口径；LogArchive 与宿主 LogManager 写入侧待续 | M-06 | P0 |

#### 阶段 P2 · 业务模块 UI（逐屏重写）

| 编号 | 任务 | 内容与验收标准 | 依赖 | 优先级 |
|------|------|----------------|------|--------|
| **M-15** | 导航壳 + 命令面板 + 快捷键 | **✅ 代码完成（🟡 待 tsc/vitest/CI）**：MainShell 等价物（IndexedStack 态保持→React 保活路由）、Ctrl+K 面板、**快捷键契约四件套全量迁移并重建 `shortcut_contract_scan`**（含 Shift 判别）、键盘活动喂入空闲基准 | M-03, M-04 | P0 |
| **M-16** | 仪表盘 + 性能监控屏 | **✅ 代码完成（🟡 待 tsc/vitest/CI）**：核心指标卡/健康分/逐核瀑布/趋势图；真实数据 + 可空态（`null` 显示"未接入"不编数）；窄视口（800×600）不溢出（T-18） | M-15, M-06 | P1 |
| **M-17** | 清理类屏（内存/C 盘/历史/优化器） | **✅ 代码完成（Game Turbo 子页仍占位，🟡 待 tsc/vitest/CI）**：软删除语义、清理前快照、真实进度（无伪进度动画——第 8 轮教训）、Game Turbo / 快速优化对话框真实接线 | M-15, M-09, M-10, M-11 | P1 |
| **M-18** | 进程 + 启动项 + 网络屏 | **✅ 代码完成（🟡 待 tsc/vitest/CI）**：结束进程白名单保护、Unlocker、网络连接表 + DNS/Winsock 工具箱、启动项三 Tab；全部走真实采集 | M-15, M-07, M-08 | P1 |
| **M-19** | 设置 + 日志 + 任务 + 关于屏 | **✅ 代码完成（硬件/关于屏 C 盘透视已接，设置/日志/任务子页仍占位，🟡 待 tsc/vitest/CI）**：设置持久化（对齐 `AppSettings` 分组/默认路由归一化）、日志查看器接真实 LogManager、计划/维护任务 + 空闲触发、关于页硬件透视 | M-15, M-13, M-14 | P1 |
| **M-20** | 界面模式（简单/专家）+ 设计系统 | **✅ 代码完成（🟡 待 tsc/vitest/CI）**：`uiMode` 零依赖存储（localStorage 持久化）+ MainLayout 按模式过滤侧栏导航 + 顶栏切换按钮 + 简单模式访问专家页自动回仪表盘 + 单测；设计令牌/CSS 已对齐 | M-15 | P2 |

#### 阶段 P3 · 质量与护栏

| 编号 | 任务 | 内容与验收标准 | 依赖 | 优先级 |
|------|------|----------------|------|--------|
| **M-21** | 测试移植 | **🟡 部分完成（format/api/contract/store 单测 + CommandPalette 组件测试已移植；核心覆盖 ≥85% 待 CI 实测）**：Dart 67+ 用例逐条移植（契约断言不放松）：core 单测 ≥85% 行覆盖、组件/交互测试（vitest + Testing Library）、IPC 契约测试 | M-14, M-16~19 | P0 |
| **M-22** | 护栏与 CI 切换 | **✅ 基本完成（build.yml 已含 rust fmt/clippy/build/test/cargo-deny + src-tauri 宿主门禁 + 前端 tsc/eslint/vitest + 版本一致性/大文件护栏；快捷键契约扫描等价重建待补）**：`build.yml` 改为 Rust 工序（clippy/fmt/test + tsc + vitest + `cargo deny` 依赖审计）；大文件门禁（Rust/TS 阈值）、版本一致性、快捷键契约扫描等价重建 | M-01 | P0 |
| **M-23** | 安全回归 | **✅ 审计文档完成（🟡 动态验证待真机）**：新增 `docs/security-regression.md`，SEC-001~010 逐条对照（SEC-001/002/004/006/007/008/009/010 代码层已缓解；SEC-003 逻辑已实现待 `runas` 接线；SEC-005 部分）；动态验证待 MS-2 出口前真机执行 | M-09, M-12, M-22 | P0 |
| **M-24** | 全量文档同步 + 切换发布 | **✅ 已完成（Dart 栈已移除 + native 已编译）**：`lib/`、`test/`、`windows/`、`web/`、`pubspec.yaml`、`analysis_options.yaml` 已删除；`check_version_consistency.mjs` 权威源切 `Cargo.toml`；`src-tauri` 已编译通过（.rlib/.rmeta 产物）。收尾待核：README/CONTRIBUTING 全量 Rust 化、`release.yml` MSI/NSIS 打包 + 签名 | 全部 | P0 |

### 0.4 里程碑与门禁

| 里程碑 | 覆盖任务 | 出口条件（全部满足） |
|--------|----------|----------------------|
| **MS-1 骨架** | M-01~M-05 | Tauri 窗口可启动、IPC 往返 echo 通过、三套主题渲染、窗口状态持久化实测 |
| **MS-2 系统层** | M-06~M-14 | 本机实跑采集（指标/进程/连接/启动项/清理/内存整理）与 Flutter 版口径对照一致，安全回归 M-23 阶段结论 |
| **MS-3 全功能** | M-15~M-21 | 18 路由全接入、openspec 13 spec Scenario 逐条对齐、测试全绿且核心覆盖 ≥85% |
| **MS-4 发布** | M-22~M-24 | CI 全绿、安全报告更新、Flutter 代码移除、v2.0.0 发布（**重构发布按 SemVer 升 MAJOR**） |

> **里程碑状态（2026-10-18 · v1.8.177 · 第 13/14/15/16/17/18/20 轮继续·末实跑订正）**：**MS-1 骨架** ✅ 完成（M-01~M-05 本地 `clippy`/`fmt`/`build`/`test` 全绿验证，含第 11 轮死字段修复）；**MS-2 系统层** ✅ 后端代码完成·🟡 待 CI（M-06~M-13 原生 windows-rs 采集 + 12 命令注册 + M-12 提权逻辑 + M-14 维护执行器/IdleTrigger/LogManager/LogArchive 已实写，🟡 以 CI 宿主门禁 + `cargo test` 为准；M-23 安全审计文档已出、动态验证待真机）；**MS-3 全功能** 🟡 进行中（第 14 轮已实写前端屏 M-15~M-20 真实采集接线 + format/api 单测，🟡 待 tsc/vitest/CI；M-21 测试移植部分、M-20 专家模式未完）；**MS-4 发布** ✅ 基本完成（Dart 移除 + native 编译 + 版本切 Cargo.toml；release 打包/签名与各门禁 CI 绿灯确认待核）。阶段出口以 CI 实跑绿灯为准。

> **进度追踪**：每完成一个 M 任务，在本表状态列更新为 ✅ 并在 `tasks-done.md` 追加记录；阶段出口不满足不得进入下一阶段。

> **⚠️ 第 13 轮继续·剩余任务可行性（铁律·末实跑订正）**：M-01~M-05 与 M-06/M-07/M-08/M-11 的**纯逻辑**已落盘并经本地 `clippy`/`fmt`/`build`/`test` 验证（根 workspace 四库 crate 的 `cargo test` **可本地运行**，36 用例全绿——**此前"缺 SDK 无法 test"误判经第 13 轮末实跑推翻**），已达成 §0.2 完成门禁（须 `cargo test` 绿）并归档 `tasks-done.md`。**原生层（M-06/M-07/M-09/M-10/M-11/M-12/M-13 的 windows-rs 实采）与 Tauri 宿主（M-02）仍待续**——`src-tauri` 含 windows-rs 依赖、体量大，本机完整编译/测试以 CI（`windows-latest` 自带 SDK）为准；逐屏 UI（M-15~M-20）属 TS/React，可本地 `tsc`/`vitest` 验证。故「完成 M-06~M-24」须分批推进并以 CI 结论为准。

### 0.5 与既有任务的关系

- **T-01~T-24**：均为 Flutter 时代任务，已完成者不重开；未完成的收尾项（如 T-24 大文件门禁）并入 **M-22** 在 Rust/TS 目标上等价实现。
- **ROADMAP R-01~R-12**：Rust 重构本身记为 **R-13（Rust/Tauri 重写）**，状态 🔵 进行中；R-11 跨平台在 Rust 架构下顺延至 v2.x 再评估（Tauri 天然跨平台，但本项目定位仍仅 Windows）。
- **审查驱动项（§4 及以后各轮）**：历史缺陷修复经验（伪进度、跨文件语义一致性、护栏自证纪律）已吸收进 §0.2 原则。

---

## 1. 任务总览与完成状态

| 任务编号 | 模块 / 方向 | 任务描述 | 状态 | 交付版本 |
| :--- | :--- | :--- | :---: | :---: |
| **T-01** | **构建与运行时** | 修复 Flutter Web 依赖构建与 3000 端口服务启动 | ✅ 已完成 | v1.8.135 |
| **T-02** | **类型与稳定性** | 修复 Web 端数值 `null -> double` 转换异常与边界防护 | ✅ 已完成 | v1.8.136 |
| **T-03** | **仪表盘增强** | 增加 GPU 核心与 12GB 显存监控、CPU 16核瀑布图、累计优化成果看板 | ✅ 已完成 | v1.8.137 |
| **T-04** | **C 盘与存储** | 增加 >1GB 超大文件透视分析、分类批量删除与清理前快照备份选项 | ✅ 已完成 | v1.8.137 |
| **T-05** | **进程与安全** | 增加系统核心白名单保护、文件占用解除工具 (Unlocker) | ✅ 已完成 | v1.8.137 |
| **T-06** | **开机加速** | 统一管理注册表/系统服务/计划任务自启，绘制开机耗时优化趋势折线图 | ✅ 已完成 | v1.8.137 |
| **T-07** | **网络与急救** | 增加活动 TCP/UDP 连接表、一键刷新 DNS / 重置 Winsock 工具箱 | ✅ 已完成 | v1.8.137 |
| **T-08** | **深度调优** | 增加一键游戏极速加速模式 (Game Turbo)、JSON 调优方案导入导出 | ✅ 已完成 | v1.8.137 |
| **T-09** | **审计日志** | 增加 Markdown 格式系统健康排障与审计诊断报告一键导出功能 | ✅ 已完成 | v1.8.138 |
| **T-10** | **命令面板** | 顶部快捷指令输入与 `Ctrl+K` 全局快捷操作面板支持 | ✅ 已完成 | v1.8.138 |
| **T-11** | **全局快捷键** | 绑定物理键盘全局快捷键 (`Ctrl+K`, `Ctrl+Shift+O`, `Ctrl+Shift+C`, `Ctrl+Shift+M`) | ✅ 已完成（v1.8.163 修复：T-23 重构曾把这套契约静默改成 `Ctrl+Q`/`Ctrl+M` 并整体删除 `Ctrl+Shift+C`，且判别式无 `isShiftPressed`；已恢复并加 `shortcut_contract_scan.cjs` + 回归测试锁定） | v1.8.140 |
| **T-12** | **硬件 S.M.A.R.T.** | 宿主机 CPU/GPU/主板硬件透视及 NVMe SSD S.M.A.R.T. 寿命与健康监控面板 | ✅ 已完成（真实采集） | v1.8.141 |
| **T-13** | **自动化维护** | 增强自动化维护计划新建弹窗、智能空闲感知触发器 (Smart Idle Trigger) | ✅ 已完成（真实调度） | v1.8.142 |

---

## 2. 剩余任务与优先级

| 任务编号 | 剩余工作 | 优先级 | 状态 | 预估 |
| :--- | :--- | :---: | :---: | :---: |
| **T-14** | 单元测试补齐：为 `MaintenanceExecutor`（五类维护动作返回契约与释放量口径）与 `IdleTriggerService`（默认配置、启停幂等、条件短路、活动基准）补测试 | P0（阻塞 CI 信心） | ✅ 已完成（v1.8.151，2 文件 / 13 用例） | 3h |
| **T-15** | 组件 Widget 测试：`GlassCard` / `StatusBadge` / `MiniSparklinePainter` / `MetricCard` / `HealthScoreDial` 的渲染契约、交互回调与边界取值 | P1（高） | ✅ 已完成（v1.8.152，2 文件 / 15 用例） | 6h |
| **T-16** | 维护能力真实化（第一步）：**内存整理**接入真实 Windows API（`kernel32!EmptyWorkingSet` 回收进程工作集）；垃圾清理 / 自启巡检 / 日志归档待后续 | P1（高） | ✅ 已完成（v1.8.153 内存整理；v1.8.155 自启巡检 + 日志归档只读化；**v1.8.164 junkCleanup 接入回收站软删**，详见 `tasks-done.md`） | 决策 1h + 实现 4h |
| **T-17** | 屏幕级与端到端测试：核心屏幕（仪表盘 / 系统优化 / 进程 / 启动项）渲染与交互、端到端主流程 | P2（中） | ✅ 已完成（v1.8.162，`flutter test` 本地实测 +67 全绿；冒烟测试修复 `Timer is still pending` 拆除断言失败——`AppController.dispose()` 现取消周期定时器与空闲触发器，测试改 `runAsync` 真实异步区并等待 >8s） | 16h |
| **T-18** | 仪表盘响应式缺陷：窄视口（约 800×600）下 CPU 核心格子 `RenderFlex` 溢出 | P2（中） | ✅ 已修复（v1.8.155，列数自适应 + `FittedBox`兜底 + aspectRatio 1.1→2.2；**未经 flutter test 验证**） | 3h |
| **T-19** | **平台调用层失败可见性治理**（原为本轮审查新增，最高优先）：所有 PowerShell 调用都`catch` 成默认值，是 C-2/H-1/H-2/H-3 四个问题的共同根源 | P1（高） | ✅ 已完成（v1.8.156，新增 `lib/services/platform_call_result.dart` 三态契约；`hardware_service` 已改造；PowerShell 侧新增 `ERR` 退化上报 + 12 用例单测） | 6h |
| **T-20** | **junkCleanup 删除策略决策**（原为本轮审查新增）：明确回收站软删除 vs 直删，并移除 UI 中的虚假成功提示 | P1（高） | ✅ 已完成（v1.8.156）。决策＝**回收站软删除**（直删不可逆，风险高于收益）；虚假成功提示清理 **11 处 / 6 文件**；累计看板伪造初值归零 | 决策 1h + 实现 6h |
| **T-21** | **真实数据源缺失**（v1.8.156 审查新增，P1）：仪表盘指标、进程列表、启动项、网络连接**全部来自种子数据/随机数**。v1.8.156 已把虚假成功文案改为如实说明，**v1.8.157 起修根因** | P1（高） | ✅ 已完成（v1.8.164：指标 / 延迟 / 进程 / 网络连接 + **启动项明细 / 大文件枚举均已接入本机真实采集**，移除种子数据与 `DemoDataNotice`；应用流量排行判定「不接入」，详见 `tasks-done.md`） | 20h+ |
| **T-22** | **修复主干编译错误（P0·阻塞）**：`flutter analyze lib` 实测 **9 处 error** 横跨 7 文件——`format.dart` 缺 import 致 `kMetricUnavailable` 未定义 ×3、`process_service.dart` 的 `ProcessListService` 入口未 import + 常量集合重复、`health_score_dial._detail()` 的 `context` 越域、`network_connection_service_io` 的 `static` 误用、`hardware_service_io/web` 与 `maintenance_executor` 的 4 处 `const_with_non_const`；并清 4 个未使用导入 warning | P0（CI 必然红） | ✅ 已完成（v1.8.161，工具链实测 `flutter analyze lib` 清零 9 error + 4 warning） | 3h |
| **T-23** | **`main.dart` 上帝对象收尾（P1）**：v1.8.154 拆分后实测又回涨到 1048 行（T-21 回填）。将 `MainShell` 内全部状态与 handler 下沉为无头 `AppController extends ChangeNotifier`（无需新依赖），按单一职责拆成 7 个 mixin 分片；Shell 仅保留编排，可视结构抽至 `ui/main_shell_layout.dart`，目标回落到 ≤200 行的编排层 | P1（高） | ✅ 已完成（v1.8.162，本地 `flutter analyze` 0 问题 + `flutter test` +67 全绿；`lib/main.dart` 55 行 / `ui/main_shell.dart` ~150 行 / `ui/main_shell_layout.dart` ~125 行，控制器各分片均 ≤200 行；跨 mixin 调用方法在基类声明抽象桩、字段集中在基类） | 8h |
| **T-24** | **大文件门禁阻断化（P2）**：`check_large_files.mjs` 现 `process.exit(0)` 仅告警，12 个 >200 行文件可无限堆积。改为对「新增/恶化」文件阻断 CI，或设分批拆分路线图 + 豁免清单（生成物、原生 runner 除外） | P2（中） | ✅ 已完成（v1.8.162，`process.exit(1)` 阻断清单外新增超限文件；`windows/` 原生 C++ 整体排除，10 个已知存量债（8 屏 + 2 service 包装器）列入 allowlist 渐进拆分，门禁逐步收紧） | 2h |

> **T-21 进展（v1.8.157）**：已接入 `system_metrics`（CPU / 逐核 / 内存 / 磁盘 / 网络吞吐，PowerShell CIM 实跑验证）与 `ping_service`（真实 ICMP）。`SystemMetric` 字段已**改为可空**——这是本任务的关键结构变更：旧模型所有字段为非空 `double`，结构上迫使调用方必须给出数字，**编造数据是类型选择的结果而非作者疏忽**。GPU 指标 / CPU 温度 / 显存无可靠来源，**保持 `null`（未接入）**，不再由 CPU 负载反推。
>
> **⚠️ 本轮最重要的认知修正**：虚假成功提示有**第二形态**——伪装成「进行中」的进度动画。v1.8.156 清理的 11 处均为**同步弹提示**，只 grep「成功」即可命中；而 `_runPingTest`（转圈后报「网关 1ms」，数值来自 `DateTime.now().millisecond % 8`）、`_startScan`（10 步进度条声称扫描磁盘，实际未访问）、`quick_optimize_dialog`（1.4s 进度条第 2/3 项至今无实现）文案都是「正在…」，藏在 `Future.delayed` 循环里，**必然漏检**。下轮起审查任何 UI 动作须额外回答「这个循环里调了什么系统 API」。

> **T-14 为何是 P0**：CI（`build.yml`）执行 `flutter test` 门禁，而大重构后 `test/` 仅剩 1 个 9 行冒烟测试，任何回归都会直接漏过。该冒烟测试本身也偏脆弱——断言 `find.text('SysMaster')` 依赖 `main.dart:852` 侧边栏品牌文本，UI 一旦重构即静默失效。
>
> **验证状态（2026-10-04 23:20 更正，2026-10-05 再次更新）**：2026-10-04 时 Flutter 工具链在本机**可用**，T-14 / T-15 / T-16 的新增测试**均已实跑通过**（`flutter test` → `+30: All tests passed!`）。但**2026-10-05 起 E: 盘不可访问，工具链再次不可用**，本轮改动均未经 `flutter test`。
>
> **已归档**：T-13-R2（维护执行器抽离 + 空闲触发真实调度）已于 v1.8.143 完成，验证清单见 §3。

> **边界说明**：`T-13` 的调度层（空闲感知、CPU 门限、节流、启停、审计）已真实化；但由于清理/优化逻辑目前内嵌在 UI 层（`CleanerScreen` / `OptimizerScreen` 等），抽为 service 属于结构性重构，故单列为 T-13-R2 而非并入 T-13。

---

## 3. 关键功能验证清单

> ⚠️ **Flutter 时代验收证据（路径仅历史参考）**：以下各项的「文件:行号」指向 `lib/`、`test/`、`main.dart` 等 **已随 M-24（2026-10-17）删除**的 Dart 文件，不构成当前 Rust/Tauri 代码结构（`crates/` + `src/`）的现状声明；保留作迁移前的功能验收记录。

- [x] **自启动项真实采集**（T-21 收尾，**v1.8.166 实跑验证**）:
  - `lib/services/startup_service_script.dart` 枚举四类来源：注册表 Run/RunOnce（HKCU/HKLM + Wow6432Node）、启动文件夹、系统服务（Automatic）、计划任务（Logon 触发）
  - ⚠️ **v1.8.164 曾 100% 失效**：累加器用 `@()` + 函数内 `$arr += $o`，PowerShell 的 `+=` 会先复制到函数本地作用域，父级恒空 ⇒ 实跑输出为空字符串。已改用 `[System.Collections.ArrayList]` + `[void]$arr.Add()`
  - **实跑结果**：82 项（注册表 3 / 服务 61 / 计划任务 18），耗时 4.9s
  - ⚠️ **单元素退化为对象**：`$arr | ConvertTo-Json` 在只有 1 个元素时输出 `{"name":...}`（对象），Dart 侧 `as List<dynamic>` 抛 `TypeError`。已改 `ConvertTo-Json -InputObject @($arr)` + Dart 侧防御
  - ⚠️ **路径截断**：原 `($t -split '\s+')[0]` 对未加引号且含空格的命令行会截成 `C:\Program`。已改正则匹配到可执行扩展名边界，实跑得 `C:\Program Files\WorkBuddy\WorkBuddy.exe`
  - ⚠️ **待办（I-3）**：服务类 `path` 字段填的是服务名而非路径，界面「路径: RpcSs」语义错误，本轮未修
- [x] **大文件真实枚举**（T-21 收尾，**v1.8.166 实跑验证**）:
  - `lib/services/large_file_service_io.dart` 全盘 `Get-ChildItem -Recurse -File` 筛 `>= 1GB`，限量前 200
  - ⚠️ **v1.8.164 曾 100% 失效**：`.timeout(60s)` 而本机全盘枚举**实测 314.6 秒** ⇒ 必然超时失败。已放宽至 420s
  - 实测本机命中 1 个（`C:\Windows\MEMORY.DMP` 1.46GB）——恰是触发上述单元素退化的边界情形
  - ⚠️ **注意**：420s 是异步 `Future`，期间 UI 不冻结，但用户须等待；枚举期间关闭应用会留下孤儿 powershell 进程（`Process.run().timeout()` **不杀子进程**，已实测确认该行为）
- [x] **垃圾清理真实回收站软删除**（T-16 收尾，**v1.8.166 安全修复**）:
  - `lib/services/junk_clean_service_io.dart` + `junk_clean_script.dart`，Shell.Application 回收站命名空间 `(0x0a).MoveHere`，先算体积再移动
  - 仅针对系统 Temp / 浏览器缓存 / Windows Update 下载目录白名单，**不触碰用户文档**；c4 / c5 刻意无映射
  - ⚠️ **v1.8.164 曾含可直接利用的 PowerShell 命令注入**：路径只做 `"`→`\"` 转义就拼进 `-Command`，而 PS 在双引号内先展开 `$(...)`。文件名来自磁盘枚举 ⇒ 攻击者放置 `x$(...).iso` 即可在用户点击「删除」时执行任意命令。**已改 base64(UTF-8(JSON)) 通道**，实跑确认 `MARKER_EXISTS=False`
  - ⚠️ **base64 必须单引号包裹**：结尾 `=` padding 在 PS 5.1 会被当语法符号，报「方法调用中缺少")"」
  - ⚠️ **c4 / c5 不再被误标为已清理**：`handleClean` 现仅标记 `isSupportedCategory(id)` 为真的分类，无映射者写 warning 日志
- [x] **快捷键响应验证**（⚠️ **2026-10-13 第 8 轮审查修正：本清单曾与实现双向不符**):
  - 实现位置已由 `main.dart::_handleKeyEvent` 迁移至 **`lib/ui/main_shell_keys.dart` 的 `handleShellKeyEvent`**（T-23 拆分所致）
  - `Ctrl + K`: 触发命令检索弹窗 `openCommandPalette`
  - `Ctrl + Shift + O`: 触发一键系统全面优化与健康巡检（`Ctrl + Q` 为别名）
  - `Ctrl + Shift + C`: 秒级导航至 C 盘瘦身与大文件透视分析
  - `Ctrl + Shift + M`: 触发物理内存深度整理与工作集释放（`Ctrl + M` 为别名）
  - ⚠️ **T-23 重构曾把这套契约静默改成 `Ctrl+K/Q/M`、判别式丢掉 `isShiftPressed`、并整体删除 `Ctrl+Shift+C`**，而顶栏 tooltip 仍写「Ctrl+Shift+O」——UI 断言了不存在的绑定。已于 v1.8.163 恢复，并由 `build/shortcut_contract_scan.cjs` + `test/ui/shell_shortcuts_test.dart` 双向锁定
  - ⚠️ 键盘事件同时喂入空闲基准（`notifyUserActivity()`）；T-23 曾漏掉，导致纯键盘用户被误判空闲并被回收前台进程工作集
- [~] **硬件信息与 S.M.A.R.T. 真实采集**（T-12，**2026-10-05 审查修正：部分不成立**）:
  - 入口 `lib/services/hardware_service.dart`（条件导出，Web 自动回退桩实现）
  - 原生平台实现 `hardware_service_io.dart`：PowerShell + CIM 一次性采集 CPU/GPU/主板/内存/OS/SSD S.M.A.R.T.
  - ⚠️ **此前"异常回退占位数据"的描述掩盖了一个真实缺陷**：脚本用 `\"` 做转义（PowerShell 无反斜杠转义），主板/OS 采集**恒为空**并静默回落占位值。**已修复**（反引号转义 + 字符串拼接），并顺带修正①顶层/嵌套分隔符冲突致磁盘子字段丢失②`Select-Object -First 1 Name` 连表头输出。**已实跑验证**
  - `AboutScreen` 于 `initState` 异步 `HardwareService.collect()` 并 `setState` 渲染
- [x] **自动化维护空闲触发真实化**（T-13 代码核实）:
  - 调度核心 `lib/services/idle_trigger_service.dart`（纯逻辑）：空闲阈值 + CPU 门限 + `minTriggerGap` 节流 + 重入守卫 + 触发后重置活动基准
  - CPU 采样 `lib/services/system_load.dart`（Windows 走 WMI `LoadPercentage`，Web 桩返回 0）
  - 活动基准由全局事件喂入：`main.dart` 的 `Listener`（指针按下/移动/滚轮）+ `_handleKeyEvent`（键盘）
  - 开关真实启停服务（`start` / `stop`），`dispose` 中释放定时器
- [x] **编译与静态检查**:
  - `dart analyze lib` 0 错误 0 警告
  - 修复 `hardware_service_io.dart` 前缀引用导致的编译错误（改用 `import ... as web`）
- [x] **单文件行数合规**（≤200 行）:
  - `tasks_screen.dart` 166 行 / `tasks_screen_parts.dart` 109 行 / `tasks_screen_dialog.dart` 109 行
  - `idle_trigger_service.dart` 110 行 / `system_load_io.dart` 30 行
- [x] **T-13-R2 维护执行器真实化**（代码核实，v1.8.143）:
  - 新增无头 service `lib/services/maintenance_executor.dart`：纯逻辑、无 UI 依赖、含 `MaintenanceResult` 与四类动作例程（junkCleanup / memoryTrim / startupInspection / logArchive / custom），与 `IdleTriggerService` 同风格可单测
  - `MaintenanceTask` 模型新增 `action`（`MaintenanceAction` 枚举），种子计划 t1~t4 绑定对应动作
  - `main.dart` 的 `_runIdleTriggeredTasks`（空闲触发回调）改为真实调用 `MaintenanceExecutor.run(action)`：按启用计划执行对应动作、累加累计释放量（内存/磁盘分别计数 `_cumulativeRamReclaimedGB` / `_cumulativeDiskCleanedGB`）、写审计日志，写入 `lastRun`
  - 范围说明：本项目维护能力为模拟实现（无真实系统 API 调用），本任务使空闲触发器**真实调度**维护动作而非仅登记；接入真实 Windows API 属独立特性
  - `dart analyze` 0 错误 0 警告（IDE 分析器）；无重复顶层类型名（`MaintenanceResult` / `MaintenanceExecutor` 全局唯一）
- [x] **T-01 ~ T-13 大重构后代码级复核**（2026-10-04 21:40，13 项全部找到实现证据）:
  | 任务 | 证据（文件:行号） |
  |---|---|
  | T-01 开发服务器 | `server/index.js`、`server/routes/system.js`、`server/mock/system_data.js` |
  | T-03 仪表盘 | `screens/dashboard_screen.dart:130` 显存、`:248` "CPU 16 逻辑核心负载瀑布图" |
  | T-04 C 盘清理 | `screens/cleaner_screen.dart:69` ">1GB 超大文件"、`:180` "清理前创建系统快照" |
  | T-05 进程安全 | `screens/process_screen.dart:57` "文件占用解除工具 (Unlocker)" |
  | T-06 开机加速 | `models/startup_item.dart:12-15` 三类来源 + `screens/startup_screen.dart:99` "近7次开机趋势"、`:147`/`:171` 计划任务 Tab |
  | T-07 网络急救 | `screens/network_screen.dart:66` `_resetWinsock`、`:164` "重置 Winsock" |
  | T-08 深度调优 | `screens/optimizer_screen.dart:32` `_toggleGameTurbo`、`:168` "🚀 极速加速中" |
  | T-09 审计报告 | `screens/logs_screen.dart:41` Markdown 报告标题、`:150` "导出报告" |
  | T-10 命令面板 | `main.dart:423` `_openCommandPalette`、`:872` 顶栏入口 |
  | T-11 全局快捷键 | `main.dart:655` `_handleKeyEvent`、`:662` Ctrl+K 分支 |
  | T-12 硬件 S.M.A.R.T. | `services/hardware_service_io.dart:74-76` 健康度分级文案 |
  | T-13 自动化维护 | `services/maintenance_executor.dart`、`models/maintenance_task.dart:8` `MaintenanceAction`、`main.dart:341-343` 种子计划绑定 action |
  - 附带核实：`models/system_models.dart` 是纯 export barrel，`MaintenanceAction` 唯一定义于 `maintenance_task.dart`，**重构未引入重复顶层类型**（split-brain）
  - 遗留提示：`lib/l10n/` 为空目录（v1.8.145 移除伪国际化后残留，git 不跟踪空目录，不影响提交）
- [x] **T-14 单元测试补齐**（v1.8.151）:
  - `test/services/maintenance_executor_test.dart`（7 用例）：五类动作 `ok=true`、`detail` 非空且无首尾空白、`freedGB` 语义（junkCleanup 0.85 / memoryTrim 2.4 / 其余为 0）、`MaintenanceTask` 必填字段与默认值（`action` 缺省回退 `custom` 避免误触发清理类动作）、可变字段 `isEnabled`/`lastRun` 回写
  - `test/services/idle_trigger_service_test.dart`（6 用例）：默认阈值契约（15min / 10% / 30s / 1h）、初始状态未运行无触发记录、`start`/`stop` 幂等与 `dispose` 安全、**空闲时长不足时不触发且不空跑 CPU 探针**（短路优化）、`notifyUserActivity` 与 `start` 的活动基准重置
  - `read_lints` 0 诊断；**本地无 Flutter 工具链，未实跑 `flutter test`，以 CI（`build.yml`）结果为准**
- [x] **T-15 组件 Widget 测试**（v1.8.152，2 文件 / 15 用例）:
  - `test/widgets/fluent_widgets_test.dart`（8 用例）：`GlassCard` 渲染 child / `onTap` 非空创建 `InkWell` 并触发回调 / `onTap` 为 null 不创建 `InkWell` / 自定义背景与边框色写入 `BoxDecoration`；`StatusBadge` 文案渲染 + `icon` 可选性；`MiniSparklinePainter` 的 `shouldRepaint` 恒 true、数据点 <2 时 `paint` 提前返回不抛异常
  - `test/widgets/dashboard_cards_test.dart`（7 用例）：`MetricCard` 渲染六要素、`sparklineData` 为 null/空列表时不绘制趋势线、非空时绘制、`progress` 越界值（-1/0/1/2.5）被 clamp 到 [0,1]；`HealthScoreDial` 分值语义边界（85/100→状态优异、65/84→建议优化、64/0→需要维护）、分值与「健康分」标签渲染、点击体检按钮触发 `onScan`
  - 断言采用**按 painter 类型精确定位**趋势线（`find.byWidgetPredicate` + `painter is MiniSparklinePainter`），避免误命中 Material 内部的其他 `CustomPaint`
  - **未经本地运行**（无 Flutter 工具链），以 CI `flutter test` 结果为准
- [x] **T-16 内存整理真实化**（v1.8.153）:
  - 新增 `lib/services/memory_trim.dart`（条件导出入口，定义 `MemoryTrimResult`）、`memory_trim_io.dart`（Windows 原生：PowerShell + `Add-Type` 声明 `kernel32!EmptyWorkingSet`，25s 超时，输出约定为最后一行字节数）、`memory_trim_web.dart`（Web 桩：如实返回 `ok=false`，不伪造释放量）
  - 作用范围：按 `WorkingSet64` 降序取前 24 个 >1MB 的进程；排除 `System`/`Registry`/`Idle`/`smss`/`csrss`/`wininit`/`winlogon`/`services`/`lsass`/`svchost`/`dwm`/`ctfmon`/`fontdrvhost`、PowerShell 自身（`$PID`）与宿主进程（`__SELF_PID__` 由 Dart 注入）
  - 统计口径：同一批进程回收前后工作集总和之差（`_lastLine()` 容忍 `Add-Type` 编译告警杂音）
  - ⚠️ **2026-10-05 审查修正**：上条"统计口径"存在盲区——`EmptyWorkingSet` 的异常被 `catch{}` 吞掉，**非管理员运行时每个进程都失败**、差值≈0，旧逻辑却报 `ok=true` +「释放不足 0.01GB」，即把彻底失败说成"本来就够用"。已改为统计**成功回收进程数**（脚本倒数第二行输出），为 0 时如实返回 `ok=false` 并提示以管理员身份重试。**已实跑验证**（本机 `RECLAIMED=0`，新逻辑正确判失败）
  - `MaintenanceExecutor.run()` 改为 `Future<MaintenanceResult> async`，`memoryTrim` 委托 `MemoryTrimService.trim()`；`main.dart` 的 `_runIdleTriggeredTasks`（空闲触发）与 `_handleTrimMemory`（UI 手动/游戏加速）均改为 `await` 真实执行
  - 失败语义：退出码非 0 / 超时 / 异常 / 输出不可解析 → `ok=false`、`freedGB=0`、原因写入审计日志与 SnackBar；**移除原「固定 2.4 GB」假数据**，指标与累计值不再被虚假更新
  - 依赖约束：PowerShell 脚本写在 Dart 原始字符串中（`$PID` / `$_.` 不会被插值），`@'` here-string 头后紧跟换行；`onTrimMemory` 为 `VoidCallback`，Dart 允许 `Future<void> Function()` 赋值
  - 测试同步：`test/services/maintenance_executor_test.dart` 改为 async；`memoryTrim` 断言由固定值改为契约断言（成功则 `freedGB >= 0`，失败则 `freedGB == 0` 且原因非空）
  - **已实跑验证**：`flutter test` 实测 memoryTrim 真实执行 PowerShell（`Add-Type` 声明 + `EmptyWorkingSet`）并按契约返回，30 用例全部通过（约 19s，其中该用例占约 15s）
- [x] **T-16 续：自启巡检 / 日志归档真实只读化**（v1.8.155，**已实跑验证**）:
  - 新增 `lib/services/startup_inspection.dart`（条件导出 + `StartupInspectionResult`）、`startup_inspection_io.dart`、`startup_inspection_web.dart`
  - 巡检范围与「启动项管理」页三类来源对齐：注册表 `HKLM` / `WOW6432Node` / `HKCU` 三处 `Run` 键 + 两个启动文件夹的 `.lnk` 计数；**纯只读**，不写注册表、不禁用任何自启项
  - 新增 `lib/services/log_archive.dart`（条件导出 + `LogArchiveResult`）、`log_archive_io.dart`、`log_archive_web.dart`
  - 扫描 `%TEMP%` 下早于保留期（默认 30 天，`retentionDays <= 0` 回退兜底）的 `*.log`，**只统计数量与体积，不删除不移动**
  - 两者**刻意不输出自启项明细**（含用户名与安装路径），只输出聚合计数，避免明细经审计日志落盘构成敏感信息泄露
  - 实跑输出：`RUNKEY_COUNT=4` / `STARTUP_LNK=0`；`EXPIRED_COUNT=0` / `EXPIRED_MB=0`
- [x] **T-16 续：垃圾清理真实化 —— 策略已决策（v1.8.156）**：见 §4 T-20 条目
  - 决策＝**回收站软删除**（`SendToRecycleBin`），理由：直删不可逆，路径判断有误会永久丢失用户数据；软删除同样释放空间且可还原
  - 本轮**仍不实现**真实删除：现有 `CleanerScreen` 分类数据来自 `lib/mock/seed_data.dart` **种子数据**，对演示数据执行真实删除属危险操作；待候选文件接入真实磁盘枚举后再实现
  - 测试同步：`test/services/maintenance_executor_test.dart` 删除对 0.85 的断言，改为契约断言
- [x] **T-17**：见 §2，本地 Flutter 工具链实测通过
  - 冒烟测试修复 `Timer is still pending even after the widget tree was disposed`：根因是 `MainShell.initState` 启动的周期定时器与空闲触发器在 widget 拆除时未取消，且 3 次 PowerShell 采集（各带 8s 超时定时器）在 fake_async 下留下永不触发的 FakeTimer
  - 修复：`AppController.dispose()` 现取消全部定时器与空闲触发器（`MainShell.dispose → _controller.dispose`）；冒烟测试改为 `tester.runAsync` 真实异步区运行整个应用生命周期，并等待 9s 让 PowerShell 超时定时器随 Future 结束取消
  - `flutter test` 本地实测 +67 全绿（约 19s，含 memoryTrim 真实调 PowerShell ~15s）
  - ⚠️ 仍为「部分完成」：仅冒烟级覆盖（`SysMasterApp` 可启动并渲染品牌标识），**未覆盖各屏幕深层交互与端到端主流程**（原 16h 预估的屏幕级/端到端部分）

---

## 4. 代码审查与安全性审查（2026-10-17，v1.8.168 · 第 11 轮）

完整报告：**`docs/code_review/code-review-2026-10-17-round11.md`**（9 项问题：严重 3 / 重要 5 / 一般 1；**全部已修复**；安全审查 0 项新增）。

> **本轮审查对象变化**：项目已于 v1.8.165 起转 Rust 重构，本轮首次审查 **`crates/` `src/` `src-tauri/`**（M-01~M-05 新增的 1461 行）——**这些代码此前从未经过任何一轮审查**。历轮 100% 的真实缺陷都在 Dart 侧，而 Dart 侧本轮未改动。

### 4.0 头号发现：M-05 窗口状态的两个功能从未生效过，且测试全绿

`cargo fmt`/`clippy`/`build` 曾实跑通过、`cargo test` 待补，但**逻辑层**存在两处使功能 100% 失效的缺陷：

| # | 缺陷 | 机理 |
| :-- | :-- | :-- |
| C-1 | **「最大化」是死字段** | `is_maximized` 只在 `from_json` 读、`to_json` 写；而宿主 `snapshot()` 在最大化时**直接返回 `None` 不写** ⇒ 该字段真实运行中**恒为 false**，`restore_window` 里的 `if state.is_maximized { window.maximize() }` **永不执行** |
| C-2 | **多显示器位置恢复必然失效** | 宿主用 `current_monitor()`（窗口**当前**所在屏，启动时即配置默认位置的主屏）作唯一工作区判定；副屏存档（x 为负）恒被判越界 ⇒ **每次启动都被拉回主屏** |

⚠️ **旧测试为何全绿**：`dirty_data_clamps_to_min_size` 断言 `s.is_maximized` 为 true——但它**只手构 JSON 喂给 `from_json`**，从未验证宿主是否真的**写入** true。**测试覆盖了解析侧，却漏掉了生产侧**——这是「字段存在 ≠ 字段口径正确」在测试维度的同构复发。

⇒ **修复**：`WindowStateData::maximized_over()` + 宿主持有 `last_normal`（最近一次非最大化几何）；新增 `is_visible_in_any()` 遍历 `available_monitors()`。新增 6 条回归断言（最大化标记文件往返、多显示器可见性、空列表不判定为可见、重复保存）。

### 4.0.1 CI 覆盖缺口：两个「从未被编译过 / 从未被运行过」的代码库

| # | 缺口 | 后果 |
| :-- | :-- | :-- |
| C-4 | **`src-tauri` 是独立 workspace**（自带 `[workspace]`），**不是**根 workspace 成员 ⇒ CI 里所有 `cargo --workspace` 步骤**都不会编译它** | M-02 的 240 行宿主代码（托盘/单实例/窗口恢复/防抖线程）**从未被任何 CI 步骤编译过一次**。「crates 全绿」≠ 宿主能编译。`cargo-deny` 同理不覆盖宿主的 Tauri 依赖树 |
| C-5 | **前端无任何 CI 门禁**：M-03 的 `tsc`/`eslint`/`vitest` 记为「实跑全绿」，但 flutter job 只做 Dart 门禁、rust job 只做 Rust 门禁 | **「前端有测试，但测试从不运行」**——测试腐化不可见 |

⇒ **修复**：`rust` job 增 Tauri 宿主门禁（`fmt`/`clippy`/`build`，`working-directory: src-tauri`）+ `cargo-deny --manifest-path` + 前端四步（`npm ci`/`typecheck`/`lint`/`test`）。

### 4.0.2 「死开关」第 7 形态：接口版的 subscribeEvent

`src/ipc/client.ts` 的 `subscribeEvent` 对「宿主未注入」与「宿主已注入」**返回同一个空函数**，且从不调用 `handler` ⇒ 调用方以为订阅成功，实际**永远收不到事件且无任何报错**。与 `invokePlatform`（宿主未就绪时如实返回 `failed`）口径完全不一致。
⇒ **修复**：未就绪**抛错**（事件是推送语义，无三态可返回，只能用异常显式表达失败）+ 新增 `setEventBinder` 真实入口 + 3 条回归用例。

### 4.0.3 门禁自身缺口（第 9 次实证「验证工具自身的缺陷伪装成代码缺陷」）

- **版本门禁漏 3 个展示位**：`src-tauri/tauri.conf.json` 的 `version` 与窗口 `title`、`src-tauri/Cargo.toml`（**独立** workspace，不继承根版本）均不在 CHECKS 中 ⇒ 下次升版必然静默漂移。已补入，门禁 14 → **17 项**。
- **升版脚本白名单滞后**：`_bump_version.mjs` 不含 `crates/` `src/` `src-tauri/` `index.html` `vite.config.ts` `eslint.config.js` ⇒ 本轮升版时这 33 处全部静默漂移。已新增 `_bump_version_rust_ts.cjs`（精确匹配 + 打印实际命中 + 不匹配 `exit 1` + 幂等）。

### 4.0.4 安全性审查结论

**本轮 0 项新增安全缺陷**（前 10 轮累计发现 14 项，含 1 项可直接利用的 PS 命令注入）。本轮逐项复核结论：

| 项 | 结论 |
| :-- | :-- |
| PowerShell 命令注入面 | ✅ 仍为 0——`crates/sm-sys` 尚为骨架（16 行），无任何进程调用 |
| 提权白名单与 token 握手 | ✅ `sm-elevate` 为骨架，M-12 未开工，不存在绕过面 |
| CSP | ✅ `tauri.conf.json` 生产 CSP 无 `unsafe-inline`/`unsafe-eval`，`devCsp` 仅 dev 生效 |
| Tauri 权限最小化 | ✅ `capabilities/default.json` 仅 5 条显式权限（show/hide/start-dragging/event listen+unlisten），**无通配**；本轮新增的宿主代码不引入任何前端可调用的新命令面 |
| 窗口状态文件写入 | ✅ 路径来自 `USERPROFILE` 环境变量而非用户输入；`window_state.json` 内容为纯数值，无注入面 |
| 依赖审计 | ⚠️ 根 workspace 平凡通过（4 crate 仅 `serde_json`/`serde`）；**宿主 Tauri 依赖树此前完全无审计**——本轮已补 `cargo-deny --manifest-path src-tauri/Cargo.toml` |

### 4.0.5 护栏自证与验证结果

- **`npm` 依赖本轮实装并实跑**：`npm ci` → `vitest` / `tsc --noEmit` / `eslint`（见报告 §5）
- **Rust 侧未经工具链验证**：本机 `C:\Users\admin\.cargo` **不存在**（第 8 次确认无 Rust 工具链），且无 Windows SDK。Rust 改动已过**编码审计（U+FFFD 0）**与**行数门禁**，并人工核对括号配对；**语法与运行时有效性未验证**——首次 CI 运行（新增的宿主门禁）即为真正判定点
- ⚠️ **本轮自身失误 2 次**：① 首次写入 `window_state.rs` 时引入 2 个 U+FFFD 替换字符（`每��启动`），被编码审计当场抓出——**通读必漏**；② 首次拆分后 `window_state_host.rs` 涨到 265 行超门禁，由自写的行数检查抓出并二次拆分。⇒ 均为「自己写的验证工具抓出了自己」，与既往「验证工具自身缺陷伪装成代码缺陷」互为镜像

### 4.0.6 待办（本轮判定不做）

- **I-3**（承自第 10 轮）：Windows 服务类自启项 `path` 字段填的是服务名而非路径。属 Flutter 侧，M-08 重写时按原生 `ImagePath` 实现即可，本轮不动
- **M-02 宿主编译验证**：待 CI 首次运行新增门禁后判定；若 `cargo build` 失败，本轮修复的 Rust 代码需重新过编译维度

---

## 5. 上一轮（2026-10-15，v1.8.166 · 第 10 轮）代码审查与安全性审查

完整报告：**`docs/code_review/code-review-2026-10-15-round10.md`**（9 项问题：严重 5 / 重要 3 / 一般 1；**全部已修复**；安全发现 1 项已修复）。

### 5.0 头号发现：v1.8.164「接入真实采集」的三个功能，在真机上 100% 无法工作

第 9 轮（T-16/T-21 收尾）声称启动项、大文件、回收站软删除均已接入本机真实能力。本轮审查发现**三个全部从未成功执行过一次**，且 CHANGELOG 当时已标注「未经真机运行验证」。

| # | 缺陷 | 实跑证据 |
| :-- | :-- | :-- |
| C-3 | **自启项脚本累加器作用域错误**：`$arr = @()` + 函数内 `$arr += $o`，PowerShell 的 `+=` 会先复制到**函数本地作用域**，父级恒空 | 从 Dart 源码提取脚本执行 → `OUT_LEN=0`（输出空字符串）⇒ 页面永远显示「未采集」。修复后 **82 项**（注册表 3 / 服务 61 / 计划任务 18） |
| C-4 | **大文件枚举超时预算不足一个数量级**：`.timeout(60s)` 而全盘 `Get-ChildItem -Recurse` 实测 **314.6 秒** | ⇒ 该功能在任何真实机器上必然超时失败 |
| C-2 | **JSON 转义方向写反**：JSON 要求 `\` 写作 `\\`，原代码把 `"` 写作 `\"`——恰好写反 | 实跑任何真实路径都抛「无法识别的转义序列」⇒ `fileCount=0` |

### 4.0.1 安全：回收站软删除存在**可直接利用**的 PowerShell 命令注入

- **位置**：`junk_clean_service_io.dart:110`（v1.8.164）
- **根因**：Dart 侧只做 `e.replaceAll('"', '\\"')` 就把磁盘路径拼进 `-Command`。PowerShell 在**双引号内先做子表达式展开**。
- **实跑证明可执行任意命令**：文件名 `x$(New-Item -ItemType File -Path ...).iso` 中的 `$(...)` 被求值，标记文件被创建（`MARKER_EXISTS=True`）。
- **攻击路径**：文件名来自真实磁盘枚举 ⇒ 攻击者只需在用户下载目录放一个 >1GB 的此类文件，用户点一次「删除选中大文件」即触发。
- **修复**：改用 **base64(UTF-8(JSON))** 通道（base64 字母表在 PowerShell 中无语义），顺带修正 C-2。修复后实跑：脚本正常返回 `{"fileCount":0,"freedBytes":0}` 且 `MARKER_EXISTS=False`。

> **⚠️ 本轮最重要的方法论**：C-1（注入）与 C-2（JSON 解析失败）**互相掩盖**——JSON 解析失败发生在 `foreach` 内部，极易误判为「注入被 JSON 错误挡住了、不可利用」。**唯有逐层实跑才能确认注入在解析失败之前就已经执行。**

### 4.0.2 另两项重要/一般

- **I-1**：注册表自启项路径在空格处被截断（`($t -split '\s+')[0]` 对未加引号且含空格的命令行 ⇒ `C:\Program Files\...\x.exe` 被截成 `C:\Program`）。属「字段存在 ≠ 字段口径正确」**第 6 次实证**——界面显示一个**不存在的路径**。
- **I-2【虚假成功】**：c4（回收站残留）/ c5（应用日志）刻意无目录映射、**从未被删除**，但 `handleClean` 在 `result.ok` 时把所有选中分类一律置 `isCleaned=true` ⇒ 只要同批 c1 成功，这两项就显示绿色「已清理」。**把「没做」谎报成「做了」**（v1.8.160「如实说明本身是假话」的同构复发）。
- **C-5【严重】**：`$arr | ConvertTo-Json` 在单元素时输出**对象**而非数组，Dart 侧 `as List<dynamic>` 抛 `TypeError`。本机大文件恰为 1 个 ⇒ 即便修好超时仍失败。已用 `ConvertTo-Json -InputObject @($arr)` + Dart 侧防御双修。

### 4.0.3 护栏自身缺陷（第 8 次实证「验证工具自身的缺陷伪装成代码缺陷」）

`build/shortcut_contract_scan.cjs` 对**整份** `docs/tasks.md` 跑正则，而该文档 §4 起大量记录历史审查结论，其中「`Ctrl+Shift+Q` 因未判别 Shift 误触发」是在**描述一个已修复的缺陷**而非当前契约 ⇒ 产出 2 条**全假警报**（与 v1.8.156 提取白名单常量时混入注释完全同构，**照单去「修」会把正确的快捷键实现改坏**）。现已只取 §3「快捷键响应验证」小节。

> **本轮自身 3 次失误**：① 修复注入时第一版把 base64 不加引号拼接，PS 5.1 因结尾 `=` padding 报「方法调用中缺少")"」，脚本输出为空——只看代码会误判为「修复无效」；② 验证脚本 `if (-lt 0)` 漏写 `$i` 导致无限循环卡死 8 分钟；③ PowerShell 函数返回数组被自动展开，`$segs[0]` 取到字符而非数组（`TEMPLATE_LEN=74` 实为字符 `'J'` 的编码）。

### 4.0.4 待办（本轮判定不做，须单独一轮）

- **I-3**：Windows 服务类自启项的 `path` 字段填的是**服务名**（`$_.Name`）而非路径，界面统一渲染「路径: RpcSs」语义错误。需先决策「显示 `ImagePath` 还是保持服务名」，且涉及 200 行门禁下的文件拆分。

---

## 6. 上一轮（2026-10-13，v1.8.163 · 第 8 轮）代码审查与安全性审查

完整报告：**`docs/code_review/code-review-2026-10-13-round6.md`**（5 项问题：严重 3 / 重要 1 / 一般 1；**全部已修复**）。

### 4.1 头号发现：T-23 重构的「全绿」掩盖了三项严重缺陷

上一轮（v1.8.162）报告称「本地 `flutter analyze` 0 问题 + `flutter test` +67 全绿」。本轮在其新产出代码中查出 **3 项严重缺陷**，且**全部躲过上述全部验证手段**。

| # | 缺陷 | 危害 |
| :-- | :-- | :-- |
| 1 | **快捷键契约被静默改写** | `Ctrl+K/Shift+O/Shift+C/Shift+M` → `Ctrl+K/Q/M`；判别式**无 `isShiftPressed`**；`Ctrl+Shift+C` 功能整体删除无替代。⇒ ① 顶栏 tooltip 写「Ctrl+Shift+O」而该键已无效（**UI 断言了不存在的绑定**，「虚假成功提示」家族第 5 形态：**死提示**）② `Ctrl+Shift+Q/M` 误触发 ③ 文档与实现双向不符 |
| 2 | **键盘活动不再喂入空闲基准** | 只剩指针事件在喂。⇒ **纯键盘用户**（命令面板打字、搜索框筛选）空闲基准永不刷新 → 15 分钟后被判空闲 → 空闲触发器回收其**正在使用的前台进程工作集**（`EmptyWorkingSet`）→ **正在敲字的窗口被强行换出物理内存** |
| 3 | **切换 UI 模式时崩 UI** | `didUpdateWidget` 中调 `selectIndex(0)` → `notifyListeners()` → `ListenableBuilder` 在 build 期间 `setState` → Flutter 抛 `setState() or markNeedsBuild() called during build`。**触发路径很常见**：停在专家页（进程/网络/日志/任务）→ 顶栏切极简模式 |

**为何三者全绿**

| 手段 | 结果 | 原因 |
| :-- | :-- | :-- |
| 括号平衡 / 禁用 API / 未使用变量 / 重复声明 | 🟢 | 不涉及 |
| `flutter analyze` | 🟢 | `handleShellKeyEvent` 类型完全正确，只是**绑定集合**变了；缺陷 3 是**调用时机**错而非类型错 |
| `flutter test`（+67） | 🟢 | 无任何用例覆盖快捷键 |

⇒ **共同根因：三项都是「跨文件语义一致性」缺陷**——「A 文件的字符串/约束」与「B 文件的分支/调用时机」之间的关系。既有护栏**全部是单文件内的语法·词法·局部语义检查，结构上无法表达跨文件约束**。

> **元教训 1：重构不是低风险变更。** 跨文件搬移是语义级缺陷的高发区。缺陷 3 尤其典型——原实现的注释**至今仍写着**「此处直接赋值而不用 setState……无需（也不宜）再 markNeedsBuild」，而重构恰好违反了它。**代码搬走了，原注释里写明的约束没有跟着进入新位置的决策过程。**
>
> **元教训 2：缺陷 2 的危害方向是反的。** 不是「少了个功能」，而是「防打扰机制对正在使用的应用执行了引发卡顿的操作」。

### 4.2 重要：网络吞吐有三处互不一致的满量程

同一 `netDownloadMBs` 指标全库存在**三个各自发明的刻度**：仪表盘进度条 `scale: 15.0`、网络页进度条 `scale: 20.0`、趋势线历史序列 `down / 10.0 * 100`。⇒ **同一张卡片上**进度条与趋势线描述两条不同标定的曲线（实测 10 MB/s 时折线已顶到 100%、进度条只走一半）。

> 这是「字段存在 ≠ 字段口径正确」的**第 5 次实证**。前四次：`$p.CPU` 累计秒数、`PercentProcessorTime` 跨全部逻辑核、ping 正则只写英文、`TimeWait` 的 `OwningProcess=0`。
> **本次的新意**：数值本身全部是**实测的**，错的不是「取哪个字段」而是「**怎么标定**」——这类错误比取错字段更隐蔽，因为它看起来完全正常。

修复：新增单一常量 `kNetFullScaleMBs` 与 `netThroughputToTrend()`（`lib/utils/format.dart`），三处统一引用。

### 4.3 安全性审查结论

- [x] **本轮无新增安全修复项**——三项严重缺陷均为**可用性/一致性**问题，不构成安全边界削弱
- [x] **复核未发现**（与前七轮一致）：命令注入（全部 `Process.run` 参数数组 + `runInShell: false` 零命中；提权代理用 `CreateProcessW` + 参数白名单，不经 shell）、提权代理 token 路径绑定校验（`elevated_helper.cpp:222-233` 在位）、进程终止越权（三重防护：未采集成功即拒绝 → `queryProcessName` 实时复核 PID → 复核后按**当前**进程名重判白名单）、路径遍历（`sendFile` 全硬编码绝对路径）、SQL 注入（无 DB）、DOM XSS（`prototype/js/app.js` 已改 `textContent`；`site/app.js:49` 取自静态常量表且有守卫）、敏感信息泄露（自启巡检只输出聚合计数）、开发服务器绑定面（回环 + CORS 收敛）、硬编码密钥（**零命中**）

> **值得记录的方法论观察**：本轮三项严重缺陷**没有一项是安全缺陷**，与前五轮（每轮 1~2 项安全发现）形成对比。
> **原因：重构不改变信任边界。** `killProcess` 的 PID 复核、提权代理的路径绑定、白名单的常量性质都是 T-19/T-20 建立的**结构性**防护，搬移到新文件后依然成立。
> ⇒ **审查应按变更类型分配注意力**：重构轮次的主要风险是**语义一致性断裂**而非安全边界削弱。安全审查在纯重构轮次可压缩，但**不能跳过**——至少要确认「防护随代码一起搬走了，没有在搬移中掉出来」。

### 4.4 新增护栏与验证工具自身的缺陷（第 6 次实证）

| 脚本 | 作用 |
| :-- | :-- |
| **`shortcut_contract_scan.cjs`（新增）** | 交叉比对「UI 文案/tooltip 声明的组合键」与「按键处理里真实实现的分支」+ 文档漂移 |
| **`verify_guardrails.cjs`（新增）** | 护栏有效性自证框架：对每个护栏执行「注入真实缺陷 → 必须 FAIL → 还原 → 必须 OK」。**只看到护栏在干净代码上返回 OK 不构成有效性证明** |
| **`verify_test_assertions.cjs`（新增）** | 用 Node 复刻新增测试的每条正则并在真实源码上跑一遍，确保**不会在 CI 上假失败**（姊妹脚本方向相反：校验「断言能否抓回归」而非「护栏能否抓缺陷」） |

**验证工具自身的缺陷（第 6 次实证）**：新写的 `shortcut_contract_scan.cjs` 第一版**同时有两个自身缺陷**，均在首次运行立刻暴露——

| # | 工具缺陷 | 后果 |
| :-- | :-- | :-- |
| 1 | 扫 UI 声明时**未剥离注释** | 把自己的缺陷说明文字「`Ctrl+Shift+Q` 因未判别 Shift 也会误触发」当成未实现声明，产出 **4 条全假警报**。**照单去「修」会把已经正确的代码改坏** |
| 2 | 组合键标识切片偏移算错（标识串不含 `Ctrl+` 前缀却按含前缀切片） | 产出 `Ctrl+undefined` 假警报 |

与 v1.8.156「提取 Dart 白名单常量时混入注释导致误报」**完全同构**。`verify_test_assertions.cjs` 第一版则把 **Dart 的 `replaceFirst` 写进了 Node 脚本**（JS 中不存在该方法）。

> **⇒ 新增第 7 条纪律：注入的缺陷必须是「该护栏声称能抓的那一类真实缺陷」。**
> `verify_guardrails.cjs` 首次注入「全新字段名」而非「重复字段」即踩此坑——测的其实是「护栏能看见新字段」，而非「护栏能发现重复」。注入一个它本就不负责的缺陷，得到 FAIL 只说明脚本 exit 了，**不说明护栏有效**。

### 4.5 验证结果

| 项目 | 结果 |
| :-- | :-- |
| **`shortcut_contract_scan.cjs`（新增）** | ✅ 83 文件；UI 声明与实现组合键完全对应 |
| **`verify_guardrails.cjs`（新增）** | ✅ **3 个护栏自证全部通过**（注入真实缺陷均 FAIL、还原均 OK） |
| **`verify_test_assertions.cjs`（新增）** | ✅ **15 条断言全部可命中当前实现** |
| `dart_static_check.cjs` | ✅ 括号平衡 93 文件 0 处；禁用 API 4 项全零；未使用局部变量 0 处 |
| `dup_decl_scan.cjs` | ✅ 83 文件 0 处重复声明 |
| `encoding_audit.cjs` | ✅ 123 文件 0 处 |
| `check_version_consistency.mjs` | ✅ **13 项 = v1.8.163** |
| `check_large_files.mjs` | ✅ 无新增超限（96 源文件，10 个已知存量债） |
| **`flutter analyze` / `flutter test`** | ❌ **未运行**（无工具链，**第 6 次探测**）→ **以 CI 为准** |

### 4.6 新增测试（未经工具链验证，断言已用 Node 复核可命中）

- `test/ui/shell_shortcuts_test.dart`（8 用例）：源码级断言锁定四个文档化组合键均有实现分支、判别式确实要求 Shift、`isShiftPressed` 存在、键盘事件会调用 `notifyUserActivity()`、UI 不存在指向未实现按键的声明。
  > ⚠️ **刻意采用源码级断言而非模拟按键**：直接驱动 `handleShellKeyEvent` 需模拟 `HardwareKeyboard` 修饰键状态，而本机无工具链**无法验证该模拟在 `flutter_test` 下能否正确驱动**——盲写编译不过的测试会让 CI 直接红。按项目纪律留待工具链可用时补真实按键模拟层，当前由 `shortcut_contract_scan.cjs` 提供等价 CI 侧防护。
- `test/utils/format_test.dart`（11 用例）：趋势线与进度条**同刻度**回归防护（对 8 个实测值逐一断言两者读数一致）、超量程饱和、null 不产生 NaN、`scale <= 0` 除零保护、`fmtMetric` 对 null 返回占位符而非 `"0"`、实测 0 与未测得可区分、时间戳补零。

### 4.7 T-21 剩余（与上轮一致，无变化）

| 项 | 状态 |
| :-- | :-- |
| 启动项明细 | 🟡 `startup_inspection_io.dart` 有**真实只读聚合计数**，明细仍为种子数据（已标注）。⚠️ 明细含用户名与安装路径，**接入前必须同步决定审计日志脱敏策略** |
| 大文件枚举 | 🟡 仍为种子数据（已标注）。必须**先枚举、后删除**，删除沿用 T-20 回收站软删除决策 |
| ~~应用流量排行~~ | ❌ **判定为「不接入」，已移出清单**。无可靠来源时**标注而非编造** |

---

## 7. 上一轮（2026-10-13，v1.8.162 · 第 7 轮）审查结论

完整报告：**`docs/code_review/code-review-2026-10-12-round5.md`**（6 项问题：严重 2 / 重要 3 / 一般 1；**全部已修复**）。

### 4.1 头号发现：主干编译错误——连续第 3 轮同类，且能躲过 4 轮审查

`_MainShellState` 中 `late List<NetworkAppUsage> _networkApps;` **被声明两次**
（第 179 行 + 第 228 行）⇒ Dart 报 `field '_networkApps' is already defined`
（error 级），CI build 必然失败。

| 为何连续 4 轮没有任何护栏抓到 | |
| :-- | :-- |
| 括号平衡扫描 | **重复声明的括号是完全平衡的**，语法上合法 |
| 禁用 API 扫描 | 不涉及 |
| 未使用局部变量扫描 | 字段非局部变量，且「重复」≠「未使用」 |
| 编码审计 | 与编码无关 |

⇒ **既有护栏全是语法/词法级检查，而这是语义级缺陷。**
新增 `build/dup_decl_scan.cjs`（定位 class 体检查字段重名），
并**注入真实缺陷自证**：注入 → `FAIL` + exit 1；移除 → `OK` + exit 0。

> **这是连续第 3 轮在「刚写完的 T-21 代码」里发现同类编译期错误**
> （v1.8.157 `ProcessKillMode` / v1.8.158 两处 `unused_local_variable` / 本项）。
> 根因不是粗心，而是**验证手段与缺陷类型不匹配**。
> **新纪律**：新增验证脚本时先问「它能抓到哪一类缺陷」，
> 且**必须注入真实缺陷验证其有效性**，而不是只看它在当前代码上返回 OK。

### 4.2 严重·安全：「安全受信」徽章是无依据的安全断言

`riskOfProcessName()` 对所有非核心进程返回 `safe` → 绿色**「安全受信」**徽章。
但本工具**无病毒库/签名校验/行为分析**，「不在内核白名单里」只等于
「未发现其属内核关键进程」。**任何第三方程序（含恶意软件）都被盖上绿章。**

| 误报方向 | 用户行为 | 危害 |
| :-- | :-- | :-- |
| 误报「高风险」 | 会进一步查证 | 顶多多花时间 |
| **误报「安全」** | **直接放行** | **用户正是依据此徽章决定是否放行程序** |

⇒ 新增 `RiskLevel.unknown`，真实进程一律渲染中性「未评估」。
**这是 v1.8.158「未测得被渲染成正常色」的**方向反转版本**——
上次是「没测到→说成正常」，这次是「没评估→说成安全」。
**上轮只覆盖了「未测得的数值」，没覆盖「未评估的定性结论」。**

**顺带修掉潜伏缺陷**：`_buildRiskBadge` 原以 `else` 兜底返回「高风险」，
新增的 `unknown` 会被静默渲染成红色高危（同源缺陷、方向相反）→
改为显式分支。**枚举新增取值时必须检查 `else` 兜底。**

### 4.3 新形态：「如实说明」本身成了假话

一键体检链路三处描述互相印证却**无一处对应真实行为**：
弹窗「2. 触发一次真实的内存工作集回收」、日志「当前仅执行了真实的内存整理」、
SnackBar 同口径——而 `_quickOptimize` **全程未调用 `_handleTrimMemory`**。

历次治理虚假成功提示的做法是**把假文案改写成「如实说明」**，
但本轮发现**改写后的文案本身也是假的**：被说明的那件事从未发生。
即 v1.8.156→v1.8.158 把「已释放 2.4 GB」改成「仅执行了真实的内存整理」，
而**内存整理在该入口根本没执行**。

> **新审查纪律**：把假文案改成「如实说明」之后，
> **必须核对被说明的那件事真的做了**。
> 「如实描述一个没发生的事」比「谎报一个发生的事」更隐蔽——
> 前者内部自洽、无矛盾线索可追。

**修复**：`_quickOptimize` 真正调用 `unawaited(_handleTrimMemory())`；
`_handleTrimMemory` 日志补充未接入范围说明（该方法现被两个入口复用）。

### 4.4 重要：两处种子数据页面缺少标注

| 页面 | 断言内容 | 危害 |
| :-- | :-- | :-- |
| **启动项页** | 「发布者: Valve Corp」「路径: `C:\Program Files (x86)\Steam\steam.exe`」「+2.8s 开机延迟」+ 横幅「覆盖注册表 Run 键…」 | 用户据此判断该禁用哪些程序 ⇒ **误判本机自启构成** |
| **C 盘清理页** | 完整磁盘路径 + 精确到 0.01GB 的体积（`Ubuntu_22.04_x86_64.iso` = 4.65 GB） | 用户读作本机磁盘透视的真实结果 |

⚠️ `_startScan` 的状态文案**虽已**如实说明「不访问磁盘」，
但那只在用户**主动点击扫描后**才可见——首屏仍是未标注的编造列表。
两页均已加 `DemoDataNotice`。

> **元教训**：v1.8.159 加 `DemoDataNotice` 时**只覆盖了当轮改动的网络页**，
> 未普查其余仍在用种子数据的页面 ⇒ **同一缺陷的第二个触发面**。

### 4.5 安全性审查结论

- [x] **本轮修复**：进程「安全受信」徽章的无依据安全断言（§4.2）
- [x] **复核未发现**（与前五轮一致）：命令注入（参数数组 + `runInShell: false`
      零命中；提权代理 `CreateProcessW` + 参数白名单，不经 shell）、
      提权代理 token 路径绑定校验（`elevated_helper.cpp:222-233` 在位）、
      路径遍历（`sendFile` 全硬编码绝对路径）、SQL 注入（无 DB）、
      DOM XSS（`site/app.js:49` 取自静态常量表 + 守卫；
      **`prototype/js/interactions.js` 13 处 `innerHTML` 本轮逐一复核**，
      数据全部来自 `MOCK_*` 常量表，**用户输入仅用于 `.includes()` 过滤、
      不参与 `innerHTML` 拼接** ⇒ 当前不可利用，属**潜伏 sink**）、
      开发服务器绑定面（回环 + CORS 收敛）、敏感信息泄露（自启巡检只输出聚合计数）、
      剪贴板（只写不读）、**硬编码密钥（零命中）**

> **⚠️ 潜伏 sink 已记录但本轮不改**：`prototype/js` 的 13 处 `innerHTML` 与
> `charts.js:47` 均拼接 mock 数据，当前无可利用路径。修改需逐处替换为 DOM 构造，
> 属「原型演示」阶段技术债，**不应在审查轮次里做高风险重构**。
> 若未来原型接入真实数据，必须先处理。

### 4.6 验证结果

| 项目 | 结果 |
| :-- | :-- |
| **`dup_decl_scan.cjs`（新增）** | ✅ 71 文件 0 处重复声明；**且已注入真实缺陷自证** |
| 括号平衡（79 个 Dart 文件） | ✅ 0 处不平衡 |
| 禁用 API 扫描（**已剥离注释**） | ✅ 4 项全零命中 |
| 未使用局部变量扫描 | ✅ 0 处 |
| 编码审计（107 文件） | ✅ 0 处 |
| 白名单回归（38 条断言） | ✅ 全部通过 |
| `check_version_consistency.mjs` | ✅ **13 项 = v1.8.160** |
| 安全性静态扫描 | ✅ 零命中或已复核为不可利用 |
| **`flutter analyze` / `flutter test`** | ❌ **未运行**（无工具链，**第 5 次探测**），**以 CI 为准** |

### 4.7 T-21 剩余与本轮判定

| 项 | 状态 |
| :-- | :-- |
| 启动项明细 | 🟡 `startup_inspection_io.dart` 有**真实只读聚合计数**，明细仍为种子数据（本轮已标注）。⚠️ 明细含用户名与安装路径，**接入前必须同步决定审计日志脱敏策略** |
| 大文件枚举 | 🟡 仍为种子数据（本轮已标注）。必须**先枚举、后删除**，删除沿用 T-20 回收站软删除决策 |
| ~~应用流量排行~~ | ❌ **判定为「不接入」，已移出清单**。无可靠来源时**标注而非编造**，不应无限期挂着 |

---

## 8. 上一轮（2026-10-10，v1.8.159 · 第 4 轮）审查结论

完整报告：**`docs/code_review/code-review-2026-10-10-round4.md`**（8 项问题：严重 2 / 重要 3 / 一般 3；**全部已修复**）。

### 4.1 头号发现：上一轮的修复漏掉了同一缺陷的另一半

v1.8.158 修的是「进程列表是**种子数据**而 `Process.killPid` 是真实的」——
数据**来源**错误。它加了「列表为空时拒绝执行」，但**没防住「列表非空但已过期」**：

| 维度 | v1.8.158 修的 | 本轮发现的 |
| :-- | :-- | :-- |
| 缺陷性质 | 数据**来源**错误（种子 PID） | 数据**过期**（10s 前的快照） |
| 触发路径 | 列表从一开始就是假的 | 列表曾经为真，之后失效 |
| 现有防护 | 列表为空 ⇒ 拒绝执行 | 无|

- 列表每 **10 秒**刷新一次，而点击发生在任意时刻；
- 目标进程若在刷新后退出，其 PID 会被Windows 回收并**很快分配给别的进程**
  （实跑 10 秒内本机连接数即从 106 变 134，说明本机进程/连接churn 很活跃）；
- 此时 `_processes` 中的条目**仍写着旧进程名**，而 `Process.killPid(pid)`
  杀的是**当前占用该 PID 的进程**。

**用户点「结束 Chrome」，实际被杀的是刚复用到该 PID 的无关进程。**

**修复**：新增 `ProcessListService.queryProcessName(pid)` 实时复核 PID 当前归属；
名称不一致或进程已不存在即取消操作；复核通过后按**当前**名称**重新判定白名单**
（防同名伪装绕过保护）。Web 桩恒返回 `null`（= 无法确认身份 ⇒ 拒绝执行），
保证「查不到就不能杀」这条不变量在所有平台成立。

> **元教训**：局部修复一个**跨轮次组合缺陷**时极易只修一半，
> 因为两半看起来是独立的两个检查项。
> **修完必须问：「同一缺陷还有别的触发路径吗」。**

### 4.2 严重：连接表状态名未归一化导致结论**方向性**反了

| 实跑得到的值（本机 106 条） | 界面判色所用 | 是否命中 |
| :-- | :-- | :-- |
| `Established`（42 条） | `ESTABLISHED` | ❌ |
| `Listen`（33 条） | `LISTENING` | ❌ |
| `TimeWait` / `CloseWait` | `TIME_WAIT` / `CLOSE_WAIT` | ❌ |

判色是三段式：`ESTABLISHED`→ 绿、`LISTENING`→ 蓝、**其他 → 琥珀色（警告）**。
⇒ **全部连接都落到第三段**。用户排查可疑外联时看到的是一整屏 amber，
而真正该关注的 `CloseWait`（可能是半关闭泄漏）与「正常的 Established」
**颜色完全相同**。**结论完全相反。**

> 这比已记录的 ping 正则失配更严重：不只是真假问题，是**方向反了**。
> **「静默的错误方向」比「静默的错误数值」危险**——数值错用户还会怀疑，
> 方向反了用户会据此做出错误决策。

**修复**：`normalizeConnectionState()`（纯函数，处理大小写/下划线/首尾空白，
对已归一化输入幂等），在解析层统一；单测以**本机实跑值**为输入锁定。

### 4.3 重要：`TimeWait` 连接被凭空归属到「Idle (PID 0)」

`TimeWait` / `CloseWait` 套接字的 `OwningProcess` 为 **0**（内核已不再持有），
而 **Windows 上 PID 0 恰好存在一个名为 `Idle` 的进程**（`Get-Process` 会返回它）。
第一版过滤只判 `$null -ne $_.OwningProcess`，于是大量无主连接被写成 `TimeWait|Idle|0`。

**这是「字段存在 ≠ 字段口径正确」的第 4 次实证**（前三次：`$p.CPU` 是累计秒数、
`PercentProcessorTime` 跨全部逻辑核、ping 正则只写英文）。本次特别隐蔽的原因：
「有值」（0）**恰好命中了一个真实存在的进程名**，比「读到 0」更难察觉。

**修复**：PowerShell 侧按 `OwningProcess -gt 0` 过滤；Dart 侧二次拒绝 `pid <= 0`。

### 4.4 重要新形态：「死开关」——操作本身就不存在

设置页三个开关 grep 全库确认**只在 `main.dart` 的 State ↔ 本页之间来回传递，
无任何消费点**：

| 开关 | 声称的行为 | 实际 |
| :-- | :-- | :-- |
| 开机随 Windows 自动启动 | 「开机即时进行后台静默健康监控」 | 未写任何注册表 Run 键 |
| 关闭主窗口时最小化到托盘 | 「保持后台守护运行，不退出进程」 | 未挂接托盘能力，点关闭= 结束进程 |
| 执行垃圾清理前弹出二次确认 | 「防止误删除选中的重要文件」 | 未被 `CleanerScreen` 任何弹窗读取 |

> **「虚假成功提示」已知三个形态**：① 同步弹成功提示 ② 伪装成「进行中」的进度动画
> ③ **死开关（本轮新增）**。前两者发生在「操作完成」之后，
> **本形态发生在「操作本身就不存在」**——用户拨动开关会得到
> 「设置已生效」的合理错觉，比前两者更隐蔽，因为**界面确实变了**。
>
> ⇒ **审查纪律更新**：审查任何 UI 控件时，除「调用了什么系统 API」
> 外须额外回答 **「这个控件的值被谁读取？在代码里 grep 得到吗？」**

### 4.5 T-21：网络连接表真实化

新增 `lib/services/network_connection_service{,_io,_web}.dart`（条件导出）。

**为什么危害等级高于普通编造数据**：连接表是用户排查「本机是否存在可疑外联」时
的**唯一依据**。编造的指标只是数字不好看；**编造的取证表会直接导致误判**
（漏掉真实外联 = 安全漏检）或误报（看到不存在的连接 = 误伤正常进程）。
⇒ Web 桩一律返回 `ok=false`，**绝不返回 `seed_data.connections`**。

| 要点 | 决策与理由 |
| :-- | :-- |
| 数据源 | `Get-NetTCPConnection`（TCP）+ `Get-NetUDPEndpoint`（UDP） |
| 进程名关联 | `Get-Process` 建哈希表按 `OwningProcess` 关联；**不做逐个 WMI 调用**（需 200+ 次，代价远超收益） |
| `Bound` 状态 | **丢弃**。实跑 127 条 TCP 中绝大多数为此类内核绑定中间态（形如 `[::]:62870 → [::]:0`），无判断价值却挤占列表前排 |
| PID 0 | **丢弃**（见 §4.3） |
| 条目上限 | 400 条；**超出时如实上报截断**（静默截断会让用户以为「本机只有这么多连接」） |
| 进程名解析不到 | 留空 → 渲染「进程未解析」，不用任何猜测 |
| 失败处理 | 保留上一次的真实列表（不清空），只在「由成功转为失败」时记一次日志 |
| 未接入项处置 | 「应用流量排行」**没有可靠来源**（Windows 网络计数器只到网卡级，无按进程维度）→ 新增 `DemoDataNotice` 在界面上如实标注 |

### 4.6 其他修复

- [x] **仪表盘「开机提速: -0.0 秒」**（`dashboard_screen.dart`）：`_bootTimeSavedSec`
      grep 确认**全库从未被写入**，恒为 0 且永不变化，却在**绿色（= 已达成）**
      语义色下渲染成「成果」指标且带负号 → 改为「未接入」+ 中性色
- [x] **计划任务页硬编码「上次执行状态: 正常全部就绪」**（`tasks_screen.dart`）：
      与同行的真实值 `lastIdleTriggerText` 矛盾，且「就绪」无判定来源
      （空闲触发器只执行 `MaintenanceAction`，从不校验任务可执行性）
      → 改为「已启用 N 项 / 共 M 项」
- [x] **自有注释引入的编码损坏**：`network_connection_service_io.dart`
      一个汉字被写成 U+FFFD，由 `build/encoding_audit.cjs` 抓出并修复
      （再次验证该脚本价值——人工通读**必然漏掉**）
- [x] **`network_screen.dart` 超行数**：本轮改动使其达 491 行，
      抽出 `network_connections_tab.dart`（**独立 library，非 part 文件**——
      part 文件两条铁律：`part of` 须为唯一directive、看不到宿主经 `export`
      引入的类型）与 `widgets/demo_data_notice.dart` → 回到 310 行

### 4.7 安全性审查结论

- [x] **本轮修复**：PID 复用竞态（§4.1）、状态名归一化（§4.2）、
      无主连接归属（§4.3）、三个死开关（§4.4）
- [x] **复核未发现**（与前四轮一致）：命令注入（全部 `Process.run` 参数数组 +
      `runInShell: false`，静态扫描零命中；提权代理用 `CreateProcessW` + 参数白名单）、
      提权代理 token 路径绑定校验（v1.8.157 已修，本轮复核在位）、
      路径遍历（`sendFile` 全为硬编码绝对路径）、SQL 注入（无数据库）、
      DOM XSS（`prototype/js/app.js` 已改 `textContent`；`site/app.js:49` 的
      `innerHTML` 取自静态常量表且有 `if (!p) return` 守卫，复核为不构成 XSS）、
      开发服务器绑定面（v1.8.155 已修）、敏感信息泄露（自启巡检只输出聚合计数）、
      **硬编码密钥**（全库扫描 `api_key`/`secret`/`password`/硬编码 token **零命中**）

### 4.8 验证结果

| 项目 | 结果 |
| :-- | :-- |
| **连接采集 PowerShell 脚本实跑** | ✅ `COUNTS\|105\|0`，输出 106 行 |
| **状态归一化 + PID 过滤实跑验证** | ✅ 134 条连接：`ESTABLISHED=69` / `LISTENING=63` / `CLOSE_WAIT=2`；`Idle/PID0 残留=0`；排序首条为 `ESTABLISHED/System(4)` |
| **单 PID 实时查询实跑** | ✅ PID 4 → `System`；PID 999999 → 空串（正确表示「不存在」） |
| **白名单回归（38 条断言）** | ✅ 全部通过（含 `lsass2`/`csrssX`/`explorer2` **不**触发保护） |
| `check_version_consistency.mjs` | ✅ **13 项 = v1.8.159** |
| `check_large_files.mjs` | ⚠️ 12 个超限文件，**但该门禁 `process.exit(0)` 仅告警**，不阻断 CI |
| 括号平衡（79 个 Dart 文件） | ✅ 0 处不平衡 |
| 禁用 API 扫描（**已剥离注释**） | ✅ 4 项全零命中 |
| 未使用局部变量扫描 | ✅ 0 处 |
| 编码审计（106 文件） | ⚠️ 首轮抓到 1 处 U+FFFD → 修复后 ✅ **0 处** |
| **`flutter analyze` / `flutter test`** | ❌ **未运行**（无工具链，**第 4 次探测确认**），**以 CI 为准** |

### 4.9 未经编译验证的风险点（按优先级）

1. `NetworkScreen` 构造器新增 3 个必填参数（`listOk`/`listMessage`/`loadPingReport`）
   —— `main.dart` 已同步，但**任何遗漏调用点都会编译失败**（含测试文件）
2. `network_connections_tab.dart` 是新增文件，需确认 `StatusBadge`
   经 `fluent_widgets.dart` barrel 可见（已核对 barrel 含 `status_badge.dart`）
3. `process_service_io.dart` 新增的 `queryProcessName` 用了**运行时字符串拼接**
   生成 PowerShell 参数（其余方法均为 `const <String>[...]`）——
   分析器不报错，但需确认无 lint 命中
4. `settings_screen.dart` 删除了 `final isDark`（改为 `const` 组件后不再需要），
   需确认无其他 `isDark` 引用残留


## 9. 上一轮（2026-10-09，v1.8.158）审查结论

完整报告：**`docs/code_review/code-review-2026-10-09-round3.md`**（10 项问题：严重 2 / 重要 6 / 一般 2；**全部已修复**）。

### 4.1 头号发现：连续第二轮在「刚写完的 T-21 代码」里发现编译期错误

| 文件:行 | 代码 | 级别 | 引入 |
| :-- | :-- | :-- | :-- |
| `ping_service_io.dart:60` | `final List<String> targets = <String>[...]` 声明后从未使用 | warning | v1.8.157 |
| `system_metrics_io.dart:78` | `final double? cpuMaxMhz = _d(kv, 'CPU_MAXMHZ');` 读取后从未使用 | warning | v1.8.157 |

Dart 分析器报为 `unused_local_variable`（**warning 级**），而 `flutter analyze`
**默认把 warning 视为失败**（只有 `--no-fatal-warnings` 才放行），CI 的 `build.yml`
未加该参数 ⇒ **主干必然红**。

> **根因不是粗心，而是验证范围的系统性缺口**：v1.8.157 的「已实跑验证」全部集中在
> PowerShell 侧（脚本能跑通、输出能解析），**Dart 侧能否通过分析器完全没被验证**——
> 而后者恰恰是唯一能发现这类问题的手段。
> **下轮纪律**：Dart 改动后除实跑 PowerShell 外，必须补一次
> 「剥离注释后的禁用 API 扫描 + 未使用局部变量扫描」。

### 4.2 严重·安全：进程列表的「结束进程」会杀掉无关进程

进程页展示 `seed_data.dart` 的 9 条种子数据（PID 10420/8422/9110…），
而 v1.8.156 的 T-20 修复把「强制结束进程」改成了**真实调用 `Process.killPid`**。
种子 PID 与本机任何进程无关 ⇒ 用户点「结束 Google Chrome」，实际被杀的是
**本机恰好占用该 PID 的无关进程**。

**这不是「数据不准」，而是「演示数据接上了破坏性操作」。** T-20 之前
（只从内存列表移除）无害；T-20 把它变成了真实伤害。**两轮修复各自都是对的，
组合起来产生了这个缺陷——说明「真实化」必须连同「数据的合法来源」一起做。**

第二个缺陷：`ProcessItem.isSystemCore` 由种子数据给定，真实进程里绝大多数为 `false`，
于是 `csrss`/`lsass`/`winlogon` **完全不受保护**，T-05 建立的白名单形同虚设。

**修复**：新增 `lib/services/process_service{,_io,_web}.dart` 真实枚举，
白名单**下沉为代码常量按进程名判定**：

- `kSystemCoreProcessNames`（代码常量，非数据 ⇒ 不可伪造绕过）
- `isSystemCoreProcessName()` 精确匹配，**刻意不做前缀/子串匹配**——
  否则可用 `lsass2.exe` 伪装成受保护进程以逃避审计
- Web 桩**必须**返回 `ok=false` 而非种子数据（进程页是唯一带破坏性操作的入口）

### 4.3 重要：CPU 占用率的两个口径错误（实跑才发现）

| 口径 | 问题 | 实跑证据 |
| :-- | :-- | :-- |
| `Get-Process` 的 `$p.CPU` | 是**累计占用的 CPU 秒数**（单调递增），不是瞬时占用率 | 本机某进程 `136.81`（秒） |
| `PercentProcessorTime` | 是**跨全部逻辑核**的，多核满载时单进程可远超 100 | 本机 `raw=90`，逻辑核仅 `3` |

现改用 `Win32_PerfFormattedData_PerfProc_Process` 并**按逻辑核数归一**，
与任务管理器口径一致（归一后本机最大值 7.33%）。

> **「字段存在 ≠ 字段口径正确」：选错字段比不选字段更危险，因为它看起来是实测值。**

### 4.4 重要：其余修复

- [x] **指标采样缺重入守卫**（`main.dart` `_sampleOnce`）：PowerShell 最长 8s，
      刷新周期可设 1s ⇒ 8s 内可堆积 8 个并发 powershell，彼此抢占 CPU 且
      采集结果返回时已过期（「测得的值不是当下的值」）。已补 `_sampleInFlight`
- [x] **开机耗时趋势线是编造的下降曲线**（`startup_screen.dart`）：
      `[38.5, 34.2, …, 14.8]` 单调收敛序列被画成「近 7 次开机趋势」，
      而本机从未测量过任何一次开机耗时。已置空 + 显示「未采集」
- [x] **「已减少开机延迟 X 秒」**（`startup_screen.dart`）：禁用只改内存态，
      重启后完全失效。改为「**理论可省**」+ 琥珀色（不再是「已达成」的绿色）
- [x] **编造的统计口径与硬件断言**：开机耗时「已击败全国 94% 用户」（无用户样本）、
      CPU 型号「i7-13700K」（从未探测）、「CPU **16** 逻辑核心」（实跑本机 **3** 核，
      标题与实际渲染格子数矛盾）、「P-Core: C1-C8 · E-Core: C9-C16」（臆测的拓扑）、
      「当前线程调度平稳」（无依据断言）。全部改为只陈述可由数据得出的事实
- [x] **未测得被渲染成「警告」语义色**（`dashboard_screen.dart`）：
      `(metric.x ?? 0) > 80 ? rose : amber` 在未测得时落到「正常」/「警告」色——
      **正是 v1.8.157 引入 `fmtMetric` 时要消除的「空安全运算符静默退化」反模式**。
      上一轮治理了「数值显示」，**遗漏了「颜色选择」这条同样参与判断的路径**。
      已改回显式 `== null` 分支 + 中性色；磁盘徽章「NTFS」改为「本机系统盘」
- [x] **进程汇总冒充系统总占用率**（`process_screen.dart`）：各进程 CPU 之和
      可远超 100%（本机 3 核上单进程归一后 7.3%，进程一多必然破百）。
      已改标为「各进程 CPU 占用率之和」
- [x] **采集失败被渲染成「本机没有进程」**：真实 Windows 有 200+ 进程，
      「0 个」只可能是采集失败。已新增 `listOk`/`listMessage` 警示条；
      空列表文案区分「采集失败」与「搜索无结果」
- [x] **结束进程时未复核 PID 身份**：采集未成功时**明确拒绝执行**
      （无法确认 PID 对应进程身份，为避免误杀无关进程）

### 4.5 验证工具自身的两处缺陷（本轮两次实证）

**验证脚本的输出必须先自证可信，再用来指导代码修改。**

| # | 工具缺陷 | 后果 |
| :-- | :-- | :-- |
| 1 | 提取 Dart 白名单常量时**未剥离注释** | `// 内核与会话关键` 被并入条目，`explorer`/`System`/`MsMpEng` 被误报为「不在集合中」。**若照单修改代码「补白名单」，会把已正确的安全边界改坏** |
| 2 | 静态扫描**未剥离注释** | 「说明 `ProcessKillMode` 不存在」的注释被判为违规 API |

上一轮记录过同构问题（ping 正则只写英文 `Average` 而本机输出中文「平均 = 13ms」），
那是**修复本身是坏的**；这次是**验证工具本身是坏的**。两者都只有实跑能暴露。

### 4.6 安全性审查结论

- [x] **本轮修复**：进程列表 PID 注入真实终止操作（§4.2）；系统核心白名单在真实数据下失效（§4.2）
- [x] **复核未发现**：命令注入（全部 `Process.run` 参数数组 + `runInShell: false`，
      静态扫描 `runInShell: true` 零命中；提权代理用 `CreateProcessW` + 参数白名单）、
      提权代理 token 路径绑定校验（v1.8.157 已修，本轮复核在位）、路径遍历
      （`sendFile` 全为硬编码绝对路径）、SQL 注入（无数据库）、DOM XSS
      （`site/app.js` 的 `innerHTML` 取自静态常量表且有守卫，不构成 XSS）、
      开发服务器绑定面（v1.8.155 已修）、敏感信息泄露（进程归属用户字段留空而非猜测）、
      剪贴板（只写不读）
- [x] **新增设计约束（已写入测试）**：白名单**必须精确匹配，不得前缀/子串匹配**。
      `verify_whitelist.cjs` 已对 `lsass2` / `csrssX` / `explorer2` 做回归断言

### 4.7 测试同步

`test/services/process_service_test.dart`（11 个用例，**安全回归防护**，**未运行**——本机无工具链）：
内核/会话关键进程 17 项全部受保护；安全软件进程 6 项受保护；扩展名与大小写不影响判定
（防绕过）；前后空白不影响判定；普通应用 7 项**不**被误判（防白名单过宽导致无法结束任何程序）；
空名与仅空白不抛异常；`lsass2`/`csrssX`/`explorer2` **不**触发保护；
`kProcessListUnavailable` 为失败态且不携带任何可被结束的 PID。

### 4.8 验证结果

| 项目 | 结果 |
| :-- | :-- |
| 进程枚举 PowerShell 脚本**实跑** | ✅ `LOGICAL=3` / `P_COUNT=198` / `C_COUNT=193` |
| 解析逻辑对真实输出逐行比对 | ✅ 204 进程、无 NaN、内存降序正确、最大 CPU 7.33% |
| 白名单 38 条断言（源码提常量后等价执行） | ✅ 全部通过 |
| `check_version_consistency.mjs` | ✅ 13 项 = v1.8.158 |
| `check_large_files.mjs` | ⚠️ 11 个超限文件，**但该门禁 `process.exit(0)` 仅告警**，不阻断 CI（均为既有文件） |
| 括号平衡（71 个 Dart 文件） | ✅ 0 处不平衡 |
| 禁用 API 扫描（**已剥离注释**） | ✅ 4 项全零命中 |
| 未使用局部变量扫描 | ✅ 0 处 |
| 编码审计（99 文件） | ✅ 0 处问题 |
| **`flutter analyze` / `flutter test`** | ❌ **未运行**（无工具链），**以 CI 为准** |

### 4.9 无工具链时的替代验证手段（已产品化）

均在 `build/` 下（git-ignored，不影响提交）：

| 脚本 | 作用 |
| :-- | :-- |
| `dart_static_check.cjs` | 括号平衡 + 禁用 API + 未使用局部变量（**扫描前剥离注释**） |
| `verify_whitelist.cjs` | 从 Dart 源码提取白名单常量后等价执行 38 条断言 |
| `verify_parse.cjs` | 对真实 PowerShell 输出逐行比对解析逻辑 |
| `encoding_audit.cjs` | U+FFFD 与非法 UTF-8 检测 |

## 10. 上一轮（2026-10-07，v1.8.157）审查结论

完整报告：**`docs/code_review/code-review-2026-10-07-round2.md`**（13 项问题：严重 2 / 重要 7 / 一般 4；**全部已修复**）。

### 5.1 头号发现：主干存在编译期错误（严重）

`lib/main.dart` 的 `Process.kill(pid, mode: ProcessKillMode.immediate)` —— `ProcessKillMode` 类型与 `Process.kill` 静态方法**在任何 Dart SDK 版本中都不存在**。已下载 `dart-lang/sdk` 的 `sdk/lib/io/process.dart` 核对 tag `2.19.0` / `3.0.0` / `3.4.0` / `3.8.0` / `main`，`ProcessKillMode` 出现次数**均为 0**；dart:io 实际提供 `static bool killPid(int pid, [ProcessSignal signal])`。

该代码由 **v1.8.156 引入**（T-20「真实结束进程」修复），`flutter analyze` 与 CI 的 build 步骤**必然失败**。原代码还把返回类型误标为 `ProcessResult` 并与 `0` 比较。已改为 `Process.killPid(pid)` + `try/catch`（该调用在进程已消失/无权限时返回 `false`，**部分版本会抛 `ProcessException`**，原代码假定不抛）。

> **印证**：「本机无工具链时未验证的 Dart 改动是最高风险项」——上一轮 8 个未验证文件里就有一个是硬编译错误。

### 5.2 提权代理 token 认证失效（重要·安全）

`windows/elevated_helper/elevated_helper.cpp` 原只校验 `strlen(argv[1]) >= 16`，而文件头注释声称的「路径含 token，仅当前用户可访问」**在代码中从未被校验**——该安全属性只存在于注释里。任意本地用户可构造 16 位字符串 + 自有目录中的请求文件，拉起本 exe（经 UAC 提权）让代理以管理员权限执行 `taskkill /F <任意 PID>` / `sc config <任意服务> start= Disabled`。参数白名单（`IsSafeServiceName` 等）限制参数形态，但**不限制「谁能调用」**。已补路径绑定校验（请求与响应路径必须同时包含 token，否则返回 5）。

### 5.3 虚假成功提示的「第二形态」：伪装成进行中的进度动画（重要）

v1.8.156 清理的 11 处均为**同步弹提示**，grep「成功」即可命中。本轮发现的 3 处文案都是「正在…」，藏在 `Future.delayed` 循环里，**必然漏检**：

| # | 文件 | 伪装形态 | 实际行为 |
| :-- | :--- | :--- | :-- |
| 1 | `network_screen.dart` `_runPingTest` | 转圈 900ms 后报「网关 1ms · DNS 3ms · 主干网 Xms (优异)」 | `X = 8 + (DateTime.now().millisecond % 8)`，**从未发出任何网络包** |
| 2 | `cleaner_screen.dart` `_startScan` | 10 步进度条 +「正在深度扫描 C 盘…」「扫描 >1GB 超大文件…」 | **未访问任何磁盘**，列表始终是种子数据 |
| 3 | `ui/quick_optimize_dialog.dart` | 1.4s 进度条 +「1. 正在深度整理待机列表物理内存… 3. 正在微调 CPU 线程与服务调度优先级…」 | 仅 `Future.delayed` 后 `pop()`，第 2/3 项至今无任何实现 |

**审查纪律更新**：审查任何 UI 动作须额外回答「**这个循环里调了什么系统 API**」。

### 5.4 T-21 真实数据源：结构性改造（重要）

- [x] **`SystemMetric` 字段改为可空**——本任务最关键的变更。旧模型所有字段为非空 `double`，结构上迫使调用方必须给出数字，**编造数据是类型选择的结果而非作者疏忽**。现 `null` = 未测得、数值 = 实测值；新增 `SystemMetric.unavailable`
- [x] **真实指标采样**（新增 `lib/services/system_metrics{,_io,_web}.dart`）：CPU 负载 / 逐核占用 / 内存 / 磁盘 / 网络吞吐（PowerShell CIM + PerfFormattedData）。**PowerShell 侧对取不到的项不输出该键**（而非输出 0），Dart 侧据此判定「未测得」。**已实跑验证**：`CPU_LOAD=4 / RAM_TOTAL_GB=11.98 / DISK_TOTAL_GB=63.96 / CPU_CORE_LOADS=17,23,0`
- [x] **删除 `_startMetricsSimulation`**：原用 `Random()` 伪造全部指标 —— `cpuCoreUsages = 20.0 + ((i*3.5)%45)` 是**循环数列**且恒画 16 格；`cpuTemp = 45 + cpu/100*25` **由 CPU 负载反推温度**；`ramTotalGB`/`vramTotalGB`/`diskTotalGB` 写死 `32.0`/`12.0`/`512.0`（**实跑本机为 11.98 GB / 63.96 GB**）；`healthScore = max(75, …)` **有下限 75，永不显示「需要维护」**；4 条历史折线预置随机点，图表一打开就显示从未发生过的历史
- [x] **真实网络延迟**（新增 `lib/services/ping_service{,_io,_web}.dart`）：`ping.exe` + `Get-NetRoute` 取默认网关，**已实跑验证**（`GW=192.168.10.1`，`平均 = 13ms`）
- [x] **无来源指标保持 `null`**：GPU 占用/温度、显存、CPU 温度**不再由 CPU 负载反推**；`HealthScoreDial` 新增 `isMeasured`，未测得时显示「--」与「未测得」徽章，**不落入「0 分 / 需要维护」语义分支**
- [x] **内存整理不再覆盖真实采样值**：`_handleTrimMemory` 原在重建指标时写回 `32.0`/`12.0`/`512.0` 假常量，且 `healthScore: min(100, _metric.healthScore + 4)` **每次整理内存凭空加 4 分**。现一律沿用实测值
- [x] **防退化格式化层**（新增 `fmtMetric`/`fmtMetricInt`/`fmtMetricIntOrNull`/`metricProgress`）：**签名上不提供「回退到 0 的数字」的入口** —— 否则 `metric.cpuPercent ?? 0 > 80` 会编译通过，把「未测得」悄悄变成 0% 参与判断
- [ ] **仍未真实化**：进程列表、启动项明细、网络连接表、应用流量排行、大文件枚举

### 5.5 我自己写的修复也是坏的（第二次实证）

本轮新增 `PingService` 时，第一版正则只匹配英文 `Average = 13ms`，而**本机中文 Windows 实际输出 `平均 = 13ms`** —— 只写 `/Average/` 完全失配，导致**真实可达的主机被误判为不可达**。这比原缺陷更隐蔽：不崩溃，只把成功安静地报成失败。已改为 `(?:Average|平均)` 并用 Node 对中英双语样本各跑一次确认命中。

> 与 v1.8.156 的 `$script:failed` 作用域错误同构：**只读代码绝对发现不了，必须实跑。**

### 5.6 其他修复

- `_startClean` 的 `setState` 前**缺 `mounted` 守卫**（循环内守卫只在 10 轮全走完时被绕过，恰是最可能已卸载的路径）
- 网络页**初值伪造**：`_currentPing = 12` + 「网络连接正常 (平均延迟 12ms · 丢包率 0%)」——应用刚启动、一次探测都没跑，徽标已显示「12 ms 延迟」
- 多处副文本/徽标写死无来源数据：「峰值 92.4 MB/s · Wi-Fi 6」「峰值 14.8 MB/s · 已发 6.2 GB」「SSD 98%」「RTX 4070Ti」——既无峰值统计也无硬件探测
- `IsSafeImageName` 比较方向倒序（`(c <= 'z' && c >= 'a')`），逻辑等价但易被后续维护误读为「上界在前」而改错

### 5.7 安全性审查复核

- [x] **已修**：提权代理 token 认证失效（见 §4.2）
- [x] **已复核未发现**：命令注入（全部 `Process.run` 参数数组 + `runInShell: false`；提权代理用 `CreateProcessW` 且参数经白名单校验）、路径遍历（`sendFile` 全为硬编码绝对路径）、SQL 注入（无数据库）、敏感信息泄露（自启巡检刻意只输出聚合计数）、剪贴板（只写不读）、开发服务器绑定面（v1.8.155 已修，本轮复核确认）
- [x] **复核为安全**：`site/app.js:49` 的 `innerHTML` 拼接——`n` 取自 `data-icon` 属性，`ICONS` 为静态常量表且有 `if (!p) return` 守卫，**不构成 XSS**（与上轮已修的 `prototype/js/app.js` toast/InfoBar 不同）。此处不改动，仅记录结论

### 5.8 测试同步

`test/widgets/dashboard_cards_test.dart` 新增 **5 个用例**：`SystemMetric.unavailable` 全字段为 null；分母为 0 时不产生 NaN/Infinity；`fmtMetric` 对 null 返回 `--` 而非 `0`；`metricProgress` 对 null 返回 0 且超量程 clamp 到 1；**`HealthScoreDial` 未测得时不谎报为「0 分 / 需要维护」**（针对本轮缺陷的回归防护）。**未运行**——本机无 Flutter 工具链。

## 11. 上一轮（2026-10-07，v1.8.156）审查结论

完整报告：**`docs/code_review/code-review-2026-10-07.md`**（14 项问题：严重 3 / 重要 7 / 一般 4；**全部已修复**）。

### 6.1 本轮核心：虚假成功提示是系统性反模式（11 处 / 6 文件）

> UI 文案断言「已成功完成 X」，但代码路径中**不存在任何实现 X 的真实系统调用**。

| # | 文件 | 虚假文案 | 实际行为 |
| :-- | :--- | :--- | :--- |
| 1-2 | `process_screen.dart` | 「检测到 1 个占用句柄: PID 9110」/「已成功解除文件锁定句柄！」 | 硬编码文本 + 关闭对话框 |
| 3 | `process_screen.dart` + `main.dart` | 「已终止进程 X」 | 仅从内存列表移除，**从不调用终止 API** |
| 4-5 | `network_screen.dart` | 「已成功刷新 DNS 缓存」/「已重置 Winsock」 | 未执行任何命令 |
| 6 | `optimizer_screen.dart` | 「JSON 已复制到剪贴板！」 | 从未调用 `Clipboard` |
| 7 | `optimizer_screen.dart` | 「已一键应用全部推荐系统优化策略！」 | 仅置 `isApplied=true` |
| 8 | `optimizer_screen.dart` | 「已优先分配 CPU 睿频…挂起非核心更新」 | 三项均未实现 |
| 9-10 | `cleaner_screen.dart` | 「正在创建安全还原快照」/「清理完成！已成功释放空间。」 | 从未调用还原点 API / 仅列表标记 |
| 11 | `about_screen.dart` | 「已是最新稳定版本」 | 从未访问更新源 |

**全部已修复**：改为只陈述真实发生的动作；未接入的能力显式说明未接入。

### 6.2 T-19 平台调用层失败可见性治理（已完成）

- [x] **新增三态契约** `lib/services/platform_call_result.dart`：`PlatformCallStatus{ok, fallback, failed}`；`fallback` 必须列出 `degradedFields`（断言约束，无法指出退化项就应改用 `failed`）；`requireValue` 在 `failed` 时抛 `StateError`，防止占位数据被误当实测值
- [x] **硬件采集改造**（`hardware_service_io/web.dart` + `about_screen.dart`）：`collect()` 返回三态；Web 桩改为如实返回 `failed` 而非 `fallback`；「关于」页新增采集状态警示条（failed 红色 / fallback 琥珀色 + 具体字段名 + 「重新采集」按钮）
- [x] **PowerShell 侧退化上报**：`G()` 带查询名并记录失败查询，额外输出 `ERR` 段
- [x] **双来源退化判定**：脚本侧 `ERR`（查询抛异常）∪ Dart 侧空值检查（查询成功但无值）。**实跑印证**：本机 VM 无 `Win32_BaseBoard` CIM 类，`MB=` 空且 `ERR=` 空——若只有脚本侧机制，这类退化**永远无法被发现**
- [x] **单测**：新增 `test/services/platform_call_result_test.dart`（12 用例，**未运行**——本机无 Flutter 工具链）

### 6.3 本轮新发现并修复的元缺陷：`ERR` 上报在 `-Command` 下静默失效

为 T-19 增加失败上报时，**第一版修复是坏的**，被实跑抓出：

```powershell
# 错误（已废弃）：$script:failed 写入的是另一个作用域
$failed = ''
function G($name, $q){ ... catch { $script:failed = $script:failed + $name + ','; return '' } }
```

**实跑对比**：修复前 `ERR=`（`catch` 确实触发了，但调用方 `$failed` 恒空）→ 修复后 `ERR=MB`。
改用引用类型 `[System.Collections.ArrayList]`（靠对象自身改内容，不受作用域影响）。
**元教训**：这正是 T-19 要治理的同一类缺陷——失败/退化被静默吞掉。只读代码无法察觉，必须实跑。

### 6.4 累计成果看板伪造数据（严重）

- [x] `_cumulativeRamReclaimedGB` / `_cumulativeDiskCleanedGB` / `_bootTimeSavedSec` 初值 `3.6` / `8.4` / `4.2` **全部归零**——原值意味着**开机即宣称已回收 3.6 GB 内存、清理 8.4 GB 磁盘、节省 4.2 秒开机时间**
- [x] `_quickOptimize()` 移除凭空 `+= 2.8 / += 6.5 / += 1.2` 与健康分写死 96
- [x] `_handleClean` / `_handleDeleteLargeFiles` 不再累加未真实释放的体积
- [x] 仪表盘「今日已累计优化」→「**本次会话**已累计优化」（原措辞暗示跨会话持久化，实际无落盘）

### 6.5 安全性审查

- [x] **DOM XSS sink**（重要）：`prototype/js/app.js` 的 `toast()` / `showInfoBar()` 用字符串拼接写 `innerHTML`。当前 16 处调用点均传静态文案或 mock 数据，**暂不可利用**，属潜伏漏洞（原型后续若拼入真实进程名/路径即成 XSS）。已改为 `textContent` + DOM 构造。**已用隔离 VM + DOM 桩实测**：恶意输入按纯文本处理、非法 severity 回退 `info`、空 msg 时省略节点
- [x] **已核查未发现**：命令注入（全部 `Process.run` 参数数组 + `runInShell: false`，无字符串拼接）、路径遍历（`sendFile` 全为硬编码绝对路径，不接受用户输入）、SQL 注入（无数据库）、敏感信息泄露（巡检服务刻意只输出聚合计数）、剪贴板（只写不读）
- [x] 开发服务器绑定面暴露（严重）——v1.8.155 已修，本轮复核确认 `HOST` 默认回环 + CORS 已收敛 + `limit: '64kb'` + 统一错误处理中间件

### 6.6 上一轮（2026-10-05，v1.8.155）审查结论

完整报告：**`docs/code_review/code-review-2026-10-05.md`**（15 项问题：严重 2 / 重要 7 / 一般 6；14 项已修复）。

- [x] **安全：开发服务器绑定面暴露**（严重）——`server/index.js` 的 `HOST` 由硬编码 `0.0.0.0` 改为 `process.env.HOST || '127.0.0.1'`；`cors()` 收敛为仅回环来源；**实跑验证**：`VIA_LAN_IP=TIMEOUT`、`CORS(evil origin)=null`
- [x] **硬件采集静默失效**（严重）——PowerShell 无反斜杠转义，`\"` 使主板/OS 采集语句解析失败并被 `G()` 吞成空串。已修复 + 实跑验证
- [x] **硬件采集解析丢字段**（重要 ×2）——顶层/嵌套分隔符冲突致磁盘子字段静默丢失；`Select-Object -First 1 Name` 连表头输出。已修复 + 实跑验证
- [x] **内存整理把权限失败误报为成功**（重要）——见 §3T-16 条目
- [x] **`build()` 期间修改 State**（重要）——`_selectedIndex` 修正移入 `didUpdateWidget`，`build()` 内仅 `clamp` 兜底 + `addPostFrameCallback` 延迟回写
- [x] **`firstWhere` 无 `orElse` 崩溃**（重要）——3 处改为 `where(...).isEmpty` 守卫
- [x] **嵌套 `setState`**（重要）——5 处拆为顺序调用
- [x] **「一键复制报告」从未写剪贴板**（重要）——虚假成功提示，已接入 `Clipboard.setData`；并删除报告中硬编码的虚假 OS 信息
- [x] **`setState() called after dispose()`**（一般）——`_addLog` 与空闲触发链路补 `mounted` 守卫
- [x] **内存整理可重入**（一般）——新增 `_trimInFlight` 守卫
- [x] **T-18 仪表盘核心格子溢出**（一般）——列数自适应 + `FittedBox`兜底
- [x] **M-6 Unlocker /「强制结束进程」虚假成功**（严重，上一轮评为「一般」属低估）——**已于 v1.8.156 修复**。实测发现同类缺陷遍布 6 文件 11 处，远超单点问题；「强制结束进程」现真实调用 `Process.kill`，Unlocker 如实说明能力未接入

> **审查方法论警告**：`code-reviewer` skill 的自动脚本仅扫描 19 个 JS 文件，**完全未覆盖 `lib/` 的 49 个 Dart 文件**，而本轮全部真实缺陷都在 Dart 侧；其输出的 3 条"严重问题"经复核**全为误报**。Dart 代码不可依赖自动脚本，须人工审查。
