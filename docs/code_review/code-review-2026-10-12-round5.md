# 代码审查报告 · 第 5 轮

**日期**：2026-10-12
**版本**：v1.8.160（基线 commit `72f874c`）
**范围**：`lib/` 71 个 Dart 文件、`test/` 8 个、`server/` 3 个 JS、`site/` 4 个、`prototype/` 10 个、`windows/` 20 个（C++/CMake/manifest）
**问题总数**：6（严重 2 / 重要 3 / 一般 1）——**全部已修复**
**审查方式**：人工审查 + 静态扫描 + **对验证脚本自身的自证**

> **⚠️ 验证边界（沿用并再次确认）**：本机**无 Flutter/Dart 工具链**
> （E: 盘不可访问，**第 5 次探测确认**；`which flutter dart` 无结果）。
> 本轮 Dart 改动（4 个文件）**未经 `flutter analyze` / `flutter test`**，
> **必须以 CI（`build.yml`）结果为准**。已完成的替代验证见 §5。

> **⚠️ `code-reviewer` skill 对本项目不可用（连续第 6 轮实测一致）**
> 该脚本仅识别 Python / JavaScript / Java，对 `lib/` 输出「扫描文件: 0 / 分析文件: 0」，
> **完全不覆盖 Dart**，而历轮 100% 的真实缺陷都在 Dart 侧。
> **Dart 代码不可依赖自动脚本**，须人工审查 + 静态扫描 + 实跑验证。

---

## 1. 头号发现：主干存在编译期错误——且是连续第 3 轮同类

`_MainShellState` 中 `_networkApps` 字段**被声明了两次**：

| 位置 | 内容 |
| :-- | :-- |
| `lib/main.dart:179` | `late List<NetworkAppUsage> _networkApps;` ← 原声明 |
| `lib/main.dart:228` | `late List<NetworkAppUsage> _networkApps;` ← v1.8.159 误插入 |

Dart 报 `field '_networkApps' is already defined`（**error 级**），
`flutter analyze` 与 CI 的 build 步骤**必然失败**。

**成因**：v1.8.159 把连接表相关状态（定时器 / 重入守卫 / 列表）插入到类体中部时，
本应插入 `_connections` 等新字段，却连带复制了上方紧邻的 `_networkApps` 声明行
（git diff 可见原`late List<NetworkConnection> _connections;` 被删、
新块里又重复了上一行的 `_networkApps`）。

### 1.1 为什么连续 4 轮没有任何护栏抓到它

| 护栏 | 为什么漏掉 |
| :-- | :-- |
| `dart_static_check.cjs` 括号平衡 | **重复声明的括号是完全平衡的**——语法上合法 |
| `dart_static_check.cjs` 禁用 API | 不涉及禁用 API |
| 未使用局部变量扫描 | 字段不是局部变量，且「重复」不等于「未使用」 |
| `encoding_audit.cjs` | 与编码无关 |
| `check_large_files.mjs` | 恒exit 0仅告警 |

⇒ **这是既有护栏的结构性缺口：它们全是「语法级」检查，
而该缺陷是「语义级」的。** 与之对照，本项目历史上被抓到的
「未使用局部变量」也是语义级——说明缺口一直存在，只是此前没触发。

**修复**：移除重复声明（保留第 179 行的原声明）。

**新增护栏** `build/dup_decl_scan.cjs`：定位每个 class 体并检查字段重名。

**已按项目纪律自证**（历次教训：验证脚本的输出必须先自证可信）：

```
注入真实缺陷 → DUP lib/main.dart class _MainShellState 字段 '_networkApps' 重复声明
              FAIL 扫描 71 个 Dart 文件，发现 1 处字段重复声明   exit=1
移除缺陷     → OK  扫描 71 个 Dart 文件，0 处字段重复声明        exit=0
```

### 1.2 元教训

**「连续第 3 轮在刚写完的 T-21 代码里发现同类编译期错误」**
（v1.8.157 `ProcessKillMode` 不存在 / v1.8.158 两处 `unused_local_variable` /
v1.8.159 本项）。

根因不是粗心，而是**验证手段与缺陷类型不匹配**：
每轮都在PowerShell 侧做了大量实跑验证（且确实有效），
但 Dart 侧只有「括号平衡 + 禁用 API + 未使用变量」三个语法/词法级扫描，
**恰好漏掉了本项目最常见的两类 Dart 缺陷**（未使用局部变量、重复声明）。

⇒ **下轮纪律**：新增验证脚本时，先问「它能抓到哪一类缺陷」，
并**必须注入真实缺陷验证其有效性**，而不是只看它在当前代码上返回 OK。

---

## 2. 【严重·安全】「安全受信」徽章是凭「不在内核白名单里」做出的安全断言

### 2.1 缺陷

`riskOfProcessName()` 对所有非核心进程返回 `RiskLevel.safe`，
`process_screen.dart` 的 `_buildRiskBadge` 把它渲染成绿色**「安全受信」**徽章：

```dart
// lib/services/process_service.dart（修复前）
return isSystemCoreProcessName(rawName) ? RiskLevel.systemCore : RiskLevel.safe;
```

本工具**没有任何安全评估能力**——无病毒库、无数字签名校验、无行为分析、
无联网信誉查询。「不在内核白名单里」只等于「未发现其属于内核关键进程」，
与「该进程安全」是**两件不同的事**。任何第三方程序（包括恶意软件）
都不在白名单里，却都会被盖上绿色「安全受信」的章。

### 2.2 为什么危害等级高

对一个安全工具而言，「把没评估说成安全」比「把没评估说成高风险」危害更大：

- 误报高风险 → 用户会进一步查证，顶多多花时间；
- **误报安全 → 用户直接放行**。用户正是依据这个徽标决定
  「这个陌生进程要不要结束 / 要不要放行」的。

本项目此前已两次记录「未测得被渲染成正常/警告色」的缺陷
（v1.8.158 仪表盘颜色分支）。**这次是同一反模式的方向反转版本**：
上次是「没测到 → 说成正常」，这次是「没评估 → 说成安全」。

**上一轮的修复只覆盖了「未测得的数值」，没覆盖「未评估的定性结论」——
同一缺陷的第二个维度。**

### 2.3 修复

1. `lib/models/process.dart` 新增 `RiskLevel.unknown`；
2. `riskOfProcessName()` 非核心进程返回 `unknown`；
3. `_buildRiskBadge` 新增显式分支渲染中性色**「未评估」**。

### 2.4 顺带修掉的潜伏缺陷

原实现以 `else` 兜底返回「高风险」：

```dart
} else {
  return const StatusBadge(text: '高风险', color: AppTheme.dangerRose);
}
```

**新增的 `unknown` 会被这个 `else` 捕获并渲染成红色高危**——
即「没有评估依据」被渲染成「判定为高风险」，与本轮修复前的问题同源、方向相反。
已改为显式分支，新增任何枚举值都不会再被静默赋予错误语义。

> **元教训**：`if/else if/else` 链中，当枚举**新增取值**时，
> `else` 兜底会把新值静默归入某个既有语义分支。
> 审查枚举时必须检查是否存在 `else` 兜底。

---

## 3. 【重要】「如实说明」本身成了假话

### 3.1 缺陷

一键体检链路存在**三处相互印证却没有一处对应真实行为**的描述：

| # | 位置 | 描述 |
| :-- | :-- | :-- |
| 1 | `quick_optimize_dialog.dart` | 弹窗把「2. 触发一次真实的内存工作集回收」列为执行项 |
| 2 | `main.dart` `_quickOptimize` 的日志 | 「一键体检流程已完成。当前**仅执行了真实的内存整理**」 |
| 3 | 同函数 SnackBar | 「体检流程已完成…」 |

而 `_quickOptimize` 的实现是：

```dart
void _quickOptimize() {
  showQuickOptimizeDialog(context, onComplete: () {
    _addLog(...);                      // 只写日志
    ScaffoldMessenger.of(context)...;  // 只弹提示
  });                                  // 全程未调用 _handleTrimMemory
}
```

grep 确认 `_handleTrimMemory` 的调用点只有 3 处：
命令面板、快捷键`Ctrl+Shift+M`、优化屏 Game Turbo 开关——**均不含本入口**。

### 3.2 为什么这一项值得单列

历次治理「虚假成功提示」时，做法是**把假文案改写成「如实说明」**。
但本轮发现：**改写后的文案本身也是假的**，因为被说明的那件事从未发生。

即：v1.8.156→v1.8.158 把「已释放 2.4 GB」改成「当前仅执行了真实的内存整理」，
而**内存整理在这个入口根本没执行**。
**修复只改了措辞、没改行为**，于是产生了一个「比原始缺陷更难发现」的变种：
原始文案至少明显是假的；新文案读起来完全可信，且与同屏另两处描述自洽。

> **元教训（新增审查纪律）**：
> 把假文案改成「如实说明」之后，**必须核对被说明的那件事真的做了**。
> 「如实描述一个没发生的事」比「谎报一个发生的事」更隐蔽——
> 前者内部自洽、无矛盾线索可追。

### 3.3 修复

- `_quickOptimize` 真正调用 `unawaited(_handleTrimMemory())`；
  成功/失败由该方法按实测结果如实上报（含权限不足时的失败提示）。
- `_handleTrimMemory` 的日志补充未接入范围说明（该方法现被两个入口复用，
  经「一键体检」进来时仅报「内存整理完成」会让用户误以为全面优化已完成）。

---

## 4. 【重要】两处种子数据页面缺少标注

### 4.1 启动项页

| 断言内容 | 实际情况 |
| :-- | :-- |
| 「发布者: Valve Corp」「路径: `C:\Program Files (x86)\Steam\steam.exe`」 | `seed_data.dart` 中的示例条目 |
| 「+2.8s 开机延迟」 | 从未测量，纯编造 |
| 横幅「覆盖注册表 Run 键、Windows 延迟自启服务与计划任务。当前列表共 6 项」 | 6 项全部是示例，与本机无关 |

**危害**：用户读到的是一份**看起来是本机实测**的自启清单，
会据此判断该禁用哪些程序。种子条目来自作者机器
（Steam / Spotify / Docker），与用户机器的真实自启构成通常毫无重合。

> 值得注意的是：同项目网络页（v1.8.159）已加 `DemoDataNotice`，
> 但启动项页与清理页**没加** ⇒ 上轮的修复**只覆盖了当轮改动的那个页面**，
> 未普查其余仍在用种子数据的页面。**同一缺陷的第二个触发面。**

### 4.2 C 盘清理页

大文件列表渲染**完整磁盘路径**与精确到 0.01 GB 的体积：

```
Ubuntu_22.04_x86_64.iso   C:\Users\User\Downloads\Ubuntu_22.04_x86_64.iso   4.65 GB
Docker_Desktop_data.vhdx  C:\Users\...\Docker\wsl\data\ext4.vhdx            18.20 GB
```

用户会将其读作「本机磁盘透视的真实结果」，进而判断「C 盘被这些文件占满」。

**注意**：`cleaner_screen.dart` 的 `_startScan` 状态文案**已**如实说明
「不访问磁盘」。但那只在用户**主动点击扫描后**才可见——
首屏（以及从不点扫描的用户）看到的仍是未标注的编造列表。

### 4.3 修复

两页均加 `DemoDataNotice`，明确列出：哪些字段是演示数据、
为何没有接真实来源、按钮的实际行为边界（删除大文件只在列表移除条目）。

---

## 5. 【一般】`_handleTrimMemory` 日志未说明未接入范围

见 §3.3 第二点，随本轮一并修复。

---

## 6. 安全性审查结论

### 6.1 本轮修复

- **【严重·安全】** 进程「安全受信」徽章的无依据安全断言（§2）——
  这是本轮唯一的安全缺陷，也是唯一「新引入的」严重问题
  （v1.8.159 为使其 `riskOfProcessName` 返回 `safe` 而写的注释
  本身就写着「刻意不输出 warning/high」，
  但**漏想了「不输出风险 ≠ 可以输出安全」**）。

### 6.2 复核未发现（与前五轮一致）

| 项 | 复核结论 |
| :-- | :-- |
| **命令注入** | 全部 `Process.run` 使用参数数组 + `runInShell: false`（静态扫描零命中）；提权代理用 `CreateProcessW` + 参数白名单（`IsSafeServiceName` / `IsSafePid` / `IsSafeImageName`），不经 shell |
| **提权代理 token 认证** | `elevated_helper.cpp:222-233` 的路径绑定校验在位（requestFile/responseFile 完整路径须含 token，否则返回 5）。复核未回退 |
| **路径遍历** | `server/index.js` 的 `sendFile` 全为硬编码绝对路径拼接（`siteDir`/`prototypeDir` 均为常量），不接受用户输入 |
| **SQL 注入** | 无数据库 |
| **DOM XSS** | `site/app.js:49` 的 `innerHTML` 取自静态常量表 `ICONS` 且有 `if (!p) return` 守卫；`prototype/js/interactions.js` 有 **13 处** `innerHTML` 拼接，本轮逐一复核数据来源：全部为 `MOCK_*` 常量表或由其派生（`MOCK_BIG_FOLDERS` / `MOCK_CLEANUP_ITEMS` / `MOCK_CMDK_ITEMS` / `MOCK_LOGS`）。**用户输入（搜索框、命令面板查询词）只用于 `.includes()` 过滤，不参与 `innerHTML` 拼接** ⇒ 当前不可利用，属**潜伏sink**（原型若后续接入真实数据即成漏洞） |
| **开发服务器绑定面** | `HOST` 默认 `127.0.0.1`；CORS 收敛为 4 个回环来源（非无参 `cors()`）；`limit: '64kb'` |
| **敏感信息泄露** | `startup_inspection_io.dart` 刻意只输出聚合计数（`RUNKEY_COUNT` / `STARTUP_LNK`），不输出含用户路径的明细 |
| **剪贴板** | 只写不读 |
| **硬编码密钥** | 全库扫描 `api_key` / `secret` / `password` / `passwd` / `token` 字面量 **零命中** |

> **⚠️ 潜伏sink 已记录但本轮不改**：`prototype/js/interactions.js` 的 13 处
> `innerHTML` 与 `charts.js:47` 均拼接 mock 数据。修改它们需逐处替换为
> DOM 构造，且当前无可利用路径——**属于「原型演示」阶段的技术债**，
> 不应在审查轮次里做高风险重构。若未来原型接入真实数据，必须先处理。

---

## 7. T-21（真实数据源缺失）进展

| 项 | 状态 | 说明 |
| :-- | :-- | :-- |
| 指标采样 | ✅ 已真实化 | v1.8.157 |
| 网络延迟 | ✅ 已真实化 | v1.8.157 |
| 进程列表 | ✅ 已真实化 | v1.8.158 |
| 网络连接表 | ✅ 已真实化 | v1.8.159 |
| **启动项明细** | 🟡 部分 | `startup_inspection_io.dart` 有**真实只读聚合计数**（`RUNKEY_COUNT` / `STARTUP_LNK`），但**明细**仍为种子数据。本轮已在页面上如实标注 |
| **大文件枚举** | 🟡 部分 | 仍为种子数据，本轮已如实标注。真实枚举须先落盘枚举再谈删除（沿用 T-20 的回收站软删除决策） |
| ~~应用流量排行~~ | ❌ **判定为「不接入」** | Windows 网络计数器**只到网卡级、无按进程维度**，即**没有可靠来源**。已在界面用 `DemoDataNotice` 标注，并**从任务清单移除**——而不是无限期挂着 |

**关于「不接入」的决策**：与其无限期挂在清单上让每轮审查重复评估，
不如明确判定并记录理由。**没有可靠来源时，正确做法是标注而不是编造**
（`demo_data_notice.dart` / `unwired_feature_notice.dart` 就是为此存在）。

---

## 8. 验证结果

| 项目 | 结果 |
| :-- | :-- |
| **`dup_decl_scan.cjs`（新增）** | ✅ 71 文件 0 处重复声明；**且已注入真实缺陷自证**（FAIL/exit1 → OK/exit0） |
| 括号平衡（79 个 Dart 文件） | ✅ 0 处不平衡 |
| 禁用 API 扫描（**已剥离注释**） | ✅ 4 项全零命中 |
| 未使用局部变量扫描（已复核字符串插值） | ✅ 0 处 |
| 编码审计（107 文件） | ✅ 0 处问题 |
| 白名单回归（38 条断言） | ✅ 全部通过（含 `lsass2` / `csrssX` / `explorer2` **不**触发保护） |
| `check_version_consistency.mjs` | ✅ **13 项 = v1.8.160** |
| `check_large_files.mjs` | ⚠️ 14 个超限文件，**该门禁 `process.exit(0)` 仅告警**，不阻断 CI |

> **⚠️ 本轮遗留的合规债（未在审查轮次内做结构性重构）**
> 4 个被改文件**本轮之前就已超过 200 行**（项目约定：代码文件 >200 行须按职责拆分），
> 本轮新增注释与提示条使其进一步增长：
>
> | 文件 | 改动前 | 改动后 |
> | :-- | :-- | :-- |
> | `lib/main.dart` | 1043 | 1047 |
> | `lib/screens/process_screen.dart` | 488 | 494 |
> | `lib/screens/cleaner_screen.dart` | 428 | 446 |
> | `lib/screens/startup_screen.dart` | 337 | 358 |
>
> **未在审查轮次里拆分是有意的**：本轮的唯一严重项是编译期错误，
> 此时对 4 个大文件做结构性拆分会把「低风险增量修复」变成
> 「高风险大范围重构」，一旦拆分出错将掩盖真正的修复效果。
> 且 `check_large_files.mjs` 恒 `exit 0` 不阻断 CI。
> ⇒ 已列入 §10 待办，**拆分必须单独一轮、单独验证**。
| 安全性静态扫描（注入 / 遍历 / XSS / 密钥） | ✅ 零命中或已复核为不可利用 |
| **`flutter analyze` / `flutter test`** | ❌ **未运行**（无工具链，**第 5 次探测确认**），**以 CI 为准** |

---

## 9. 未经编译验证的风险点（按优先级）

本轮改动 4 个 Dart 文件（`main.dart` / `process_service.dart` /
`process.dart` / `process_screen.dart`）+ 2 个屏加 `DemoDataNotice`
+ 1 个测试文件。风险点：

1. **`RiskLevel` 枚举新增 `unknown`**：需确认全库无依赖「枚举值数量」或
   `RiskLevel.values` 下标的代码。本轮已 grep 确认
   （仅 `models/process.dart` 定义、`process_service.dart` 产出、
   `process_screen.dart` 消费、`seed_data.dart` 构造）。✅
2. **`_buildRiskBadge` 新增显式分支**：原 `else` 改为 `else if (risk == RiskLevel.high)`，
   末尾返回「未评估」。需确认无遗漏分支导致函数无返回值。已复核：有终结返回。✅
3. **`_quickOptimize` 新增 `unawaited(_handleTrimMemory())`**：`unawaited` 来自
   `dart:async`，`main.dart:1` 已 import。需确认 `_handleTrimMemory` 在
   `onComplete` 回调（`Future.delayed` 内）执行时 context 仍有效——
   该方法首行有 `_trimInFlight` 重入守卫与 `!mounted` 检查。✅
4. **`_startScan` / `_buildStartupList` 等未改动**，仅在两屏插入 `DemoDataNotice`
   与 import。需确认 `Column` 子节点类型匹配（均为 Widget）。✅

> 综合判断：**本轮改动均为增量式、无签名变更**，编译风险显著低于
> v1.8.157 / v1.8.159（那两轮都动了构造器与状态字段）。
> 但仍**必须以 CI 为准**。

---

## 10. 待办（下一轮）

### 10.1 T-21 剩余

- **启动项明细真实化**：`startup_inspection_io.dart` 已有真实只读聚合计数，
  可扩为明细并与启动项页三类 Tab 对齐。
  ⚠️ **敏感信息权衡**：明细含用户名与安装路径，经审计日志落盘构成泄露
  （`docs/tasks.md` §3 明确记录了当初「刻意不输出明细」的理由）。
  若要接入明细，**必须同步决定审计日志的脱敏策略**。
- **大文件枚举**：必须**先枚举、后删除**，删除沿用 T-20 的回收站软删除决策。

### 10.2 大文件拆分（合规债，见 §8）

`main.dart`(1047) / `process_screen.dart`(494) / `cleaner_screen.dart`(446) /
`startup_screen.dart`(358) 均超 200 行且**本轮又有所增长**。
必须**单独一轮**处理，避免与功能修复混在一起掩盖效果。

### 10.3 T-17（屏幕级测试）·仍阻塞

本机无 Flutter 工具链（**第 5 次探测**）。
本轮已为 `NetworkScreen` 注入 `loadPingReport`（v1.8.159），
使该屏可在无平台通道的测试环境下渲染——**这是 T-17 的前置条件**。
下一步：把 `main.dart`（1043 行 God object）重构为可注入形态。