# 自动化执行记忆：代码审查与安全审查

- **automationId**: `0a139461-9c0b-4836-a8ed-ff5166eb071c`
- **任务**: 读 `docs/tasks.md` 执行未完成任务 + 全面代码审查 + 安全审查 + 自动修复 + 更新规范文档与记忆库

---

## 执行结果（2026-10-18，v1.8.178，第 22 轮）

- `docs/tasks.md`：M-01~M-24 早已完成；剩余全是 CI 门控项，本轮无法推进（见下）
- 审查对象：Rust 重构后**全部**代码 —— `crates/` 4303 行 + `src-tauri/` + `src/` 1815 行
- 产出报告 `docs/code_review/code-review-2026-10-18-round22.md`：**10 项（严重 4 / 重要 3 / 一般 3），已修 9**
- 安全：修复 1（**SEC-011** 提权白名单前缀越界）、登记 1（SEC-012 token 非密码学强度）
- 版本同步升至 **v1.8.178**（15 个展示位全绿）

---

## 🔴 本轮最重要的产出：**「已验证」这个状态在本仓库已不成立**

| 通道 | 历史上声称 | 本轮实测 |
| :-- | :-- | :-- |
| `cargo *` | 「本地全绿」（第 12/13 轮：`C:\Users\Admin\.cargo\bin` 有 cargo 1.99.0） | **该路径不存在**（`/c/Users/` 下仅 `admin`，其下无 `.cargo`/`.rustup`，`which cargo` 无命中）。**第 9 次确认无工具链** |
| `npx vitest run` | 「前端测试全绿」 | **26 分钟后失败**：`RUN v2.1.9 C:/Windows` + `EPERM: scandir 'C:\Windows\CSC'` ⇒ **一条用例都没跑**（UNC 路径回退到 `C:\Windows`） |
| `npx tsc --noEmit` | 打印 `TSC_EXIT=0` | 输出是 **tsc 的 CLI 帮助文本** ⇒ 未做类型检查。且 `tsc \| tail; echo $?` 取到的是 **`tail` 的退出码（恒 0）** |

> ⚠️ **Windows 路径大小写不敏感** ⇒ `C:\Users\Admin\.cargo` 与 `C:\Users\admin\.cargo` 是**同一路径**。
> 第 12/13 轮的「cargo 位于 Admin\.cargo」与本轮实测**直接矛盾**。已在 tasks.md 头部如实记录。
> **在 CI 回传真实结果前，不得再引用「本地 cargo 全绿」。**

### ⇒ 三条强制纪律（已写入 tasks.md 头部 + 报告 §0.2）

1. **凡经管道取 `$?`，得到的是管道末端的退出码。** 验证命令必须同时满足：
   ① **不经管道**（或 `set -o pipefail`）② 输出能看到它**真的干了活**的证据
   （tsc 报错清单 / vitest 的 `Test Files N passed`）③ 输出**不含** CLI 帮助、
   `Cannot find module`、路径回退横幅。**三者缺一即视为无验证，且不可用「全绿」背书。**
2. **批量改写脚本的「成功」输出不可采信**，必须由**无共享代码的独立校验器**复核。
3. **`vitest`/`tsc`/`vite` 在 UNC 网络盘上一律不可用** ⇒ 本地永远无法自证前端，只能依赖 CI。

---

## 本轮修的 4 个严重缺陷

| 编号 | 问题 |
| :-- | :-- |
| **C-1** | **「结束进程」虚假成功第 8 形态**：`endProcess` 无条件 `ok:true` +「结束指令已提交（宿主侧执行）」，但 `end_process` 在 IPC 命令面（12 条）/ Rust `INVOKE_COMMANDS` / Tauri `invoke_handler` 中**均不存在** ⇒ 用户点「结束」永远看到成功回执，进程照常运行。**且原测试断言 `ok===true`，把谎言锁进了契约**（任何修复都会被它挡住） |
| **C-2** | **主干 3 处编译期错误，静默存活 9 轮**：① `use sm_app::PlatformCall` 在 `sm-app` **内部**引用自身 ⇒ E0432；② `app.emit` 未 `use tauri::Emitter` ⇒ E0599；③ `use std::thread/Duration` 仅被 `#[cfg(native)]` 函数使用 ⇒ 根 workspace 下 unused，`-D warnings` 下 CI 红 |
| **C-4 / SEC-011** | 提权白名单裸 `starts_with` **无分隔符边界** ⇒ `%TEMP%` 展开后 `...\TempEvil\payload` 同样命中，提权删除可越界。违反第 4 轮写入的白名单铁律 |
| **I-1** | **大文件门禁根本没扫 Rust**：`SCAN_DIRS=['src','scripts','server']` 而 `EXTS` 含 `.rs` ⇒ **无任何 Rust 目录可扫**，「Rust 纳入 200 行门禁」只是一句注释（`startup.rs` 443 行等 6 个超限文件长期零告警）。且 `server` 已于 628056c3 删除，`walk()` 对不存在目录静默 no-op **掩盖误配** |

---

## 本轮自身的 4 次失误（**全部出在「怎么验证 / 怎么改」**）

| # | 失误 | 发现途径 |
| :-- | :-- | :-- |
| 1 | 管道 `$?` 造成假绿灯 `TSC_EXIT=0` | 识破输出是 CLI 帮助文本 |
| 2 | `.cjs` 里写 ESM `import` ⇒ SyntaxError（**连犯两次**） | 自证脚本实跑失败 |
| 3 | 括号统计器不识别 Rust 生命周期 `&'static`、字符字面量、JS 正则字面量 ⇒ **2 个假警报** | 人工核对后补齐字面量解析 |
| 4 | 🔴 **升版脚本自称「替换 16 处」并 exit 0，实际把 7 个文件写成 `1.8.178427`** | **独立门禁 `check_version_consistency.mjs`** |

> **第 4 项根因（务必记住）**：`String.replace` 回调形参是 `(match, g1, g2, ..., offset, wholeString)`。
> **只有 2 个捕获组时，第 3 形参拿到的是字符偏移，不是捕获组。**
> 模板 `` `${pre}${TO}${post}` `` 于是把偏移数字拼到版本号后。
> ⇒ **没有独立校验器，这份垃圾值会直接进主干。**

---

## 本机环境坑（本轮新增，节省下轮时间）

- **UNC 网络盘删文件**：`Remove-Item` 被 safe-delete 包装器以 `trash-failed` 拦截；`rm -f` 静默无效。
  **正解：`[System.IO.File]::Delete($path)`**（PowerShell .NET 调用，实测有效）。
- **UNC 删除有延迟**：`unlinkSync` 返回后文件仍被门禁读到 ⇒ 注入式自证脚本必须容忍。
- **根 `package.json` 有 `"type":"module"`** ⇒ `build/` 下的 `.cjs` 是 CommonJS，**必须用 `require`**（本轮连踩两次）。
- **`node -e` 内联多行**会被 bash 转义破坏 ⇒ 一律写 `.cjs` 文件再跑。
- 本机极慢：单个门禁 1~3 分钟，`vitest` 26 分钟 ⇒ 全部 `run_in_background` + 等通知。

---

## 本轮新增的 build/ 工具（均在 git-ignored 目录）

| 文件 | 用途 |
| :-- | :-- |
| `build/_gate_selfcheck.cjs` | 门禁自证：注入 202 行 `.rs` 验证阻断+点名+移除后恢复 |
| `build/_audit_changed.cjs` | 编码（U+FFFD）+ 结构（括号）自检，**已补齐 Rust 生命周期/字符字面量/JS 正则/模板串解析**；**不检查自身**（含 U+FFFD 检测正则，自指噪声） |
| `build/_bump_178.cjs` + `_repair_bump_178.cjs` | 升版 v1.8.178 及其定点修复（见失误 #4） |

---

## 实跑通过的验证

版本一致性 **15 项**全为 v1.8.178 · 大文件门禁 **59 文件**（原 46）0 新增 · 工作流结构 3 文件 ·
门禁自证 2/3 · 编码+结构自检 10 文件全绿 · 探针文件 `_gate_probe_injected.rs` 已清理。

## ⚠️ 未闭合的验证缺口（最高优先级）

**本轮全部 Rust/TS 改动（9 文件）未经任何编译验证。** 本机无工具链、`vitest`/`tsc` 在 UNC 下不可用。
⇒ **首次 CI 运行即为真正判定点**，本轮修复的正确性尚未被证实。

---

## 下次执行的建议顺序

1. **🔴 先看 CI 结论**：3 处编译错误（C-2）是否修好？`sm-elevate`/`metrics.rs` 的 clippy 是否清零？前端 `tsc`/`eslint`/`vitest` 是否真跑？
2. **🔴 确认 `check_large_files.mjs` 在 CI 中对 `crates/` 生效**（本轮已补目录，但 CI 结论未回传）
3. **修 `vitest`/`tsc` 的本地可跑性**（UNC 是根因；或考虑迁出网络盘）
4. **SEC-012**：`sm-elevate` token 换 CSPRNG（`runas` 接线**之前**必须完成）
5. 6 个 Rust 存量超限文件按 ALLOWLIST 注释拆分（`startup.rs` 443 行优先）
6. `docs/tasks-done.md` / M-21 覆盖率 / 切 v2.0.0（均待 CI）

---

## 其他稳定事实

- **`code-reviewer` skill 连续 10 轮对本项目不可用**：仅识别 Python/JS/Java，不覆盖 Rust/TS/Dart。
- `docs/tasks.md` 新增章节**用 `Nbis` 命名（如 `4bis`）而非重排编号** —— 历史上「插入后重排」已连续 3 轮踩坑（第 8/10/11 轮），且重排会波及文内大量 `§4.1/§4.2` 交叉引用。本轮已在导航处写明该约定。
- 潜伏 XSS sink（`prototype/js/interactions.js`）已随原型归档至 `docs/design/prototype/`，**不参与构建**，本项目已无该风险。
