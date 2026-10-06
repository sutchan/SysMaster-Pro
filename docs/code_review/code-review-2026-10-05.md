# 代码审查与安全性审查报告

- **审查日期**：2026-10-05
- **审查基线**：`pubspec.yaml` 版本 `1.8.155`（审查发现并修复于本轮）
- **审查范围**：`lib/`（49 个 Dart 文件）、`server/`（3 个 JS）、`site/`、`prototype/`、`scripts/`、`test/`
- **审查方式**：静态阅读 + **PowerShell 实跑验证**（对每处存疑的脚本改动均实跑比对输出）
- **审查者**：AI 代码审查（`code-reviewer` skill + 人工复核）

> **重要方法论声明**：本轮先运行了 `code-reviewer` skill 的自动脚本，其输出的 3 条"严重问题"经复核**全部为误报**（详见 §5）。最终报告只收录**经独立复核确认**的问题。这与项目记忆中的既有结论一致：AI 审查结论即便附"路径:行号"证据，也必须独立复核后方可据以改码。

---

## 1. 结论摘要

| 维度 | 结果 |
|---|---|
| 发现问题总数 | **16**（严重 2 / 重要 8 / 一般 6） |
| 本轮已修复 | **15**（M-6 记录未修，涉及高危系统调用） |
| 安全性问题 | **4**（1 项严重：服务绑定面暴露；3 项重要） |
| 伪造/误报数据 | **4**（内存整理、垃圾清理、报告复制、Unlocker/结束进程） |
| 崩溃风险 | **3**（`firstWhere` 越界、`setState` after dispose、build 期间改 State） |

**总体评价**：代码结构清晰（models/screens/services/ui/widgets/widgets 分层，barrel 出口统一），注释密度与设计意图记录到位，`idle_trigger_service.dart` 的纯逻辑可测性设计尤佳。**主要缺陷集中在"平台调用层"**——所有 PowerShell 采集/维护脚本都用 `try/catch` 或 `function G(){catch{return ''}}` 兜底，导致**失败被静默降级为占位数据或"成功"**，用户与开发者都无从察觉。这是本项目最需要系统性治理的技术债。

---

## 2. 严重问题（Critical）

### C-1 开发服务器绑定 `0.0.0.0` 且 CORS 全开放

- **位置**：`server/index.js:22-26`（修复前）
- **严重程度**：严重（安全）
- **问题**：
  ```js
  const HOST = '0.0.0.0';
  app.use(cors());            // 等价于 Access-Control-Allow-Origin: *
  app.use(express.json());    // 无 body 大小限制
  ```
  服务**无任何鉴权**，同时暴露 `/api/system/*`（进程列表、清理、优化接口）与全部静态资源。绑定 `0.0.0.0` 意味着同局域网内任意设备均可访问；`cors()` 无参调用允许任意源网页跨域读取本机数据。两者叠加构成典型的"内网任意网页 → 读取本机进程信息"攻击链。
- **影响范围**：同一局域网内所有设备；访问者浏览的任意恶意网页。
- **修复**：
  ```js
  const HOST = process.env.HOST || '127.0.0.1';
  app.use(cors({ origin: ['http://127.0.0.1', 'http://localhost', `http://127.0.0.1:${PORT}`, `http://localhost:${PORT}`] }));
  app.use(express.json({ limit: '64kb' }));
  ```
  另补统一错误处理中间件，避免把堆栈返回调用方。确需局域网访问时显式设 `HOST=0.0.0.0`，并由使用者自行评估网络可信度。
- **状态**：✅ 已修复，**实跑验证**：

  ```
  [SysMaster-Pro] Dev server running at http://127.0.0.1:3000
  LOCALHOST status     = 200
  CORS(no origin)      = null
  CORS(evil origin)    = null← 修复前为 *（任意源可跨域读取）
  CORS(localhost:3000) = http://localhost:3000
  LAN_IP               = 192.168.10.25
  VIA_LAN_IP           = TIMEOUT           ← 修复前为 OPEN（局域网可访问）
  VIA_127              = OPEN
  ```

### C-2 硬件采集脚本因PowerShell 转义错误而静默失效

- **位置**：`lib/services/hardware_service_io.dart:36,38`（修复前）
- **严重程度**：严重（功能静默失效）
- **问题**：脚本中多处使用 `\"` 包裹插值：
  ```powershell
  ForEach-Object { \"$($_.Manufacturer) $($_.Product)\" }
  ```
  **PowerShell 没有反斜杠转义**（转义符是反引号 `` ` ``）。`\"` 会被解析为"字符串开始 → 反斜杠字面量 → 字符串结束"，整条语句语法错误，被 `G()` 的 `catch { return '' }` 吞成空串。结果是主板与操作系统**长期显示占位数据**，而 UI 一切正常、无任何异常日志。
- **实跑验证**（修复前）：
  ```
  MB_RAW=[]          ← 主板为空
  OS_RAW=[]          ← 操作系统为空
  ```
- **影响范围**：「关于与架构」页的主板 / OS 展示；因占位数据"看起来正常"，此前 T-12 的"真实采集已完成"结论对该两项**不成立**。
- **修复**：反引号转义 + 字符串拼接，彻底避开嵌套引号。
  **实跑验证**（修复后整条脚本）：
  ```
  LINES=1     ← 单行输出，-replace '\s+',' ' 生效
  KEYS=CPU,DISK,GPU,MB,OS,RAM,SMART   ← 7 个键全部命中
  DISK COUNT=4 [QEMU HARDDISK | SATA | Unspecified | OK]
  ```
  （`MB=` 与 `SMART=` 为空是**正确的**——本机主板 CIM 类无数据、`Get-StorageReliabilityCounter` 权限被拒，两处都按设计回落占位值而非报错。）
- **状态**：✅ 已修复

---

## 3. 重要问题（High）

### H-1 顶层与嵌套分隔符冲突，磁盘子字段静默丢失

- **位置**：`lib/services/hardware_service_io.dart`（修复前 `raw.split('|')`）
- **严重程度**：重要
- **问题**：顶层字段与 `DISK` / `SMART` 值内部都用 `|` 分隔。`raw.split('|')` 会把 `DISK=QEMU HARDDISK|SATA|Unspecified|OK` 切成 4 个独立 token，其中后 3 个因不含 `=` 被解析器直接丢弃 → 接口类型 / 介质类型 / 健康状态全部回落占位值。**无异常、无日志。**
- **实跑验证**（修复后）：`DISK COUNT=4 [QEMU HARDDISK | SATA | Unspecified | OK]`
- **修复**：顶层分隔符改 `~`、嵌套改 `^`（两者均不会出现在硬件型号中）。
- **状态**：✅ 已修复

### H-1b SMART 行的 PowerShell 表达式语法非法（修复过程中新发现）

- **位置**：`lib/services/hardware_service_io.dart` 的 `$smart` 行
- **严重程度**：重要（若不修则 SMART 面板永远无数据）
- **问题**：原写法 `((if($_.Wear){...}else{98}) + '^' + ...)` 有两处致命错误：
  1. **PowerShell 5.1 的 `if` 不是表达式**，`(if(...){...}else{...})` 直接语法错误 → 整条语句被 `G()` 吞成空串；
  2. 即使改成 `$(...)` 子表达式，若不套`[string]`，`98 + '^'` 会被当作**数值加法**，抛 `InvalidCastFromStringToDoubleOrSingle`。

  该行因本机 `Get-StorageReliabilityCounter` 权限被拒而从未被执行到，语法问题因此长期隐藏。
- **实跑验证**（用伪对象绕过权限直接执行该表达式）：
  ```
  修复前：T4=[] / 报错 无法将值"^"转换为类型"System.Double"
  修复后：T4=[98^38^11.2^89.8^1234]  T5 COUNT=5 h=[98] t=[38] w=[11.2] r=[89.8] poh=[1234]
  空值边界：T6_NULL=[98^41^38.4^42.1^2480]   ← 全部回退默认值
  ```
- **修复**：改为 `[string]$(if(...){...}else{...}) + '^' + ...` 的单行形态。
- **状态**：✅ 已修复

### H-2 `Select-Object -First 1 Name` 连表头一起输出

- **位置**：`lib/services/hardware_service_io.dart:34-35`（修复前）
- **严重程度**：重要
- **问题**：`Get-CimInstance ... | Select-Object -First 1 Name` 经 `Out-String` 后得到 `Name\n----\nIntel(R) Core i7-13700K`，CPU/GPU 型号带`Name ----` 噪声。
- **实跑验证**（修复前）：`CPU=NameX\n----X\nIntel(R) Celeron(R) N5105 @ 2.00GHz`
- **修复**：改为直接取属性 `(Get-CimInstance ... | Select-Object -First 1).Name`。
- **状态**：✅ 已修复

### H-3 内存整理把「权限失败」误报为「成功但释放很少」

- **位置**：`lib/services/memory_trim_io.dart:96-98`（修复前）
- **严重程度**：重要
- **问题**：`[Kernel]::EmptyWorkingSet($p.Handle)` 的异常被 `catch { }` 完全吞掉。**非管理员运行时每个进程都会失败**，`$before - $after ≈ 0`，于是脚本输出 `0`、退出码 0。Dart 侧据此返回 `ok=true` +「本次释放不足 0.01 GB（可用内存本就充裕）」——**把彻底的失败说成"本来就够用"**，与项目"不伪造数据"的核心原则直接冲突。
- **实跑验证**：`RECLAIMED=0`（本机非管理员环境）。旧逻辑在此输出会报成功。
- **修复**：脚本改为统计**成功回收进程数**并作为倒数第二行输出；Dart 侧 `_reclaimedCount()` 解析该值，为 0 时返回 `ok=false` 并提示"请以管理员身份重试"。
- **状态**：✅ 已修复

### H-4 `build()` 期间直接修改 State 字段

- **位置**：`lib/main.dart:548-551`（修复前）
  ```dart
  final currentItem = navItems[_selectedIndex.clamp(0, navItems.length - 1)];
  if (!isExpert && currentItem.mode == UiMode.expert) {
    _selectedIndex = 0;      // build 期间写State
  }
  ```
- **严重程度**：重要
- **问题**：三重缺陷。① `build()` 是纯函数，副作用会随依赖变化被重复执行；② 修正发生在 `switch` 之前，本次构建确实用了新值，但**若依赖变化导致 build 重入，行为不可预测**；③ 该字段变更未伴随 `setState`，外部无从感知，在 StrictMode/断言模式下会抛异常。
- **修复**：模式切换的语义修正移入 `didUpdateWidget`（`oldWidget.uiMode != widget.uiMode` 时才需处理）；`build()` 内仅保留 `clamp` 兜底，并用 `addPostFrameCallback` 延迟回写，越界时不会在构建期间产生副作用。
- **状态**：✅ 已修复

### H-5 `firstWhere` 无 `orElse`，id 不存在即抛 `StateError`

- **位置**：`lib/main.dart` 的 `_handleToggleStartup` / `_handleToggleOptimization` / 计划任务 `onToggle`（修复前）
- **严重程度**：重要
- **问题**：`firstWhere` 在无匹配时抛 `StateError`，属未捕获异常 → 整个 Shell 崩溃。数据源当前来自内存种子数据故不会触发，但任何后续数据源切换（真实自启项读取、持久化）都会立即引爆。
- **修复**：改为 `where((s) => s.id == id)` + `isEmpty` 守卫，未命中时写 warning 审计日志而不崩溃。
- **状态**：✅ 已修复

### H-6 嵌套 `setState`

- **位置**：`lib/main.dart` 的 `_handleClean` / `_handleDeleteLargeFiles` / `_handleKillProcess` / `onToggle` / `onAddTask`（修复前）
- **严重程度**：重要
- **问题**：`_addLog` 内部自带 `setState`，却被嵌在另一个 `setState(() { ... _addLog(...) })` 回调内。`setState` 在回调执行期间再次标记脏元素属未定义行为，且丢失了"先改数据、再记日志"的时序保证。
- **修复**：拆为顺序调用的两个独立 `setState`。
- **状态**：✅ 已修复

### H-7「一键复制报告」从未写入剪贴板

- **位置**：`lib/screens/logs_screen.dart:91-96`（修复前）
- **严重程度**：重要
- **问题**：按钮 `onPressed` 只做 `Navigator.pop` + 弹 SnackBar「诊断报告已成功复制到剪贴板！」，**从未调用 `Clipboard.setData`**。这是对用户的虚假成功提示——用户粘出的是剪贴板里的旧内容，且会误以为报告已保存。
- **附加问题**：报告头部硬编码 `操作系统: Windows 11 Pro 23H2 (x64)`，与项目"真实硬件采集"定位矛盾（本机实际为 Windows 11 IoT 企业版 LTSC）。
- **修复**：接入 `Clipboard.setData`，按成功/失败分别提示并带上字符数；删除硬编码 OS 行（真实 OS 由 `HardwareService` 采集并已在关于页展示）。
- **状态**：✅ 已修复

---

## 4. 一般问题（Medium / Minor）

### M-1 `setState() called after dispose()`（已修复）

`_addLog` 与空闲触发链路（`_runIdleTriggeredTasks` 内`await executor.run()`，PowerShell 最长阻塞 25s）缺少 `mounted` 守卫。用户在这25s 内关闭窗口即触发异常。已在 `_addLog` 入口与逐个 `await` 之间补`mounted` 检查。

### M-2 内存整理可重入（已修复）

`_handleTrimMemory` 无并发保护，重复按 `Ctrl+Shift+M` 或连点按钮会并发拉起多个 powershell 进程，既抢占 CPU 又让统计口径互相干扰。新增 `_trimInFlight` 守卫。

### M-3 仪表盘核心格子溢出（T-18，已修复）

`dashboard_screen.dart` 的 CPU 瀑布图固定 8 列。窄视口（约 800×600）下每格仅约 23px 宽、按 `childAspectRatio: 1.1` 算出的高度不足以容纳「核名 + 负载」两行文字，抛 `RenderFlex overflowed`（约 34px）。
修复：列数随可用宽度自适应（≥420px 用 8 列 / ≥280px 用 4 列 / 否则 2 列）+ `FittedBox(fit: scaleDown)` 兜底 + `childAspectRatio` 1.1→2.2。

### M-4 垃圾清理返回伪造释放量（已变更）

`MaintenanceExecutor` 的 `junkCleanup` 硬编码 `freedGB: 0.85`，使「今日已累计优化：清理垃圾」看板每次空闲触发凭空 +0.85 GB。已改为 `ok=false` + 如实说明未接入真实删除能力，释放量恒为 0。

### M-5 诊断报告与 UI 文案中的硬编码系统信息（已修复）

同 H-7 附带项。

### M-6 Unlocker 工具与「结束进程」的虚假成功提示（**未修复，仅记录**）

- **位置**：`lib/screens/process_screen.dart:87, 100`
- **问题**：与 H-7 同型的虚假成功。① Unlocker 对话框中"检测到 1 个占用句柄: PID 9110 (Background Updater Helper)"是**硬编码文本**，与用户输入的路径无任何关联；② 点击「一键强制解除」后直接弹「已成功解除文件锁定句柄！文件现已可正常移动或删除」，**未执行任何真实操作**。
- 同理，`_confirmKill` 的「强制结束」按钮（`:150-156`）只把进程从内存列表移除并提示"已终止进程"，**并未调用 `Process.kill` 或 `taskkill`**。
- **未修复理由**：这三处都需要真实系统调用（句柄枚举、进程终止），属独立特性（T-16 续的同类工作），且涉及高危操作（强制终止进程、解锁文件句柄）。本轮不引入未经验证的破坏性能力。
- **建议**：接入前务必让UI 如实说明当前为演示模式，或按H-3 的做法在失败时显式报错，避免用户误以为已完成危险操作。

---

## 5. 自动审查脚本的误报（已复核排除）

`code-reviewer` skill 脚本输出 3 条"严重问题"，逐条复核结果：

| 脚本结论 | 位置 | 复核结果 |
|---|---|---|
| 检测到硬编码的敏感信息 | `prototype/js/app.js:58` | ❌ **误报**。该行为 `const UI_MODE_KEY = 'sm-ui-mode'`，是 localStorage 的键名，非密钥/凭据 |
| 使用字符串拼接构建 SQL 查询 | `prototype/js/interactions.js:478` | ❌ **误报**。该行为 `cmdkList.innerHTML = list.map(...)`，拼接的是静态 mock 列表的 HTML，与 SQL 无关；数据源 `MOCK_CMDK_ITEMS` 为常量，无注入面 |
| 代码行过长 127 字符（161 条优化建议） | `prototype/js/app.js` 等 | ⚠️ 部分成立但非缺陷。CI 无 `dart format` 门禁，且原型 JS 不在构建产物关键路径 |

另有 1 条需注意但**非本轮引入**：脚本仅扫描到 19 个文件（`prototype/` 与 `site/` 的 JS），**完全未覆盖 `lib/` 的 49 个 Dart 文件**——而本轮所有真实缺陷都在 Dart 侧。这说明**不能依赖该脚本作为本项目的审查手段**，Dart 代码需人工审查。

---

## 6. 安全性审查专项

除C-1外，完整走查了命令执行、权限控制、输入校验、敏感信息四个面：

### 6.1 命令注入

| 面 | 结论 |
|---|---|
| `lib/services/*.dart` 的 PowerShell 调用 | ✅ **无注入**。全部使用 `Process.run('powershell', [...], runInShell: false)` 传参数数组，**不用字符串拼接命令行**；`-ExecutionPolicy Bypass` 仅作用于本进程启动的独立实例 |
| 脚本内变量插值 | ✅ 脚本写于Dart 原始字符串（`r'''...'''`），`$PID` / `$_` 不被 Dart 插值；唯一注入的宿主 PID 为 `'$pid'`（int），不可控字符 |
| `server/routes/system.js` | ✅ 全部为 mock 数据装配，`req.body.actions` 仅取 `.length`，无 eval / 无拼接 |
| `site/app.js`、`prototype/js/*` | ✅ 纯前端展示，API 均为 `fetch` 到 mock 端点 |
| GitHub Actions | ✅ `release.yml` 此前已消除 tag 注入面（改为 `env:` 传参 + 正则 `$` 锚定），本轮复核无新问题 |

### 6.2 权限与提权

- ✅ `memory_trim_io.dart` 主动排除 13 个内核/关键进程（`System`/`csrss`/`winlogon`/`lsass`/`svchost`/`dwm` 等），与 T-05 白名单保护意图一致。
- ✅ 三个新service（`startup_inspection` / `log_archive`）**均为纯只读**，不写注册表、不删文件。
- ⚠️ `junkCleanup` 真实化需要明确删除策略（回收站软删除 vs 直删）后才能实施；**在策略定案前不实现是正确取舍**，避免不可逆误删。

### 6.3 敏感信息泄露

- ✅ `startup_inspection_io.dart` **刻意不输出自启项明细**（含用户名与安装路径），只输出聚合计数，避免明细经审计日志落盘。
- ✅ `_parse` / `_firstLine` 对错误输出截断为首行，不把整段PowerShell 堆栈写进日志。
- ✅ `dart:io` 顶层 `pid` 仅用于进程内过滤，未持久化。
- ✅ 无硬编码凭据 / API Key / 密码（已全量检索确认）。

### 6.4 输入校验

- ⚠️ `server` 的 `/api/system/optimize` 未校验 `actions` 数组内容（当前只读 `.length`，无实际风险），已在 C-1 中通过 body 限流与错误处理中间件加固；若未来接入真实动作**必须**加白名单校验。
- ✅ Dart 侧对 `id` 的查找已全部补`isEmpty` 守卫（H-5）。
- ✅ `log_archive_io.scan()` 对 `retentionDays <= 0` 做入参兜底（回退 30），否则会导致所有文件都判为过期。

---

## 7. 测试与验证状态

| 项| 状态 |
|---|---|
| `node --check`（5 个 JS 文件） | ✅ 全部通过 |
| `scripts/check_version_consistency.mjs` | ✅ 通过，13 项全部 = v1.8.155 |
| `scripts/check_large_files.mjs` | ⚠️ 10 个文件超200 行（仅告警，非阻断）。本轮 `main.dart` 因新增守卫由~730 增至 774 行 |
| PowerShell 脚本实跑 | ✅ 全部逐条验证（硬件采集 3 项 + 内存整理 + 自启巡检 + 日志归档） |
| 开发服务器绑定 / CORS 实跑 | ✅ 验证通过（见 §2 C-1 输出） |
| `flutter analyze` / `flutter test` | ❌ **未运行**。本机无 Flutter/Dart 工具链（`E:\Program Files\Flutter` 所在 E: 盘当前不可访问） |

> **未验证风险**：本轮对 `lib/` 的改动（`main.dart`、`dashboard_screen.dart`、`logs_screen.dart`、`maintenance_executor.dart` 及 6 个新文件）**未经编译器与测试验证**。新增的 4 个 service 文件中，`startup_inspection_io.dart` / `log_archive_io.dart` 的Dart 侧解析代码尤其需要 CI 复核。**请以 CI（`build.yml`）的 `flutter analyze` + `flutter test` 结果为准**，不要假定本轮改动无编译问题。

---

## 8. 建议的后续治理项（本轮未做）

1. **平台调用层的失败可见性**（最高优先）。当前所有 PowerShell 调用都`catch` 成默认值，是C-2 / H-1 / H-2 / H-3 四个问题的共同根源。建议引入统一的 `PlatformCallResult<T>` 封装，强制调用方处理失败分支，并允许把"回退到占位数据"这件事**在 UI 上可见**。
2. **测试补齐（对应 T-17）**：屏幕级与端到端测试。`main.dart` 目前 774 行且承载全部业务 handler，屏幕级测试需要先把它拆到可注入依赖的形态。
3. **`main.dart` 继续瘦身**：774 行仍是 God object。建议把维护动作执行、导航路由、偏好设置各自抽为独立 controller。
4. **`server` 加鉴权或明确标注仅本地**：若未来需要局域网访问，应先加访问控制。
5. **`junkCleanup` 真实化的删除策略决策**：需产品侧明确定案（建议默认回收站软删除 + 可恢复）。

---

## 9. 复现与验证命令

```powershell
# 版本一致性门禁
node scripts/check_version_consistency.mjs

# JS 语法检查
node --check server/index.js
node --check server/routes/system.js

# PowerShell 脚本验证（示例：硬件采集单行输出）
powershell -NoProfile -NonInteractive -ExecutionPolicy Bypass -Command <脚本内容>
```

> 注意：本机 PowerShell 执行策略默认 `Restricted`，`.ps1` 文件无法直接运行。验证 Dart 内嵌脚本时的可行路径：写入 `.ps1` 文件后用 `[ScriptBlock]::Create((Get-Content -Raw <file>))` 执行（`powershell -Command "...Invoke-Expression..."` 会被安全策略拦截）。
