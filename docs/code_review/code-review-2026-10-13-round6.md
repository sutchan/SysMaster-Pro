# 代码审查报告 · 第 6 轮（v1.8.163）

**审查日期**：2026-10-13
**审查基准**：`fbe8662`（v1.8.162）
**审查范围**：`lib/` 全部 83 个 Dart 文件、`test/` 8 个文件、`scripts/` 门禁、`server/`、`windows/` 原生代码、`prototype/` + `site/`
**问题总数**：**5 项**（严重 3 / 重要 2），**全部已修复**
**验证边界**：⚠️ **本机无 Flutter/Dart 工具链（第 6 次探测确认，`E:` 盘仍不可访问、`where flutter/dart` 无结果）**。本轮 Dart 改动（7 文件）**未经 `flutter analyze` / `flutter test`**，**必须以 CI（`build.yml`）结果为准**。

---

## 摘要

本轮审查的对象是上一轮（T-23）刚落地的 `main.dart` 上帝对象拆分。**三项严重缺陷全部来自这次重构**，且**全部躲过了上一轮的全部验证手段**——上一轮报告称「本地 `flutter analyze` 0 问题 + `flutter test` +67 全绿」，而这些缺陷对分析器、单测、静态扫描**都是隐形的**。

这是本项目记录在案的模式性隐患的最新一次实例：**「重构」被当成低风险变更，但跨文件搬移恰恰是语义级缺陷的高发区。**

| 级别 | 数量 | 全部来自 |
| :-- | :--: | :-- |
| 🔴 严重 | 3 | T-23 重构（快捷键断裂 / 空闲基准丢失 / build 期间 setState 崩溃） |
| 🟡 重要 | 1 | 早于本轮的刻度口径分裂 |
| ⚪ 一般 | 1 | 本轮顺带修掉的格式问题 |

---

## 一、🔴 严重 1：快捷键契约在重构中被静默改写

### 现象

`lib/ui/main_shell_keys.dart`（T-23 新建，从 `_MainShellState._handleKeyEvent` 抽出）绑定的组合键与重构前**完全不同**：

| | 重构前（`main.dart::_handleKeyEvent`） | 重构后（`main_shell_keys.dart`） |
| :-- | :-- | :-- |
| 命令面板 | `Ctrl+K` | `Ctrl+K` ✅ |
| 一键体检 | `Ctrl+Shift+O` | `Ctrl+Q` ❌ |
| 跳 C 盘清理页 | `Ctrl+Shift+C` | **完全删除** ❌❌ |
| 内存深度整理 | `Ctrl+Shift+M` | `Ctrl+M` ❌ |

原实现有 `isShift` 判别，重构后**判别式里根本没有 `isShiftPressed`**。

### 三重后果

**① UI 断言了一个不存在的绑定（「死提示」——本项目「虚假成功提示」家族的第 5 个形态）**

`app_top_bar.dart` 一键体检按钮的 tooltip 至今写着：

```dart
tooltip: '一键系统体检 (Ctrl+Shift+O)',
```

但该组合键在重构后**已无任何分支会命中**。用户照 tooltip 试，按键无反应。

> 已知形态：① 同步弹成功提示 ② 伪装成「进行中」的进度动画 ③ 死开关 ④「如实说明」本身是假话 ⑤ **死提示（本轮新增）**。
> ⑤ 与 ③ 同源但更隐蔽：③ 的开关拨动后界面确实变了；⑤ 的界面**完全不变**，用户只会认为程序卡了。

**② 修饰键未判别导致误触发**

`Ctrl+Shift+Q` 与 `Ctrl+Shift+M` 同样会命中 `keyQ` / `keyM` 分支（因为代码根本不看 Shift）。

**③ 功能整体丢失且无替代**

`Ctrl+Shift+C`（秒级跳 C 盘清理页）在重构后**没有任何等价入口**——快捷键没了，命令面板里也没有对应指令（`command_palette.dart` 的 `onSubmitted` 路由只认中文关键词）。

**④ 文档漂移**

`docs/tasks.md` §3 的 T-11 验证清单仍完整列出四个旧快捷键，与实现双向不符。

### 为什么全部既有护栏都没抓到

| 护栏 | 结果 | 原因 |
| :-- | :-- | :-- |
| 括号平衡 | 🟢 绿 | 语法完全合法 |
| 禁用 API / 未使用变量 | 🟢 绿 | 不涉及 |
| 重复声明扫描 | 🟢 绿 | 不涉及 |
| `flutter analyze` | 🟢 绿 | `handleShellKeyEvent` 类型完全正确，只是**绑定集合**变了 |
| `flutter test`（+67） | 🟢 绿 | 无任何测试覆盖快捷键 |
| `encoding_audit` | 🟢 绿 | 与编码无关 |

**根因**：这是**跨文件语义一致性**缺陷——「A 文件里的字符串」与「B 文件里的分支」之间的约束关系。既有护栏全部是**单文件内**的语法/词法/局部语义检查，**结构上无法表达跨文件约束**。

### 修复

恢复**已文档化**的契约（`Ctrl+K` / `Shift+O` / `Shift+C` / `Shift+M`），同时保留 `Ctrl+Q` / `Ctrl+M` 作为别名，两者并存。`isShiftPressed` 判别恢复。

---

## 二、🔴 严重 2：键盘活动不再喂入空闲基准（比「少了个功能」更糟）

### 现象

重构前 `_handleKeyEvent` 的第一句就是：

```dart
if (event is KeyDownEvent) {
  _idleTrigger.notifyUserActivity();   // ← 键盘活动刷新空闲基准（T-13）
```

重构后的 `handleShellKeyEvent` **完全没有这句**。全库 grep 确认喂入点只剩三个指针事件：

```
main_shell_layout.dart:48  onPointerDown
main_shell_layout.dart:49  onPointerMove
main_shell_layout.dart:50  onPointerSignal
```

### 后果：不是功能缺失，是**反效果**

空闲基准只靠鼠标指针刷新 ⇒ **纯键盘用户永远不会被识别为「在用」**：

1. 用户打开命令面板（`Ctrl+K`）打字搜索，或在启动项/进程页搜索框里输入筛选词；
2. 全程不碰鼠标；
3. 15 分钟后 `IdleTriggerService` 判定「空闲时长 ≥ 15 分钟」且 CPU < 10% ⇒ **触发**；
4. 空闲触发器执行各已启用维护计划，其中包括 **memoryTrim**；
5. `MemoryTrimService.trim()` 调用 `kernel32!EmptyWorkingSet`，**回收工作集最大的 24 个进程**——**正是用户正在使用的前台应用**；
6. 用户正在敲字的窗口被强行换出物理内存，后续每次访问都要从页面文件重入 ⇒ **前台卡顿**。

> 即「防打扰」的空闲触发器，在纯键盘场景下**恰好对正在使用的应用执行了会引发卡顿的操作**。
>
> 这是 T-13 建立的整个机制的前提被破坏：文档明写「活动基准由全局事件喂入：`main.dart` 的 `Listener`（指针）+ `_handleKeyEvent`（键盘）」——重构后文档与实现不符。

### 修复

`notifyUserActivity()` 移至修饰键判定**之前**（用户纯打字时不按 Ctrl，若只在命中快捷键时刷新，纯键盘输入仍不算活动）。

---

## 三、🔴 严重 3：切换 UI 模式时 `setState` 在 build 期间被调用 → 崩 UI

### 现象

```dart
@override
void didUpdateWidget(covariant MainShell oldWidget) {
  if (oldWidget.uiMode != widget.uiMode) {
    ...
    if (widget.uiMode != UiMode.expert && items[idx].mode == UiMode.expert) {
      _controller.selectIndex(0);      // ← 内部会 notifyListeners()
    }
  }
}
```

`AppControllerData.selectIndex`：

```dart
void selectIndex(int index) {
  selectedIndex = index;
  notifyListeners();      // ← 同步通知 ListenableBuilder
}
```

`didUpdateWidget` 是**在父级重建流程中**被调用的。此时同步 `notifyListeners()` → `ListenableBuilder` 在 build 期间调 `setState` → Flutter 抛：

```
setState() or markNeedsBuild() called during build.
```

### 触发路径（很常见）

停在任一专家页（进程管理 / 网络监控 / 审计日志 / 定时维护任务，索引 2/4/6/7）→ 顶栏切「极简模式」→ **直接崩 UI**。

### 讽刺之处

同一个函数上方三行的注释至今写着重构前的正确约束：

> *此处直接赋值而不用 setState——didUpdateWidget 本身已在重建流程中，父级必然会再次 build，无需（也不宜）再 markNeedsBuild。*

重构前实现确实是 `_selectedIndex = 0;`（纯赋值）。T-23 换成 `selectIndex(0)` 时，**把这条被显式写在注释里的约束丢了**。

> **元教训**：重构时**原注释里写明的约束**是最容易被丢弃的东西——代码被搬走了，注释里的「为什么」没有跟着进入新位置的决策过程。

### 修复

恢复为只赋值不通知（本次重建本就会读取新值）。

---

## 四、🟡 重要：网络吞吐有三处互不一致的满量程

### 现象

同一条 `netDownloadMBs` 指标，存在**三个各自发明的刻度**：

| 位置 | 刻度 |
| :-- | :-- |
| `dashboard_screen.dart` 进度条 | `scale: 15.0` |
| `network_screen.dart` 进度条 | `scale: 20.0` |
| `app_controller_metric_sample.dart` 趋势线 | `down / 10.0 * 100` |

### 后果

**同一张卡片上**，进度条与右下角趋势线描述的是两条**不同标定的曲线**：

- 实测 10 MB/s 时 → 趋势线**已顶到 100%**（10/10），进度条只走 **50%**（10/20）；
- 用户无法判断哪条反映真实速率；且趋势线在 ≥10 MB/s 后永久贴顶，失去趋势意义。

> 这是「字段存在 ≠ 字段口径正确」的第 5 次实证。前四次是 `$p.CPU` 累计秒数、`PercentProcessorTime` 跨全部逻辑核、ping 正则只写英文、`TimeWait` 的 `OwningProcess=0`。
> **本次的新意**：数值本身全部是**实测的**，错的不是「取哪个字段」而是「**怎么标定**」——这类错误比取错字段更隐蔽，因为它看起来完全正常。

### 修复

新增单一常量 `kNetFullScaleMBs = 20.0` 与换算函数 `netThroughputToTrend()`（`lib/utils/format.dart`），三处统一引用。函数文档说明为何进度条与趋势线**必须**共用同一满量程。

---

## 五、⚪ 一般：`sampleOnce` 缩进错位

`app_controller_metric_sample.dart` 的 `sampleOnce` 及其文档注释被顶格到第 0 列。纯格式问题，但会让该分片看起来与其余 7 个不一致。已修正，并补 `../utils/format.dart` import（因新增 `netThroughputToTrend` 调用）。

---

## 六、安全性审查

### 本轮修复

无新增安全修复项。三项严重缺陷均为**可用性/一致性**问题，不构成安全边界削弱。

### 复核未发现（与前六轮一致）

| 项 | 复核方式 | 结论 |
| :-- | :-- | :-- |
| **命令注入** | 全部 `Process.run` 均为参数数组 + `runInShell: false`，静态扫描零命中；提权代理用 `CreateProcessW` + 参数白名单，不经 shell | ✅ |
| **提权代理认证** | `elevated_helper.cpp:222-233` 路径绑定校验在位（token 须同时出现在请求与响应文件路径中），参数经 `IsSafeServiceName` 白名单 | ✅ |
| **进程终止越权** | `killProcess` 三重防护：列表未采集成功即拒绝 → `queryProcessName` 实时复核 PID 归属 → 复核后**按当前进程名重新判白名单**；白名单为代码常量精确匹配，无前缀/子串匹配 | ✅ |
| **路径遍历** | `sendFile` 全为硬编码绝对路径，不接受用户输入 | ✅ |
| **SQL 注入** | 无数据库 | ✅ |
| **DOM XSS** | `prototype/js/app.js` 已改 `textContent`；`site/app.js:49` 取自静态 `ICONS` 表且有守卫 | ✅ |
| **潜伏 sink** | `prototype/js/interactions.js` 13 处 `innerHTML` + `charts.js:47`，数据全来自 `MOCK_*` 常量表，用户输入仅用于 `.includes()` 过滤、**不参与拼接** ⇒ 当前不可利用。属原型演示阶段技术债，仍**刻意不改**（审查轮次内做高风险重构得不偿失） | ⚠️ 已记录 |
| **敏感信息泄露** | 自启巡检只输出聚合计数，刻意不输出含用户名与安装路径的明细 | ✅ |
| **开发服务器绑定面** | `HOST` 默认 `127.0.0.1` + CORS 收敛至回环来源 + `limit: '64kb'` + 统一错误处理中间件 | ✅ |
| **硬编码密钥** | 全库扫描 `api_key` / `secret` / `password` / 硬编码 token —— **零命中** | ✅ |

### 一个值得记录的方法论观察

本轮三项严重缺陷**没有一项是安全缺陷**。这与前五轮（每轮 1~2 项安全发现）形成对比。

原因：**重构不改变信任边界**。`killProcess` 的 PID 复核、提权代理的路径绑定、白名单的常量性质——这些都是 T-19/T-20 建立的**结构性**防护，搬移到新文件后依然成立。

> **推论**：审查应按**变更类型**分配注意力。重构轮次的主要风险是**语义一致性断裂**（本轮实证），而非安全边界削弱。安全审查在纯重构轮次可以压缩，但**不能跳过**——它至少要确认「防护随代码一起搬走了，没有在搬移中掉出来」。

---

## 七、验证结果

| 项目 | 结果 |
| :-- | :-- |
| **`shortcut_contract_scan.cjs`（本轮新增）** | ✅ 83 文件；UI 声明与实现组合键完全对应 |
| **`verify_guardrails.cjs`（本轮新增）** | ✅ **3 个护栏自证全部通过**（注入真实缺陷均 FAIL、还原均 OK） |
| `dart_static_check.cjs` | ✅ 括号平衡 91 文件 0 处；禁用 API 4 项全零；未使用局部变量 0 处 |
| `dup_decl_scan.cjs` | ✅ 83 文件 0 处重复声明 |
| `encoding_audit.cjs` | ✅ 121 文件 0 处 |
| `check_version_consistency.mjs` | ✅ **13 项 = v1.8.163** |
| `check_large_files.mjs` | ✅ 无新增超限（10 个已知存量债） |
| **`flutter analyze` / `flutter test`** | ❌ **未运行**（无工具链，**第 6 次探测**）→ **以 CI 为准** |

### ⚠️ 验证工具自身的缺陷（第 6 次实证，本轮再次命中）

新写的 `shortcut_contract_scan.cjs` **第一版同时有两个自身缺陷**，均在首次运行时立刻暴露：

| # | 工具缺陷 | 后果 |
| :-- | :-- | :-- |
| 1 | 扫描 UI 声明时**未剥离注释** | 把自己的缺陷说明文字「`Ctrl+Shift+Q` 因未判别 Shift 也会误触发」当成了未实现的声明，产出 **4 条全假警报**（含 `Ctrl+undefined`）。**照单去「修」这些警报会把已经正确的代码改坏** |
| 2 | 组合键标识切片偏移算错（标识串不含 `Ctrl+` 前缀却按含前缀切片） | 产出 `Ctrl+undefined` 假警报 |

与 v1.8.156「提取 Dart 白名单常量时混入注释导致误报」**完全同构**。

`verify_guardrails.cjs` 的首次注入同样失败：注入的是**全新字段名**而非重复字段——测的其实是「护栏能看见新字段」，而非「护栏能发现重复」。已改为注入同名重复字段。

> **纪律再次验证有效**：「必须注入真实缺陷验证护栏有效性」不是形式主义。本次若只看护栏在干净代码上返回 OK，会同时**漏掉工具的两个自身缺陷**（假警报）与**误判护栏有效性**（首次注入无效却显示 PASS 前的 FAIL 让人困惑）。
>
> ⇒ 新增第 7 条：**注入的缺陷必须是「该护栏声称能抓的那一类真实缺陷」，而非任意人造错误。** 注入一个该护栏本就不负责的缺陷，得到 FAIL 只说明脚本 exit 了，不说明护栏有效。

---

## 八、给下一轮的建议顺序

### 1. 🔴 CI 优先（本轮 7 个 Dart 文件全部未经分析器验证）

风险最高三处：

1. **`main_shell_keys.dart` 是整体重写**——新增 `navigateCleaner` 必填参数，调用点只有 `main_shell_layout.dart:54` 一处（已同步），但需 CI 复核；
2. `AppControllerMetricSample` 新增 `import '../utils/format.dart'`（调用 `netThroughputToTrend`）——需确认无循环依赖（`format.dart` 只 import `models/system_metric.dart`，`app_controller_metric_sample.dart` 本就 import `models/system_models.dart`，无环）；
3. `main_shell.dart` 改为直接写 `_controller.selectedIndex = 0`——需确认 `selectedIndex` 是基类 public 字段（已核对：`AppControllerBase` 中 `int selectedIndex = 0;`，非 final，非私有）。

### 2. 补 `flutter test` 覆盖（当前 +67 用例对快捷键零覆盖）

本轮三项严重缺陷若有任何一项被快捷键相关单测覆盖，都不会逃逸。建议新增 `test/ui/shell_shortcuts_test.dart`，至少锁定：四个文档化组合键各自命中、`Ctrl+Shift+Q` **不**误触发、键盘事件会调用 `notifyUserActivity()`。

> ⚠️ 本轮**未提交**该测试文件——本机无工具链，无法验证 `HardwareKeyboard` 状态模拟能否在 `flutter_test` 中正确驱动，**盲写一个编译不过的测试会让 CI 直接红**。按项目纪律（工具链不可用时不做高风险改动），此项留待有工具链时补。

### 3. T-21 剩余（与上轮一致，无变化）

- **启动项明细**：接入前必须同步决定审计日志脱敏策略（明细含用户名与安装路径）；
- **大文件枚举**：必须先枚举后删除，删除沿用 T-20 回收站软删除决策。

### 4. 大文件拆分（存量债，非本轮引入）

`process_screen` 494 / `dashboard_screen` 477 / `cleaner_screen` 446 / `optimizer_screen` 381 / `startup_screen` 358 —— 仍在 allowlist 中，**须单独一轮、单独验证**，不要与功能修复混做。
