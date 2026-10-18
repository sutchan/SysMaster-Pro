# 自动化执行记忆：代码审查与安全审查

- **automationId**: `0a139461-9c0b-4836-a8ed-ff5166eb071c`
- **任务**: 读 `docs/tasks.md` 执行未完成任务 + 全面代码审查 + 安全审查 + 自动修复 + 更新规范文档与记忆库

---

## 执行结果（2026-10-07，v1.8.156）

- `docs/tasks.md` 未完成任务：**T-17 / T-19 / T-20**
  - **T-19 已完成**：新增 `PlatformCallResult<T>` 三态契约，改造 `hardware_service` + About 页警示条 + PowerShell `ERR` 退化上报 + 12 用例单测
  - **T-20 已完成**：删除策略＝**回收站软删除**；虚假成功提示清理 **11 处 / 6 文件**；累计看板伪造初值归零
  - **T-17 仍阻塞**：本机无 Flutter/Dart 工具链
  - **新增 T-21**（P1）：真实数据源缺失（仪表盘/进程/启动项/网络全是 `Random()` 与种子数据）
- 产出报告 `docs/code_review/code-review-2026-10-07.md`：**14 项（严重 3 / 重要 7 / 一般 4），全部已修复**
- 安全审查：修复 1 项重要（`prototype/js/app.js` DOM XSS sink，潜伏未利用）；复核 5 类漏洞均无问题
- 重写 `docs/build/ci-cd.md`（原文停在 v1.8.138，5 处描述与实际 CI 不符）

## 本轮最重要的认知（务必先读）

### 1. 「虚假成功提示」是系统性反模式，不能当孤立 Bug 修
上一轮只修 `logs_screen` 一处即收工= **误判**。全量扫描发现同类缺陷**遍布 6 文件 11 处**。
定义：UI 文案断言「已成功完成 X」，但代码路径中**不存在任何实现 X 的真实系统调用**。
最严重的不是文案问题，而是**「强制结束进程」只从内存列表移除、从不调用 `Process.kill`** ——用户以为恶意进程已结束，实际仍在运行。
**下轮起**：审查任何 UI 动作前先自问「产生该结论的真实系统调用在哪一行」。

### 2. 我自己写的修复也可能是坏的 —— 必须实跑
为 T-19 加PowerShell 失败上报时，第一版用 `$script:failed = $script:failed + $name + ','`：
- `catch` **确实触发**（调试输出可证），但 `-Command` / `[ScriptBlock]::Create()` 下 `$script:` 写入的是**另一个作用域**，调用方 `$failed` 恒空 ⇒ `ERR` 恒空 ⇒ **退化上报形同虚设且无任何异常**
- 正解：引用类型 `[System.Collections.ArrayList]` + `[void]$acc.Add($x)`
- 实跑对比：修复前 `ERR=` → 修复后 `ERR=MB`
**教训**：这正是 T-19 要治理的同一类缺陷。只读代码绝对发现不了。

### 3. 退化/失败判定必须**双来源**
脚本侧「抛异常」∪ Dart 侧「检出为空」，缺一不可。实证：本机 VM 无 `Win32_BaseBoard` CIM 类，PowerShell **不认为这是错误**（`ERR=` 空）但 `MB=` 空 —— 只有脚本侧机制时这类退化永远发现不了。

### 4. 无工具链时，人工复核要专门盯编译错误
本轮靠自己抓出 3 个：`const X = await ...`（`await` 不能用于 const）、`final T? v;` 后访问 `v.prop`（空安全）、`main.dart` 缺 `import 'dart:io'`。
**改签名（如 `Function(int)` → `Future<String> Function(int)`）后必须 grep 全部调用点。**

---

## 关键经验（下次执行务必先读）

1. **E: 盘可能不可访问** → 每轮**先探测**（`ls "E:/Program Files/Flutter/bin/flutter.bat"` + `which flutter dart`），不要沿用上轮结论。2026-10-07 复核仍不可用。
2. **无 Flutter 时的替代验证**（本轮全部通过）：
   - PowerShell：脚本**写入 `.ps1` 文件**后 `[ScriptBlock]::Create((Get-Content -Raw <file>))` 执行。⚠️ 沙箱**会拦含 `Invoke-Expression` 的内联命令**（"executes arbitrary code"），必须落文件
   - Node 门禁：`check_version_consistency.mjs`、`node --check`
   - **Node 沙箱测 JS 行为**：写 `vm.createContext` + 极简 DOM 桩，抽取被测函数片段单独跑（整页脚本会因`localStorage`/`documentElement` 等报错）
3. **网络盘极慢**（本轮实测）：`wc -l` 3.5min、单文件 `sed` 40s、`node --check` 4.7min。批量改动用 Edit 工具。
4. **⚠️ Edit 工具多行匹配常失败**（文件是 CRLF）→ 改用**单行 Edit** 或写 Node 脚本处理。
5. **⚠️ Read 工具行首的 `→` 是行号分隔符，不是文件内容**——曾误判字符损坏。用 `od -c` 或 Node 复核。
6. **`git` 需先配置**：`git config --global --add safe.directory '//Tanas3/jz_1t/Github/SysMaster-Pro'`。
7. **版本批量替换**：写一次性 Node 脚本按白名单处理（CHANGELOG 只改标题行、排除 `- 20xx` 历史小节），用完即删。

## 审查工具的坑

- **`code-reviewer` skill 对本项目不可用**（两次实测一致）：只扫到 19 个 JS 文件，**完全不覆盖 `lib/` 的 55 个 Dart 文件**，而两轮真实缺陷全在 Dart 侧；其"严重问题"全为误报（localStorage 键名当密钥、静态 mock `innerHTML` 当 SQL 注入）。
- **Dart 必须人工审查**。凡 AI/脚本结论，即便附"路径:行号"，也须独立复核。

## 下次执行的建议顺序

1. 探测 Flutter 工具链 → 有则跑 `flutter analyze` + `flutter test` 验证 v1.8.156 的 Dart 改动（本轮 8 个文件未经编译验证，**风险最高**：`main.dart` 签名变更、`process_screen.dart` 的 `onKillProcess` 改 `Future<String> Function(int)`）
2. **T-21 真实数据源缺失**（当前最高优先）：把 `_startMetricsSimulation` 的 `Random()` 换成真实 `SystemLoadService` 采样；进程列表接 `Get-Process`；启动项接已有的 `StartupInspectionService` 明细
3. T-17：屏幕级测试（需先重构 `main.dart` 为可注入形态，现 800+ 行 God object）
4. 遗留待用户决定：是否恢复重名护栏（幽灵门禁）、是否让大文件门禁对新增文件阻断（现恒exit 0）