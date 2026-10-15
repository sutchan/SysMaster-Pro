# 代码审查与安全性审查报告 · 第 10 轮

- **审查日期**：2026-10-15
- **审查基准**：`dbf0c60`（v1.8.165）
- **修复版本**：v1.8.166
- **审查范围**：`lib/` 全量（94 个 Dart 文件）+ `test/`（11 个）+ `windows/` + `prototype/` + `site/` + `server/`
- **审查重点**：第 9 轮（T-16 / T-21 收尾）新增的 4 个真实采集服务 + 回收站软删除
- **验证手段**：本机**无 Flutter/Dart 工具链**（第 7 次探测确认），故 PowerShell 脚本**全部实跑验证**（含从 Dart 源码正则提取脚本正文后执行）

---

## 0. 结论摘要

| 严重程度 | 数量 | 状态 |
| :-- | --: | :-- |
| 严重（含安全） | 5 | 全部已修复并实跑验证 |
| 重要 | 3 | 全部已修复并实跑验证 |
| 一般 | 1 | 已修复 |
| **安全发现** | **1（命令注入，可利用）** | **已修复并实跑验证** |

**一句话结论**：v1.8.164 声称接入的两个「真实采集」功能（自启动项、大文件）与「真实回收站软删除」，**在真机上 100% 无法工作**；且软删除通道存在**可直接利用的 PowerShell 命令注入**。

---

## 1. 严重缺陷

### C-1【严重·安全】回收站软删除存在可直接利用的 PowerShell 命令注入

- **位置**：`lib/services/junk_clean_service_io.dart:110`（v1.8.164）
- **触发路径**：清理页「大文件透视」→ 选中大文件 → 删除选中 → `JunkCleanService.moveFiles(paths)`

**根因**：Dart 侧仅做 `e.replaceAll('"', '\\"')` 就把路径拼进 `-Command`脚本文本。PowerShell 在**双引号内先做变量/子表达式展开**，因此路径中的 `$(...)` 会被执行。

**实跑证据**（`build/r10_injection_current.ps1`，完全复刻第 110 行拼装逻辑）：

```
EVIL=C:\Users\admin\Downloads\x$(New-Item -ItemType File -Path ...\r10_marker4.txt -Force).iso
PAYLOAD="C:\Users\admin\Downloads\x$(New-Item ...).iso"
LINE=foreach ($p in ("C:\...\x$(New-Item ...).iso" | ConvertFrom-Json)) { ... }
MARKER_EXISTS=True        ← 标记文件被创建 ⇒ 任意命令已执行
```

**危害**：文件名来自真实磁盘枚举。攻击者只需在用户下载目录放置一个名为 `x$(...).iso` 的大文件（>1GB 才会被枚举到），用户点一次「删除选中」即触发任意命令执行。

**修复**：改用 **base64(UTF-8(JSON))** 通道 —— base64 字母表 `A-Za-z0-9+/=` 在 PowerShell 中无语义，且顺带修正了 C-2 的转义方向错误。

**修复后验证**：
```
RESULT={"fileCount":0,"freedBytes":0}   ← 脚本正常运行
MARKER_EXISTS=False                     ← 注入被阻断
```

⚠️ **本项目第 7 次实证「验证工具自身缺陷伪装成代码缺陷」**：我的第一版修复把 base64 **不加引号**拼入，PowerShell 5.1 因base64 结尾的 `=` padding 报「方法调用中缺少")"」，脚本输出为空。若只看代码不看实跑，会误判为「修复无效」而再次改错。已在脚本注释中固化该约束。

---

### C-2【严重】JSON 转义方向写反 ⇒ 垃圾清理功能 100% 失效

- **位置**：`lib/services/junk_clean_service_io.dart:110`（v1.8.164）
- **根因**：JSON 规范要求 `\` 写作 `\\`、而原代码把 `"` 写作 `\"`——两者恰好写反。
- **实跑证据**：
```
PAYLOAD="C:\Windows\Temp","C:\Windows\SoftwareDistribution\Download"
PARSE_FAIL=无法识别的转义序列。
```
- **影响**：任何真实 Windows 路径都会让 `ConvertFrom-Json` 抛错 ⇒ `$files` 恒为空 ⇒ `fileCount=0` ⇒ 界面恒报「未能移动任何文件」。**功能从未成功执行过一次**。
- **修复**：随 C-1 一并改为 `jsonEncode` + base64。

---

### C-3【严重】自启动项采集脚本累加器作用域错误 ⇒ 功能 100% 失效

- **位置**：`lib/services/startup_service_script.dart`（v1.8.164）
- **根因**：`$arr = @()` + 函数内 `$arr += $o`。PowerShell 中 `+=` 会先把变量复制到**函数本地作用域**再赋值，父作用域 `$arr` 始终为空。
- **实跑证据**（从 Dart 源码提取脚本正文执行）：
```
EXTRACTED_LEN=3212
ELAPSED_SEC=4.2
OUT_LEN=0        ← 输出空字符串
>>> OUTPUT IS EMPTY <<<
```
⇒ `StartupListService._parse('')` 恒返回 `kStartupListUnavailable` ⇒ 启动项页**永远**显示「未采集」，尽管本机实测有 3 个注册表自启项、61 个 Automatic 服务、18 个 Logon 计划任务。

- **修复**：改用引用类型 `[System.Collections.ArrayList]` + `[void]$arr.Add()`。
- **修复后验证**：
```
OUT_LEN=10504  IS_ARRAY=True  ITEM_COUNT=82
  TYPE 注册表启动项=3 / Windows 服务=61 / 计划任务=18
```

---

### C-4【严重】大文件枚举超时预算不足一个数量级 ⇒ 功能 100% 失效

- **位置**：`lib/services/large_file_service_io.dart`（v1.8.164）
- **实跑证据**（本机全盘 `Get-ChildItem -Recurse`）：
```
ELAPSED_SEC=314.6     ← 真实耗时
BIG_COUNT=1           ← C:\Windows\MEMORY.DMP 1.46GB
```
- **根因**：Dart 侧 `.timeout(const Duration(seconds: 60))`。**60s vs 实测 314.6s ⇒ 该功能在任何真实机器上必然超时失败**。
- **修复**：放宽至 420s（7 分钟）。

---

### C-5【严重】PowerShell 单元素数组退化为对象 ⇒ 枚举到 1 个文件反而报「解析失败」

- **位置**：`startup_service_script.dart`、`large_file_service_io.dart` 的 `ConvertTo-Json`
- **根因**：PS 5.1 中 `$arr | ConvertTo-Json` 在 `$arr` 只有 1 个元素时输出 `{"name":...}`（**对象**）而非数组；Dart 侧 `jsonDecode(out) as List<dynamic>` 抛 `TypeError`。
- **实跑证据**：
```
JSON={"name":"MEMORY.DMP",...}
IS_ARRAY=False
PS_TYPEOF=PSCustomObject
>>> DART_CAST_FAIL: 不是数组 <<<
```
本机大文件恰为**1 个** ⇒ 即使修好 C-4 的超时，该功能仍会失败。
- **修复**：脚本侧改用 `ConvertTo-Json -InputObject @($arr)` 强制数组形状；Dart 侧再加一层防御（容忍对象并包成单元素数组）。

---

## 2. 重要缺陷

### I-1【重要】注册表自启项路径在空格处被截断

- **位置**：`startup_service_script.dart`（v1.8.164）
- **根因**：`$exe = ($t -split '\s+')[0]`。对 `C:\Program Files\...\foo.exe -flag` 这类**未加引号且含空格**的命令行会截断成 `C:\Program`。
- **实跑证据**（修复前真实输出）：
```json
{"name":"WorkBuddy.WorkBuddy","publisher":"未知发布者","path":"C:\\Program",...}
```
⇒ 界面「路径」列显示一个**不存在的路径**（"字段存在 ≠ 字段口径正确"第 6 次实证）。
- **修复**：改为正则匹配到可执行扩展名边界 `'^(.+?\.(?:exe|com|bat|cmd|scr))(?=\s|$)'`。
- **修复后验证**：`WB_PATH=C:\Program Files\WorkBuddy\WorkBuddy.exe`✅

---

### I-2【重要·虚假成功】c4 / c5 分类从未被清理，却显示为「已清理」

- **位置**：`lib/controllers/app_controller_handlers.dart:65-71`（v1.8.164）
- **根因**：`clean()` 只为 c1/c2/c3 提供目录映射，c4（回收站残留）/ c5（应用日志）**刻意无映射、从未被删除**；但 `handleClean` 在 `result.ok` 时把**所有选中分类**一律置 `isCleaned = true`。
- **危害**：只要同批的 c1 成功，c4/c5 就会在界面上显示绿色「已清理」——**把「没做」谎报成「做了」**。属本项目「虚假成功提示」家族，也是 v1.8.160 教训「**如实说明本身是假话**」的同构复发。
- **修复**：新增 `JunkCleanService.isSupportedCategory(id)`，仅标记有映射的分类；对无映射的分类写 warning 审计日志。

---

### I-3【重要】服务类自启项的 `path` 字段填的是服务名而非路径

- **位置**：`startup_service_script.dart:92`
- **现状**：`AddItem ... -path $_.Name`，界面统一渲染「路径: {path}」⇒ Windows 服务一栏显示 `路径: RpcSs`、`路径: AudioEndpointBuilder`，语义错误。
- **判定**：**本轮不修**。需连同「服务应显示 `ImagePath` 还是保持服务名」一起决策，且涉及 200 行门禁下的文件拆分；已记入 `docs/tasks.md` 待办，避免下轮遗漏。

---

## 3. 一般缺陷

### G-1【一般】`_startScan` 状态文案与已接入真实枚举的事实矛盾

- **位置**：`lib/screens/cleaner_screen.dart:92`
- **现状**：文案仍称「以上条目为内置演示数据……本次未读取任何文件」，但大文件 Tab **已接入真实磁盘枚举**（v1.8.164）。
- **修复**：改为分别说明两Tab 的数据来源（大文件＝真实枚举；分类体积＝演示数据）。

---

## 4. 安全性审查结论

| 检查项 | 结论 |
| :-- | :-- |
| **命令注入** | ❌ **发现 1 项严重漏洞并已修复**（C-1，回收站 payload 通道，实跑证明可执行任意命令） |
| 路径遍历 | ✅ 无。清理目录为代码常量白名单；大文件路径来自本机枚举且需用户勾选 |
| 提权代理 token 路径绑定 | ✅ 在位（`elevated_helper.cpp:222-233`），本轮复核通过 |
| 白名单常量性质 | ✅ `kSystemCoreProcessNames` 仍为代码常量，未受本轮改动影响 |
| 进程终止身份复核 | ✅ 未改动（v1.8.159 修复保持有效） |
| 硬编码密钥 | ✅ 零命中 |
| SQL 注入 / 开发服务器绑定面 | ✅ 无 DB；开发服务器仍为回环 + CORS 收敛 |
| 潜伏 XSS sink | ✅ 仍为原型阶段技术债（数据全来自 `MOCK_*` 常量），刻意不改 |
| **注入面横向普查** | ⚠️ 本轮新增的 3 个PowerShell 服务中，**只有 junk_clean 有动态入参**；`startup_service_script` / `large_file_service` 为纯静态脚本，无注入面 |

**本轮安全审查的方法论价值**：C-1 与 C-2 是**同一个根因的两个表现**（payload 通道选错），而**两者互相掩盖**——C-2 的 JSON 解析失败发生在 `foreach` 内部，若不逐层实跑极易误判为「注入被 JSON 错误挡住了、不可利用」。**唯有实跑才能确认注入在解析失败前已经执行。**

---

## 5. 本轮自身的三次失误（元教训）

| # | 失误 | 修正方式 |
| :-- | :-- | :-- |
| 1 | 修复 C-1 的第一版把 base64 不加引号拼接，PS 因 `=` padding 解析失败 | 实跑发现输出为空 → 加单引号 → 复跑通过 |
| 2 | 验证脚本 `if (-lt 0)` 漏写 `$i`，导致无限循环卡死 8 分钟 | 拆分验证脚本、修正比较式|
| 3 | PowerShell 函数返回数组被自动展开，`$segs[0]` 取到字符而非数组（`TEMPLATE_LEN=74` 实为字符 'J' 的编码） | 改用 `ArrayList` + `,$list.ToArray()` 阻止展开 |

⇒ **再次印证第 7 条纪律：验证脚本自身的缺陷会伪装成代码缺陷，只读代码绝对发现不了，必须实跑。**

---

## 6. 验证结果

| 项目 | 结果 |
| :-- | :-- |
| 自启动项脚本实跑（修复后） | ✅ 82 项（注册表 3 / 服务 61 / 计划任务 18），耗时 4.9s |
| 回收站脚本实跑（修复后） | ✅ 返回合法 JSON，注入被阻断 |
| 大文件枚举实跑计时 | ✅ 314.6s（据此设定 420s 预算） |
| 注册表路径截断修复 | ✅ `C:\Program Files\WorkBuddy\WorkBuddy.exe` |
| `dart_static_check.cjs` | ✅ 见下 |
| `dup_decl_scan.cjs` | ✅ 0 处 |
| `encoding_audit.cjs` | ✅ 0 处 |
| `shortcut_contract_scan.cjs` | ✅ 契约一致 |
| `verify_whitelist.cjs` | ✅ 38 条断言通过 |
| `verify_guardrails.cjs` | ✅ 护栏自证通过 |
| `verify_test_assertions.cjs` | ✅ 断言可命中 |
| `check_large_files.mjs` | ✅ 无新增超限文件 |
| `check_version_consistency.mjs` | ✅ 13 项 = v1.8.166 |

⚠️ **验证边界**：本机无 Flutter/Dart 工具链，**本轮 6 个 Dart 文件的改动未经 `flutter analyze` / `flutter test`**，必须以 CI（`build.yml`）结果为准。风险最高处：`junk_clean_script.dart` 新增了 `''' + "'" + payloadB64 + "'" + r'''` 的多段字符串拼接，其括号/引号配对已人工核对（raw string 内无未转义 `'''`）。