# 代码审查与安全性审查报告 · 第 4 轮

**版本**：v1.8.159
**日期**：2026-10-10
**基线提交**：`72f874c`（v1.8.158）
**审查范围**：`lib/`（79 个 Dart 文件）、`windows/elevated_helper/`、`server/`、`site/`、`prototype/`、`scripts/`
**问题总数**：**8 项**（严重 2 / 重要 3 / 一般 3）——**全部已修复**

---

## 0. 审查工具的适用性（第 5 次实测确认）

`code-reviewer` skill 的自动脚本对 `lib/` 目录扫描结果：

```
开始审查目录: ./lib
  - 扫描文件: 0
  - 分析文件: 0
```

**连续第 5 轮实测：该工具对本项目不可用。** 脚本仅识别 Python / JavaScript / Java，
完全不覆盖 Dart，而本项目历轮真实缺陷 100% 在 Dart 侧。

⇒ 本轮审查全部为**人工通读 + 静态扫描 + 实跑验证**，与前四轮结论一致。

---

## 1. 本轮两个最重要的发现

### 1.1 严重·安全：结束进程存在 PID 复用竞态（v1.8.158 修复的「时间维度版本」）

v1.8.158 修复的是「**数据来源错误**」：进程列表曾是种子数据（PID 10420/8422…），
而 `Process.killPid` 是真实的 ⇒ 杀错进程。该轮加了「列表为空时拒绝执行」。

但这只防住了「完全没采到」，**没防住「采到了但已过期」**：

- 列表每 **10 秒**刷新一次（`_processTimer`），而用户点击发生在任意时刻；
- 目标进程若在刷新后退出，其 PID 会被 Windows 回收并**很快分配给别的进程**
  （本机 PID 自 4 起循环复用，实跑 10 秒内连接数即从 106 变 134）；
- 此时 `_processes` 中的条目**仍写着旧进程名**，而 `Process.killPid(pid)`
  杀的是**当前占用该 PID 的进程**。

**用户点「结束 Chrome」，实际被杀的是刚复用到该 PID 的无关进程。**

> **这与上一轮的缺陷是同一个洞的两个版本**：那次是「数据来源错误」，
> 这次是「数据过期」。上一轮的修复是正确的、但不完整 ——
> **这正是「局部修复一个跨轮次组合缺陷时容易漏掉的那一半」。**

**修复**（`main.dart` `_handleKillProcess` + `process_service{,_io,_web}.dart`）：

1. 新增 `ProcessListService.queryProcessName(pid)` —— 实时查询**单个** PID
   当前归属的进程名（轻量 PowerShell，8s 超时；Web 桩恒返回 `null`，
   因为 `null` 的语义是「无法确认身份」⇒ 调用方必须拒绝执行）；
2. 终止前复核：进程已不存在 → 取消并说明；名称与列表记录不一致
   → 取消并说明「PID 已被复用」；
3. 复核通过后按**当前**名称**重新判定白名单** —— 防止用同名/改名手段
   让列表条目显示为普通程序、实际跑的是核心进程。

### 1.2 严重：连接表状态名未归一化，导致「已建立的外联」被渲染成「需关注」

为推进 T-21 接入真实连接表，本轮**实跑**了采集脚本，第一版输出直接暴露两个问题：

```
C|TCP|[2409:8a55:...]:62870|[2409:8c04:...]:443|Established|Doubao|11688
                                                                   ^^^^^^^^^
```

| 实跑得到的值 | 界面判色所用的值 | 后果 |
| :--- | :--- | :--- |
| `Established`（42 条） | `ESTABLISHED` | 不命中 |
| `Listen`（33 条） | `LISTENING` | 不命中 |
| `TimeWait` / `CloseWait` | `TIME_WAIT` / `CLOSE_WAIT` | 不命中 |

`network_screen.dart` 的判色是三段式：`ESTABLISHED` → 绿、`LISTENING` → 蓝、
**其他 → 琥珀色（警告语义）**。

⇒ **全部连接都落到第三段**。用户排查可疑外联时，看到的是
「一整屏 amber 警告」，而真正需要关注的 `CloseWait`（可能是半关闭泄漏）
与「正常的 Established」**颜色完全相同**。结论完全相反。

**这不是崩溃，是静默的方向性错误** —— 与本项目已记录的 ping 正则
「把成功安静地报成失败」属同一类，只是这次更严重（不只是真假，是**反了**）。

**修复**：新增 `normalizeConnectionState()`（纯函数，处理大小写 / 下划线 /
首尾空白，且对已归一化输入幂等），在解析层统一；加单测锁定。

---

## 2. 问题清单

### 2.1 严重

#### S-1 结束进程存在 PID 复用竞态（安全）

- **位置**：`lib/main.dart:_handleKillProcess`、`lib/services/process_service{,_io,_web}.dart`
- **现象**：见 §1.1
- **修复**：终止前实时复核 PID 归属；名称不一致或进程已消失即取消；
  复核后重新判定白名单
- **回归防护**：`ProcessListService.queryProcessName` 的 Web 桩恒返回 `null`
  （= 拒绝执行），保证「查不到就不能杀」这条不变量在所有平台成立

#### S-2 连接表状态名未归一化

- **位置**：`lib/services/network_connection_service_io.dart`、`network_screen.dart`
- **现象**：见 §1.2
- **修复**：`normalizeConnectionState()`，覆盖 9 种状态 + 未知态大写化兜底
- **回归防护**：`test/services/network_connection_service_test.dart` 以**本机实跑
  得到的真实状态值**为输入做断言（而非自造样本），并显式断言
  「归一化后 ESTABLISHED / LISTENING 均被界面判色命中」

### 2.2 重要

#### I-1 `TimeWait` 连接被凭空归属到「Idle (PID 0)」

- **位置**：`lib/services/network_connection_service_io.dart`
- **现象**：`TimeWait` / `CloseWait` 状态的套接字 `OwningProcess` 为 **0**
  （内核已不再持有该套接字）。而 Windows 上 **PID 0 恰好存在一个名为
  `Idle` 的进程**（`Get-Process` 会返回它）。
  第一版过滤条件只判 `$null -ne $_.OwningProcess` ⇒ 实跑输出中大量连接被写成
  `TimeWait|Idle|0`。**凭空给一条无主连接安上了一个进程名。**
- **修复**：PowerShell 侧改按 `OwningProcess -gt 0` 过滤；Dart 侧二次拒绝 `pid <= 0`
- **教训**：这是本项目「**字段存在 ≠ 字段口径正确**」反模式的**第 4 次实证**。
  前三次：`$p.CPU` 是累计秒数、`PercentProcessorTime` 跨全部逻辑核、
  ping 正则只写英文。**共同点：字段有值 ≠ 值可直接使用。**
  本次的特别之处在于「有值」（0）恰好**命中了一个真实存在的进程名**，
  比「读到 0」更隐蔽。

#### I-2 设置页三个开关是「死开关」

- **位置**：`lib/screens/settings_screen.dart`
- **现象**：`autoStartWithWindows` / `minimizeToTray` / `confirmBeforeClean`
  三个值 grep 全库确认**只在 `main.dart` 的 State 字段 ↔ 本页之间来回传递，
  无任何消费点**：
  - 「开机随 Windows 自动启动」未写任何注册表 Run 键；
  - 「最小化到系统托盘」未挂接 `window_manager` 之类能力，
    点关闭走默认行为（结束进程）；
  - 「清理前二次确认」未被 `CleanerScreen` 的任何弹窗读取。

  而副文本断言真实行为（「开机即时进行后台静默健康监控」「保持后台守护运行」）。
- **修复**：新增 `UnwiredFeatureNotice` 组件如实标注三者均未接入、
  切换不改变系统行为、且不会被记住。**刻意不删开关** —— 保留产品入口与接入位点。

> **元发现**：这是「虚假成功提示」的**第三个形态**。前两个形态
> （同步弹提示、伪装成进行中的进度动画）都发生在「操作完成」之后；
> **本形态发生在「操作本身就不存在」** —— 用户拨动开关会得到
> 「设置已生效」的合理错觉，比前两者更隐蔽，因为**界面确实变了**。
>
> ⇒ **审查纪律更新**：审查 UI 控件时须额外回答
> **「这个控件的值被谁读取？在代码里能 grep 到吗？」**

#### I-3 仪表盘「开机提速: -0.0 秒」

- **位置**：`lib/screens/dashboard_screen.dart`
- **现象**：`_bootTimeSavedSec` grep 确认**全库从未被写入**（只有声明与读取），
  恒为 0 且永不变化，却在**绿色（= 已达成）**语义色下渲染成一个「成果」指标，
  且带负号。
- **修复**：改为「未接入」+ 中性色。本工具不采集开机耗时、也不写注册表，
  真实收益无从产生。

### 2.3 一般

#### G-1 计划任务页硬编码「上次执行状态: 正常全部就绪」

- **位置**：`lib/screens/tasks_screen.dart`
- **现象**：该断言与**同一行**的真实值 `lastIdleTriggerText` 矛盾；
  且「就绪」无任何判定来源（空闲触发器只执行 `MaintenanceAction`，
  从不校验任务本身可执行性）。
- **修复**：改为只陈述可由列表算出的「已启用 N 项 / 共 M 项」

#### G-2 自有注释引入的编码损坏

- **位置**：`lib/services/network_connection_service_io.dart`
- **现象**：本轮写入时一个汉字被写成替换字符（U+FFFD）。
- **修复**：由 `build/encoding_audit.cjs` 抓出并修复。
  **再次验证该脚本的价值** —— 它捕获的是人工通读**必然漏掉**的问题。

#### G-3 `network_screen.dart` 超行数

- **现象**：本轮改动使其达 491 行（改动前已 352 行）。
- **修复**：抽出 `network_connections_tab.dart`（独立 library，非 part 文件，
  理由见下）与 `widgets/demo_data_notice.dart`，回到 **310 行**。

> **part 文件两条铁律复习**（本项目已踩坑）：`part of` 必须是 part 文件中
> **唯一**的 directive（不能再写 import）；part 文件只能看到宿主 library
> **自身的 import** 与顶层声明。**纯 widget 部件一律做独立 library。**

---

## 3. T-21 进展：网络连接表真实化

新增 `lib/services/network_connection_service{,_io,_web}.dart`（条件导出）。

### 为什么连接表的危害等级高于普通编造数据

进程列表接了真实 `killPid`（破坏性操作），上一轮已定性为**安全问题**。
连接表的性质不同但同样严重：**它是用户排查「本机是否存在可疑外联」时的
唯一依据**。

- 编造的指标只是数字不好看；
- **编造的取证表会直接导致误判**（漏掉真实外联 = 安全风险漏检）
  **或误报**（看到不存在的连接 = 误伤正常进程）。

⇒ Web 桩一律返回 `ok=false`，**绝不返回 `seed_data.connections`**。

### 实现要点

| 要点 | 决策与理由 |
| :--- | :--- |
| 数据源 | `Get-NetTCPConnection`（TCP）+ `Get-NetUDPEndpoint`（UDP） |
| 进程名关联 | `Get-Process` 建哈希表按 `OwningProcess` 关联；**不做逐个 WMI 调用**（需 200+ 次，代价远超收益） |
| `Bound` 状态 | **丢弃**。本机实跑 127 条 TCP 中绝大多数为 `Bound`（形如 `[::]:62870 → [::]:0`），是内核套接字绑定中间态，对用户无判断价值却挤占列表前排 |
| PID 0 | **丢弃**（见 I-1） |
| 状态名 | 归一化（见 S-2） |
| 条目上限 | 400 条；**超出时在 message 中如实上报截断**（真实机器连接数可达数百上千，静默截断会让用户以为「本机只有这么多连接」） |
| 进程名解析不到 | 留空 → 渲染为「进程未解析」，不用任何猜测 |
| 排序 | 已建立 → 监听 → 半开 → 其余，避免采集顺序随机导致列表跳动 |
| 刷新 | 独立 10s 定时器 + 重入守卫；**失败时保留上一次的真实列表**（不清空），并只在「由成功转为失败」时记一次日志（避免每 10s 刷屏） |

---

## 4. 安全性审查结论

### 4.1 本轮修复

- [x] **PID 复用竞态**（S-1）：终止前实时复核身份
- [x] **状态名归一化**（S-2）：消除方向性误判
- [x] **无主连接被归属到 Idle 进程**（I-1）
- [x] **三个死开关**（I-2）：消除「设置已生效」错觉

### 4.2 复核未发现（与前四轮一致）

| 面向 | 结论 |
| :--- | :--- |
| 命令注入 | 全部 `Process.run` 均为**参数数组** + `runInShell: false`；静态扫描 `runInShell: true` 零命中；提权代理用 `CreateProcessW` + 参数白名单 |
| 提权代理 token | v1.8.157 的路径绑定校验在位（`elevated_helper.cpp:222-233`），本轮复核确认未被回退 |
| 路径遍历 | `server/index.js` 的 `sendFile` 全为**硬编码绝对路径**，不接受用户输入 |
| SQL 注入 | 无数据库 |
| DOM XSS | `prototype/js/app.js` 的 toast / InfoBar 已改 `textContent`（v1.8.156）；`site/app.js:49` 的 `innerHTML` 取自静态常量表且有 `if (!p) return` 守卫，**复核为不构成 XSS**，不改动仅记录 |
| 开发服务器绑定面 | `HOST` 默认 `127.0.0.1`、CORS 收敛为仅回环来源（v1.8.155 已修，本轮复核在位） |
| 敏感信息泄露 | 自启巡检刻意只输出聚合计数；进程归属用户字段留空而非猜测 |
| 硬编码密钥 | 全库扫描 `api_key` / `secret` / `password` / 硬编码 token **零命中** |

---

## 5. 验证结果

| 项目 | 结果 |
| :-- | :-- |
| **连接采集 PowerShell 脚本实跑** | ✅ `COUNTS\|105\|0`，输出 106 行 |
| **状态归一化 + PID 过滤实跑验证** | ✅ 134 条连接：`ESTABLISHED=69` / `LISTENING=63` / `CLOSE_WAIT=2`；`Idle/PID0 残留 = 0`；排序首条为 `ESTABLISHED/System(4)` |
| **单 PID 实时查询实跑** | ✅ PID 4 → `System`；PID 999999 → 空串（正确表示「不存在」） |
| **白名单回归（38 条断言）** | ✅ 全部通过（含 `lsass2` / `csrssX` / `explorer2` **不**触发保护） |
| `check_version_consistency.mjs` | ✅ **13 项 = v1.8.159** |
| `check_large_files.mjs` | ⚠️ 12 个超限文件，**但该门禁 `process.exit(0)` 仅告警**，不阻断 CI（本轮已把 `network_screen` 从 491 降到 310） |
| 括号平衡（79 个 Dart 文件） | ✅ 0 处不平衡 |
| 禁用 API 扫描（**已剥离注释**） | ✅ 4 项全零命中 |
| 未使用局部变量扫描 | ✅ 0 处 |
| 编码审计（106 文件） | ⚠️ 首轮抓到 1 处 U+FFFD（G-2）→ 修复后 ✅ **0 处** |
| **`flutter analyze` / `flutter test`** | ❌ **未运行**（本机无 Flutter/Dart 工具链，E: 盘不可访问，**第 4 次探测确认**），**以 CI（`build.yml`）结果为准** |

### 未经编译验证的风险点（按优先级）

1. **`NetworkScreen` 构造器新增 3 个必填参数**（`listOk` / `listMessage` /
   `loadPingReport`）—— `main.dart` 已同步，但**任何遗漏调用点都会编译失败**
   （含测试文件）；
2. `network_connections_tab.dart` 是**新增文件**，需确认 `fluent_widgets.dart`
   导出的 `StatusBadge` 在其中可见（已核对 barrel 含 `status_badge.dart`）；
3. `process_service_io.dart` 新增的 `queryProcessName` 用了**运行时字符串拼接**
   生成 PowerShell 参数（非 const 数组）—— 与其余方法的 `const <String>[...]`
   风格不同，**分析器不会报错**（不是 lint 违规），但需确认无 lint 命中；
4. `settings_screen.dart` 删除了 `final isDark`（改为 `const` 组件后不再需要），
   需确认该文件无其他 `isDark` 引用残留。

---

## 6. 下轮建议

1. **CI 优先**：本轮 6 个新增/修改的 Dart 文件未经编译验证，风险点见 §5。
2. **T-21 剩余**：
   - **启动项明细真实化**（读注册表 Run 键，`startup_inspection` 已有只读聚合计数，
     需扩展为明细 + 与「启动项管理」页的三类 Tab 对齐）；
   - **大文件枚举**（`CleanerScreen` 的 `_startScan` 目前如实说明「不访问磁盘」，
     接入真实目录遍历后可真正实现；但**必须在枚举之后再实现删除**，
     且沿用 T-20 决策的**回收站软删除**）。
3. **应用流量排行**：Windows 性能计数器的网络计数器**只到网卡级、无按进程维度**，
   ⇒ **没有可靠来源**。本轮已用 `DemoDataNotice` 在界面上标注。
   若要真实实现需 ETW / `Win32_PerfRawData`，成本与风险都很高，
   **建议明确判定为「不接入」并从任务清单移除**，而不是无限期挂着。
4. **`main.dart` 已 922 行**（God object），T-17 屏幕级测试需先重构为可注入形态。
   本轮已为 `NetworkScreen` 注入 `loadPingReport`，是朝这个方向的第一步。
5. **审查纪律补充（本轮新增）**：审查任何 UI 控件时，除「调用了什么系统 API」
   外须额外回答 **「这个控件的值被谁读取？grep 得到吗？」**——
   这是「死开关」类缺陷（I-2）的唯一发现手段。