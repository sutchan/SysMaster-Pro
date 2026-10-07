# SysMaster-Pro 代码审查与安全性审查报告

**版本**: v1.8.156
**审查日期**: 2026-10-07
**审查范围**: `lib/`（55 个 Dart 文件）、`server/`、`prototype/js/`、`site/`、`test/`
**审查方式**: 人工审查为主 + PowerShell 实跑验证 + Node 门禁实跑
**结论**: 发现 **14 项问题**（严重 3 / 重要 7 / 一般 4），**全部已修复**

---

## 0. 审查工具可靠性声明（必读）

**`code-reviewer` skill 对本项目不可用**，本轮再次实测确认：

| 问题 | 实测结论 |
| :--- | :--- |
| 语言覆盖 | 仅扫到 19 个 JS 文件，**完全不覆盖 `lib/` 的 55 个 Dart 文件** |
| 缺陷位置 | 本轮全部真实缺陷均在 Dart 侧 |
| 误报率 | 其输出的「严重问题」经复核**全为误报**（localStorage 键名当密钥、静态 mock `innerHTML` 当 SQL 注入） |

**纪律**：凡 AI / 脚本审查结论，即便附「路径:行号」证据，也须独立复核后方可据以改码。
本报告每一项均给出**复核证据**（实跑输出或代码引用）。

---

## 1. 本轮核心结论：虚假成功提示是**系统性**问题，不是孤立 Bug

上一轮（T-20 立项时）判断 M-6「Unlocker / 强制结束进程虚假成功」为个别遗漏。
本轮全量扫描后发现：**同类缺陷遍布 6 个文件、共计 11 处**，构成一致的反模式。

### 反模式定义

> UI 文案断言「已成功完成 X」，但代码路径中**不存在任何实现 X 的真实系统调用**，
> 仅修改内存态数据或直接打印固定字符串。

这类缺陷比崩溃更危险：它不会产生任何错误日志，只会让用户基于**虚构的系统状态**做决策
（例如以为 C 盘已腾出空间、以为病毒进程已被结束、以为 DNS 故障已修复）。

### 11 处完整清单

| # | 文件 | 虚假文案 | 实际行为 | 严重度 |
| :-- | :--- | :--- | :--- | :--- |
| 1 | `process_screen.dart` | 「检测到 1 个占用句柄: PID 9110」 | 硬编码文本，与输入路径无关 | 严重 |
| 2 | `process_screen.dart` | 「已成功解除文件锁定句柄！」 | 关闭对话框，无任何操作 | 严重 |
| 3 | `process_screen.dart` + `main.dart` | 「已终止进程 X」 | 仅从内存列表移除，**从不调用终止 API** | 严重 |
| 4 | `network_screen.dart` | 「已成功刷新 DNS 缓存 (ipconfig /flushdns)！」 | 未执行任何命令 | 重要 |
| 5 | `network_screen.dart` | 「已重置 Winsock 目录协议栈与 TCP/IP 接口！」 | 未执行 `netsh winsock reset` | 重要 |
| 6 | `optimizer_screen.dart` | 「JSON 已复制到剪贴板！」 | 从未调用 `Clipboard` | 重要 |
| 7 | `optimizer_screen.dart` | 「已一键应用全部推荐系统优化策略！」 | 仅置 `isApplied=true` | 重要 |
| 8 | `optimizer_screen.dart` | 「已优先分配 CPU 睿频、释放后台备用内存并挂起非核心更新」 | 三项均未实现 | 一般 |
| 9 | `cleaner_screen.dart` | 「正在创建安全还原快照」 | 从未调用任何还原点 API | 重要 |
| 10 | `cleaner_screen.dart` | 「清理完成！已成功释放空间。」 | 仅列表标记 | 重要 |
| 11 | `about_screen.dart` | 「已是最新稳定版本」 | 从未访问任何更新源 | 一般 |

**修复策略**：全部改为**只陈述真实发生的动作**。对未接入的能力显式说明「尚未接入」，
不使用模糊措辞掩盖。

---

## 2. 严重问题（3 项）

### C-1　解锁器：伪造句柄信息 + 虚假成功

**位置**: `lib/screens/process_screen.dart:87,100`（修复前）

**问题**: 弹窗内硬编码「检测到 1 个占用句柄: PID 9110 (Background Updater Helper)」——
该 PID 恰为 `seed_data.dart` 中的演示数据；「一键强制解除」按钮对**任意输入**均回复
「已成功解除文件锁定句柄！文件现已可正常移动或删除。」

**影响**: 用户据此认为文件锁已解除，随后尝试删除/移动失败，或更糟——反复强制操作导致数据损坏。

**修复**: 删除硬编码句柄行与虚假成功按钮，改为明示能力边界：
> 「句柄枚举能力尚未接入：本工具当前不会列出任何占用进程，也不会执行真实的句柄释放操作。」

**决策说明**: 真实实现需 P/Invoke `NtQuerySystemInformation(SystemHandleInformation)` +
逐句柄 `NtQueryObject` 反查进程名，属高危系统调用且需管理员权限，不宜在本轮冒进实现。

---

### C-2　强制结束进程：从未调用终止 API

**位置**: `lib/screens/process_screen.dart:153`、`lib/main.dart:_handleKillProcess`（修复前）

**问题**: `_handleKillProcess` 实现为「从 `_processes` 列表移除该条目」，
**从未调用 `Process.kill` 或任何 Windows 终止 API**；而 UI 在调用后无条件弹「已终止进程 X (PID: n)」。

**影响**: 最严重的一类虚假成功。用户以为恶意进程已被结束，实际进程仍在运行并继续占用资源/实施行为；
若用户因此放松警惕，风险实际扩大。

**修复**:
- `onKillProcess` 签名由 `Function(int)` 改为 `Future<String> Function(int)`，使真实结论能回传；
- `_handleKillProcess` 改为真实调用 `Process.kill(pid, mode: ProcessKillMode.immediate)`；
- 按返回码如实上报，**失败时保留列表条目**并提示原因（权限不足 / 受保护进程）；
- 新增**双保险**：即便调用方绕过 UI 直接调用，核心进程（`isSystemCore`）仍拒绝结束；
- `process_screen.dart` 对话框加 `barrierDismissible: false` 并按结果着色（失败显红）。

**遗留**：`main.dart` 原缺 `import 'dart:io'`，`Process.kill` 需要该库——**已补**。

---

### C-3　累计成果看板开机即伪造数据

**位置**: `lib/main.dart:122-124`（修复前）

```dart
double _cumulativeRamReclaimedGB = 3.6;   // 开机即宣称已回收 3.6 GB 内存
double _cumulativeDiskCleanedGB = 8.4;    // 开机即宣称已清理 8.4 GB 磁盘
double _bootTimeSavedSec = 4.2;           // 开机即宣称节省 4.2 秒开机时间
```

叠加 `_quickOptimize()` 每次凭空 `+= 2.8 / += 6.5 / += 1.2` 且把健康分直接写死 96。

**影响**: 「今日已累计优化」看板（`dashboard_screen.dart:59-89`）是应用 prominently 展示的核心成就，
其数字**全部为虚构**。用户据此判断工具有效性，属信任层面的根本性问题。

**修复**:
- 三个初值**全部归零**，累计量只允许由真实执行成功的动作累加（目前仅内存整理）；
- `_quickOptimize` 移除全部虚构累加与健康分写死，改为如实说明「多数优化项尚未接入真实实现」；
- `_handleClean` / `_handleDeleteLargeFiles` **不再累加**未真实释放的体积
  （与已修的 `junkCleanup` 伪造 0.85 GB 属同一类缺陷）；
- 「今日已累计优化」改为「**本次会话**已累计优化」——原措辞暗示跨会话持久化统计，实际无落盘。

---

## 3. 重要问题（7 项）

### I-1　硬件采集静默回退占位数据（T-19 根因）

**位置**: `lib/services/hardware_service_io.dart`（修复前）

```dart
static Future<HardwareSpec> collect() async {
  ...
  if (result.exitCode != 0) return fallback;   // 失败 → 占位数据
  if (out.isEmpty) return fallback;             // 空输出 → 占位数据
  return _parse(out);
} catch (_) { return fallback; }                // 异常 → 占位数据
}
```

**影响**: 「关于」页长期显示 i7-13700K / RTX 4070 Ti / 990 PRO 等**演示硬件**，
用户无从分辨那不是本机配置。这正是 T-12 缺陷长期潜伏的机制。

**修复**: 见 §4 T-19 三态契约治理。

---

### I-2　`ERR` 上报在 `-Command` 下静默失效（本轮新发现）

**位置**: `lib/services/hardware_service_io.dart`（修复过程中）

在为 T-19 增加「PowerShell 侧记录失败查询名」能力时，**我自己的第一版修复是坏的**，
被实跑验证抓出：

```powershell
# 错误写法（已废弃）
$failed = ''
function G($name, $q){ ... catch { $script:failed = $script:failed + $name + ','; return '' } }
```

**实跑证据**:
```
修复前： OK=...~BAD=~GPU=...~ERR=            ← catch 触发了（有 CAUGHT 输出），但 ERR 为空
修复后： OK=...~BAD=~GPU=...~ERR=MB          ← 正确
```

**根因**: 在 `-Command` / `[ScriptBlock]::Create()` 下，`$script:failed` 写入的是
**另一个作用域**——函数内 `catch` 确实执行了（调试输出 `CAUGHT in G for MB` 可证），
但调用方 `$failed` 始终为空。**退化上报形同虚设，且完全无异常**。

**修复**: 改用引用类型 `[System.Collections.ArrayList]`，靠对象自身改内容，不受作用域影响。
已在脚本注释中写明此坑与「切勿改回字符串累加」。

> **元教训**：这正是 T-19 要治理的同一类缺陷——**失败/退化被静默吞掉**。
> 若只靠读代码不实跑，这个坏修复会被当成好消息写进报告。

---

### I-3　Web 平台桩把占位数据冒充实测

**位置**: `lib/services/hardware_service_web.dart`（修复前）

```dart
static Future<HardwareSpec> collect() async => fallback;   // 静默返回演示数据
```

**修复**: 改为如实返回 `PlatformCallStatus.failed`，message 明示「下方硬件规格为演示占位数据而非本机实测值」。

---

### I-4　「关于」页无任何采集状态提示

**位置**: `lib/screens/about_screen.dart`（修复前）

`_loadHardware()` 拿到什么显示什么，无任何 loading / 失败 / 降级区分。

**修复**: 新增 `PlatformCallResult<HardwareSpec>? _hardwareResult` 状态与采集状态警示条：
- `failed` → 红色「硬件信息采集失败」+ 具体原因 + 「重新采集」按钮；
- `fallback` → 琥珀色「部分硬件信息未能实测」+ **具体字段名列表** + 「不可用于判断本机实际配置或硬盘健康状况」提示；
- `ok` → 不渲染任何警示条，不打扰用户。

---

### I-5　DNS 刷新 / Winsock 重置：纯谎报

**位置**: `lib/screens/network_screen.dart:60-70`（修复前）

`_flushDns` / `_resetWinsock` 均为「弹 SnackBar」的空实现，却宣称执行了
`ipconfig /flushdns` 与 `netsh winsock reset`。

**风险说明**: Winsock 重置是**高影响**操作——会重置全部 Winsock 协议栈并**要求重启**。
用户被误导认为已修复网络故障，实际未做任何处理；若用户据此反复执行其他「修复」动作，
可能引入新问题。

**修复**: 改为如实说明未执行任何系统改动。

---

### I-6　「复制到剪贴板」从未调用 Clipboard

**位置**: `lib/screens/optimizer_screen.dart:87`（修复前）

与上一轮已修的 `logs_screen` 「一键复制报告」属**完全相同**的缺陷，说明该模式存在复制粘贴传播。

**修复**: 接入真实 `Clipboard.setData`，补 `import 'package:flutter/services.dart'`，
并 `try/catch` 处理失败（失败显红提示原因）。

---

### I-7　「一键智能提速」宣称禁用自启动项但仅改内存态

**位置**: `lib/screens/startup_screen.dart:120`（修复前）

宣称「已一键智能禁用所有高耗时自启动项！」，实际仅 `item.isEnabled = false`——
**未写注册表、未移动启动文件夹快捷方式**，重启后完全失效。

**影响**: 用户以为已优化开机速度，实际下次开机分文未变，且**误以为是系统/软件问题**。

**修复**: 改为如实说明「已在应用内标记 N 个…；尚未写入注册表或移动启动文件夹快捷方式，重启后不会生效」，
并处理 `affected == 0` 的边界（提示「没有可标记的高耗时自启动项」）。

---

## 4. T-19：平台调用层失败可见性治理（最高优先技术债）

### 4.1 新增三态契约

**新增** `lib/services/platform_call_result.dart`：

```dart
enum PlatformCallStatus { ok, fallback, failed }

class PlatformCallResult<T> {
  final PlatformCallStatus status;
  final T? value;
  final String message;          // 失败原因必须可直接展示
  final List<String> degradedFields;  // fallback 时列出不可信字段
  T get requireValue;            // failed 时抛 StateError，防占位数据被误用
  T valueOr(T orElse);
}
```

### 4.2 退化判定的双来源设计

硬件采集的退化判定取**两个来源的并集**，缺一不可：

| 来源 | 捕获什么 | 为何必需 |
| :--- | :--- | :--- |
| 脚本侧 `ERR` 段 | 查询**抛异常**（如 CIM 类不存在） | PowerShell 层失败 |
| Dart 侧空值检查 | 查询成功但**没取到值**（如虚拟机无主板 CIM 类） | PowerShell 不认为这是错误 |

**实跑印证**（本机 VM）：
```
CPU=Intel(R) Celeron(R) N5105 @ 2.00GHz~GPU=Microsoft Remote Display Adapter~MB=~...~ERR=
```
`MB=` 为空且 `ERR=` 为空——本机确实没有 `Win32_BaseBoard` CIM 类，
查询**未抛异常但返回空**。若只有脚本侧 `ERR` 机制，这类退化**永远无法被发现**。
这验证了双来源设计的必要性。

### 4.3 `fallback` 的断言约束

```dart
assert(degradedFields.isNotEmpty, 'fallback 必须指明退化的字段名');
```

若无法指出哪些字段不可信，说明这不是「部分成功」，应改用 `failed`——
用断言在开发期就拦住语义矛盾的构造。

---

## 5. T-20：junkCleanup 删除策略决策

### 决策：回收站软删除（`SendToRecycleBin`）

**决策依据**：

| 方案 | 优点 | 缺点 | 结论 |
| :--- | :--- | :--- | :--- |
| 直删 | 立即释放全部空间 | **不可逆**，路径判断有误即永久丢失用户数据 | ❌ 不采用 |
| 回收站软删除 | 同样释放空间（用户可清空回收站），**可还原** | 占用回收站空间 | ✅ 采用 |

**本轮仍不实现真实删除**，理由：
1. 真实实现需枚举候选文件 + 逐个走 Shell COM `Shell.Application` 回收站 API，风险高于收益；
2. **更关键**：现有 `CleanerScreen` 的分类数据来自 `lib/mock/seed_data.dart` **种子数据**——
   对着演示数据（如「浏览器缓存 3120 MB」）执行真实删除是**危险操作**。

待候选文件列表接入真实磁盘枚举后再实现。

---

## 6. 安全性审查

### 6.1 已修复

| # | 问题 | 位置 | 严重度 | 状态 |
| :-- | :--- | :--- | :--- | :--- |
| S-1 | 开发服务器绑定面暴露 | `server/index.js` | 严重 | ✅ 上一轮已修（回环 + CORS 收敛） |
| S-2 | **DOM XSS sink：toast/InfoBar 拼接 innerHTML** | `prototype/js/app.js:166,183` | 重要 | ✅ 本轮修复 |

**S-2 详情**:
```javascript
// 修复前
el.innerHTML = '...<span>' + msg + '</span></div>';   // msg 拼接进 HTML
bar.innerHTML = '...<div class="infobar-title">' + title + '</div>' + ...
```

**当前可利用性**: 低。已核查**全部 16 处调用点**，传入的都是静态文案或 mock 数据
（如 `toast('已关闭（演示）')`），无可控输入。

**为何仍修**: 这是**潜伏漏洞**。原型后续若把真实进程名 / 文件路径
（可含 `<`、`"`、`'`）拼入，即成实际 XSS。改为 `textContent` + DOM 构造后，
该类风险从根上消失，成本极低。

**修复后实测**（构造 `<img src=x onerror="alert(1)">恶意` 验证）：
```
[toast] 恶意输入按纯文本处理 = true
[infobar] title 按纯文本 = true
[infobar] msg 按纯文本 = true
[infobar] 非法 severity 回退 info = true
[infobar] 空 msg 时仅 1 个子节点 = true
```

### 6.2 未发现的问题（已核查）

- **命令注入**: 所有 PowerShell 调用均用 `Process.run(..., runInShell: false)` 参数数组传参，
  **无字符串拼接命令行**；`__SELF_PID__` / `__RETENTION_DAYS__` 占位符替换为整数。
- **路径遍历**: `express.static` 由框架处理路径归一化；`res.sendFile` 全部使用
  **硬编码绝对路径**（`path.join(ROOT, 'prototype')` 等），不接受任何用户输入。
- **SQL 注入**: 无数据库，全部为内存 mock 数据。
- **敏感信息泄露**: `startup_inspection_io` / `log_archive_io` **刻意不输出明细**
  （仅聚合计数），避免含用户名与安装路径的内容经审计日志落盘。
- **权限提升**: 唯一提权路径是 `Add-Type` 声明 `kernel32!EmptyWorkingSet`，
  需管理员权限时失败并**如实上报**（T-16 已修）。
- **剪贴板**: `Clipboard.setData` 仅写入，不读取，无外泄风险。

---

## 7. 验证矩阵

| 验证项 | 方法 | 结果 |
| :--- | :--- | :--- |
| 硬件采集脚本语法与执行 | PowerShell `[ScriptBlock]::Create` 实跑 | ✅ 13 行脚本正常输出 |
| `ERR` 退化上报机制 | 注入失败查询实跑对比 | ✅ 修复前 `ERR=` → 修复后 `ERR=MB` |
| 双来源退化判定 | 本机 VM 实跑（无主板 CIM 类） | ✅ `MB=` 空被 Dart 侧检出 |
| 版本一致性（13 项） | `node scripts/check_version_consistency.mjs` | ✅ 全部 v1.8.156 |
| JS 语法（5 文件） | `node --check` | ✅ 全部通过 |
| toast/InfoBar XSS 加固 | 隔离 VM + DOM 桩功能测试 | ✅ 恶意输入按纯文本处理 |
| `PlatformCallResult` 契约 | 新增 `test/services/platform_call_result_test.dart` | ⚠️ **未运行**（见下） |

### ⚠️ 未验证项（重要）

**本机无 Flutter/Dart 工具链**（E: 盘仍不可访问，已探测确认）：
`ls "E:/Program Files/Flutter/bin/flutter.bat"` → 不存在；`/e/` 不可挂载；
`which flutter dart` → 未找到。

因此**以下改动未经编译与测试验证**：
- `lib/main.dart`（新增 `dart:io`、`Process.kill`、累计值归零）
- `lib/screens/process_screen.dart`（`onKillProcess` 签名变更）
- `lib/screens/about_screen.dart`（三态渲染分支）
- `lib/screens/optimizer_screen.dart`（新增 `services.dart` 导入）
- `lib/screens/{network,cleaner,startup}_screen.dart`
- `lib/services/hardware_service_{io,web}.dart`（签名变更）
- `test/services/platform_call_result_test.dart`（新增）

**风险点**：`onKillProcess` 签名从 `Function(int)` 改为 `Future<String> Function(int)`，
若 `main.dart` 之外的调用点未同步会编译失败。已核查 `main.dart:635` 为唯一传入点。

**必须以 CI（`build.yml`）的 `flutter analyze` + `flutter test` 结果为准。**

---

## 8. 遗留技术债

| 项 | 说明 | 优先级 |
| :--- | :--- | :--- |
| **T-17** | 屏幕级与端到端测试。需先重构 `main.dart`（现 800+ 行 God object，含 `_random`、`_metric` 等状态）为可注入形态 | P2 |
| **真实数据源缺失** | 仪表盘指标（`_startMetricsSimulation`）、进程列表、启动项、网络连接**全部来自 `Random()` 与种子数据**。本轮已把所有「虚假成功文案」改为如实说明，但**根因（无真实采集）未解决** | P1 |
| **大文件门禁形同虚设** | `check_large_files.mjs` 阈值 200 行但**恒 exit 0**（仅告警）。`main.dart` 已 800+ 行 | P2 |
| **重名护栏缺失** | `scripts/check_duplicate_types.dart` 等三个文件在 HEAD 与工作区均不存在，但文档仍在引用 | P2 |
| **`docs/build/ci-cd.md` 过期** | 停在 v1.8.138，多处描述与实际 CI 不符 | P2 |

---

## 9. 给后续开发者的硬约束

1. **新增平台调用必须返回 `PlatformCallResult<T>`**，禁止 `catch => 默认值`。
2. **`fallback` 必须列出 `degradedFields`**，且 UI 必须把它展示给用户。
3. **禁止写「已成功 / 已完成 / 已释放」**，除非能指出产生该结论的真实系统调用。
4. **PowerShell 内嵌脚本改动后必须实跑**，本轮 2 个真实缺陷（含 1 个自造缺陷）
   全靠实跑发现，读代码无法察觉。
5. **PowerShell 中跨函数累加失败信息必须用引用类型**（`ArrayList`），
   `$script:var = $script:var + ...` 在 `-Command` 下写的是另一个作用域。
6. **脚本分隔符铁律仍有效**：顶层 `~`、嵌套 `^`；子表达式 `[string]$(if(...){...}else{...})`。