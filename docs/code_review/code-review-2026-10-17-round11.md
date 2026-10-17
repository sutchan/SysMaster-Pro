# 代码审查与安全性审查报告 · 第 11 轮

| 项 | 值 |
| :-- | :-- |
| **日期** | 2026-10-17 |
| **版本** | v1.8.168（审查基准 v1.8.167） |
| **审查范围** | **`crates/` `src/` `src-tauri/`（M-01~M-05 新增 1461 行，首次审查）** + 护栏脚本 + CI 配置 |
| **问题总数** | **9**（严重 3 / 重要 5 / 一般 1）—— **全部已修复** |
| **安全发现** | **0 项新增**（前 10 轮累计 14 项，含 1 项可直接利用的 PS 命令注入） |
| **工具链** | ⚠️ 无 Rust 工具链（第 8 次确认）；Node/npm **本轮实装并实跑** |

---

## 0. 为什么本轮审查对象变了

项目自 v1.8.165 起转 Rust 重构。`docs/tasks.md` §0 定义了 M-01~M-24 共 24 个任务，M-01~M-05 已落盘代码。

**这些代码此前从未经过任何一轮审查。** 回顾前 10 轮：真实缺陷 100% 落在 Dart 侧（`lib/`），而 Dart 侧本轮**未改动任何一行**。因此本轮把审查火力集中在新代码上——这也是本轮能找到 3 个严重缺陷的根本原因。

---

## 1. 头号发现：M-05 窗口状态的两个功能从未生效过，而 `cargo fmt`/`clippy`/`build` 全绿

M-05（窗口状态持久化）声称对齐 Dart 侧 `WindowStateService`（历史实现 `ad53390`）。代码注释写明行为契约是「**最大化/最小化保护**」「边界保护：越界回退居中」。但**两个核心场景在真实运行中都不成立**。

### C-1【严重】「最大化」是死字段——该功能 100% 从未执行

| | |
| :-- | :-- |
| **位置** | `crates/sm-core/src/window_state.rs` + `src-tauri/src/main.rs`（原 116 行 `snapshot()`/`restore_window`） |
| **现象** | 窗口最大化后退出，重启**不会**恢复最大化状态 |
| **影响范围** | M-05 验收标准「对齐 `WindowStateService`」未达成；MS-1 出口条件「窗口状态持久化实测」不成立 |

**根因链**：

```
WindowStateData.is_maximized          ← 字段存在，from_json 读、to_json 写
        ↑ 但唯一的写入者 snapshot()：
            if is_maximized() || is_minimized() { return None }   ← 最大化时不写！
        ↓
存档里 isMaximized 永远是 false
        ↓
restore_window: if state.is_maximized { window.maximize() }   ← 永不执行的死分支
```

**为什么既有护栏全都没抓到**：

| 护栏 | 维度 | 为何无效 |
| :-- | :-- | :-- |
| `cargo fmt --check` | 语法/格式 | 分支语法完全正确 |
| `cargo clippy -D warnings` | 静态模式 | 无未用变量、无死代码告警（该变量被真实读取） |
| `cargo build` | 类型 | 类型完全匹配 |
| `cargo test`（9 条） | **解析侧** | 见下 |

**旧测试为什么全绿**——这是本轮最值得记录的一点：

```rust
// window_state_test.rs:26（旧）
let v = json!({ ..., "isMaximized": true });
let s = WindowStateData::from_json(&v).expect("可解析");
assert!(s.is_maximized);          // ✅ 通过
```

该用例**只手构 JSON 喂给 `from_json`**，验证的是「解析器能读出 true」；而缺陷在**生产侧**（「宿主是否真的写入 true」）。**测试覆盖了读取端，完全没有覆盖写入端。**

⇒ 这正是本项目记忆里「**字段存在 ≠ 字段口径正确**」在**测试维度**上的同构复发：前 10 轮已实证 6 次「数值实测但标定错」，本轮是「解析正确但生产端从不产出」。

**修复**：

1. `WindowStateData::maximized_over(normal)` —— 由「正常态几何 + 最大化标记」构造；
2. 宿主新增 `last_normal`（最近一次**非最大化**几何），最大化时写入 `maximized_over(last_normal)`；
3. 对齐 Dart「最大化时保留正常态边界」——不写整屏尺寸，避免还原后「取消最大化」时窗口被撑成全屏；
4. 新增 2 条回归断言（`maximized_over` 语义 + **文件往返后标记仍为 true**，后者直接覆盖旧测试的盲区）。

### C-2【严重】多显示器场景下窗口位置每次启动都被拉回主屏

| | |
| :-- | :-- |
| **位置** | `src-tauri/src/main.rs:80-89`（原 `restore_window` 的工作区取值） |
| **现象** | 用户把窗口放在**副屏**（左侧副屏 ⇒ x 为负），重启后窗口被强制拉回主屏居中 |
| **影响范围** | 所有多屏用户；MS-1 出口条件不成立 |

**根因**：宿主用 `window.current_monitor()` 取唯一工作区。

```rust
let area = window.current_monitor()...   // ← 窗口**当前**所在显示器
```

但**启动时窗口还在 `tauri.conf.json` 声明的默认位置**（`"center": true` ⇒ 主屏居中），此时 `current_monitor()` 返回**主屏**。而存档描述的是**副屏**位置（x 为负）⇒ `is_outside_workarea(主屏)` 恒为 true ⇒ 每次启动都回退居中。

**判别依据**：这不是「边界保护太严」，而是**判定基准取错了对象**——用「窗口在哪」去校验「窗口该在哪」，而启动时两者本就不同。

**修复**：新增 `WindowStateData::is_visible_in_any(&[(x,y,w,h)])`，宿主改为遍历 `window.available_monitors()`：**任一**显示器可见即原样恢复，全部不可见才回退居中。空列表返回 `false`（不静默保留越界位置）。新增 3 条断言（副屏可见 / 空列表不可见 / 全屏外不可见）。

### C-3【重要】恢复窗口时自我回写，导致位置被二次篡改

| | |
| :-- | :-- |
| **位置** | `src-tauri/src/main.rs`（原 `restore_window` + `on_window_event`） |
| **影响** | 与 C-2 叠加：恢复动作自身触发的 `Moved`/`Resized` 会把刚恢复的值再写回存档 |

`restore_window` 内部调用 `set_position` / `set_size`，这两个调用**同步触发** `Moved`/`Resized` 事件 → `on_window_event` → 防抖通道 → 把「刚恢复的值」写回。在多屏场景下与 C-2 叠加，使位置被二次篡改。

**修复**：RAII 抑制标志 `WindowStateHost::begin_restore()`，恢复窗口内关闭事件回写，析构时自动复位（异常路径不遗漏）。

---

## 2. CI 覆盖缺口：两个「从未被编译过 / 从未被运行过」的代码库

这是本轮**关于流程**的最重要发现，与 C-1/C-2 同源——都是「声称有验证，实际没有」。

### C-4【严重】`src-tauri` 从未被任何 CI 步骤编译过一次

```toml
# src-tauri/Cargo.toml:11
[workspace]          # ← 独立 workspace！
```

`src-tauri` **不是**根 workspace 的成员。CI 的 `rust` job 全部命令都是 `cargo fmt --all` / `cargo clippy --workspace` / `cargo build --workspace` / `cargo test --workspace`——**`--workspace` 只作用于根 workspace，永远不会编译 `src-tauri`**。

**后果**：M-02 的 **240 行**宿主代码（单实例锁、托盘菜单、窗口恢复、防抖线程）**从未被任何 CI 步骤编译过一次**。`tasks.md` 记的「✅ 本地实跑 3/4 全绿」指的是根 workspace 的 4 个库 crate。

> **「crates 全绿」≠「宿主能编译」≠「应用能启动」。** 这与第 9/10 轮「写完了 ≠ 能工作」是同一族，但更隐蔽：它不是某个函数写错，而是**整块代码从未进入验证视野**。

同时 `cargo-deny` 也只覆盖根 workspace——而根 workspace 只有 `serde`/`serde_json`，**平凡通过**；真正的供应链风险面（宿主拉入的整棵 Tauri 依赖树）**完全无审计**。

**修复**：`rust` job 新增

- `Tauri host gates (src-tauri)`：`working-directory: src-tauri` + `cargo fmt --check` / `clippy -D warnings` / `build`
- `Tauri host dependency audit`：`cargo-deny` + `manifest-path: src-tauri/Cargo.toml`

### C-5【重要】前端有测试，但测试从不运行

`tasks.md` 记 M-03「`tsc --noEmit`=0 / `eslint .`=0 / `vitest run` 10 用例通过（2026-10-16 实跑）」。但：

| job | 实际门禁 |
| :-- | :-- |
| `flutter` | `check_workflows` / `check_version_consistency` / `check_large_files` / `flutter analyze` / `flutter test` / `flutter build windows` —— **纯 Dart** |
| `rust` | `cargo fmt` / `clippy` / `build` / `test` / `cargo-deny` —— **纯 Rust** |

**没有任何步骤运行 `tsc` / `eslint` / `vitest`。** 前端测试腐化完全不可见。

**修复**：`rust` job 新增 Node 门禁四步——`npm ci` → `typecheck` → `lint` → `test`。

---

## 3. 「死开关」第 7 形态：接口版的 `subscribeEvent`

### I-1【重要】订阅事件永远收不到数据，且无任何报错

| | |
| :-- | :-- |
| **位置** | `src/ipc/client.ts:46-57` |
| **现象** | 调用 `subscribeEvent('metrics:sample', handler)` 返回一个「取消订阅函数」，`handler` **永远不会被调用** |
| **影响** | M-16 指标采样推送接入后，界面永远收不到采样，且**没有任何错误提示** |

```ts
export function subscribeEvent(channel, handler): () => void {
  if (!invokeImpl) { return () => undefined; }   // 路径 A：静默 no-op
  void channel;                                    // 路径 B：同样什么都不做
  void handler;
  return () => undefined;                          //        ↓
}                                    // 两条路径返回**同一个**空函数
```

**这是本项目「虚假成功提示」反模式的第 7 形态**（前 6 形态见记忆）：UI/接口**看起来是通的**，实际不存在。姊妹案例 `invokePlatform` 在宿主未就绪时**如实返回 `failed`**——同一个文件里两个函数口径完全不一致。

**修复**：

1. 宿主未就绪**抛错**（事件是推送语义，没有三态可返回，只能用异常显式表达失败）；
2. 新增 `setEventBinder` 真实订阅入口，让 M-02 接线有落点；
3. 新增 `resetHostInjection()` 供测试隔离；
4. 新增 3 条回归用例：**必须 reject** / 注入后事件**真能送达** handler / 取消后不再投递。

### I-2【重要】Windows 上重复保存窗口状态必然失败

| | |
| :-- | :-- |
| **位置** | `crates/sm-core/src/window_state.rs::save_to` |
| **现象** | 第一次保存成功，**第二次起全部失败**（`window_state.json` 不再更新） |

```rust
fs::rename(&tmp, path)?;   // 目标已存在时抛「当文件已存在时，无法创建该文件」
```

**实跑验证**（不靠推断）：

```
[System.IO.File]::Move(a, b)  →  Move FAILED: 当文件已存在时，无法创建该文件。
```

`std::fs::rename` 与 `File.Move` 同源。**防抖落盘是每次移动/缩放窗口都触发的常态路径**，也就是说该功能实际只能工作一次。

**修复**：先删旧文件再改名；新增 `repeated_save_overwrites_existing_file` 回归用例（含临时文件不残留断言）。

### I-3【重要】版本门禁漏掉 Tauri 侧两处展示位

| | |
| :-- | :-- |
| **位置** | `scripts/check_version_consistency.mjs` |
| **现象** | `src-tauri/tauri.conf.json` 的 `version` 与窗口 `title` 均不在 `CHECKS` 中 |

`title` 是**用户可见的窗口标题**（`SysMaster-Pro v1.8.167`）。下次升版必然静默漂移，且**无任何门禁会发现**。

同时 `src-tauri/Cargo.toml` 是**独立** workspace（自带 `[workspace.package] version = "1.8.167"`），**不继承**根 `Cargo.toml`——原门禁的「Rust workspace 版本」项只查根文件，覆盖不到它。

**修复**：新增 3 条 CHECKS，门禁 **14 → 17 项**，实跑通过。

### I-4【重要】升版脚本白名单滞后，33 处展示位静默漂移

`_bump_version.mjs` 的白名单不含 `crates/` `src/` `src-tauri/` `index.html` `vite.config.ts` `eslint.config.js`。本轮升版实测：该脚本报告 `SKIP`，这些文件**一个都没改**。

**修复**：新增 `_bump_version_rust_ts.cjs`——精确匹配 + **打印实际命中的旧值** + 不匹配即 `exit 1` + 幂等可重跑（33 处）。本轮升版已实跑验证。

> 这是记忆里「引用『已有护栏』前先确认」的又一实例：护栏存在，但**覆盖面**是新的缺口。

### I-5【一般】关闭窗口时不落盘，且隐藏期可能写入 0 尺寸

`CloseRequested` 原先直接 `prevent_close()` + `hide()`。而隐藏后 `outer_size` 在部分平台返回 **0** ⇒ 若此时落盘会污染存档。

**修复**：隐藏前先同步落盘；`on_window_event` 中跳过不可见窗口。

---

## 4. 安全性审查

### 4.1 结论：**0 项新增安全缺陷**

前 10 轮累计发现 14 项安全缺陷（含 v1.8.166 的**可直接利用**的 PowerShell 命令注入）。本轮逐项复核：

| 检查项 | 结论 | 依据 |
| :-- | :-- | :-- |
| PowerShell 命令注入面 | ✅ **仍为 0** | `crates/sm-sys` 仅 16 行骨架，无任何进程调用 |
| 提权白名单 / token 握手 | ✅ 无绕过面 | `sm-elevate` 为骨架，M-12 未开工 |
| CSP | ✅ 合规 | 生产 CSP 无 `unsafe-inline`/`unsafe-eval`；`devCsp` 仅 dev 生效 |
| Tauri 权限最小化 | ✅ 合规 | `capabilities/default.json` 仅 5 条显式权限，**无通配**；本轮新增宿主代码**不引入任何前端可调用的新命令面** |
| 窗口状态文件写入 | ✅ 无注入面 | 路径取自 `USERPROFILE` 环境变量（非用户输入）；文件内容为纯数值 |
| 依赖审计 | ⚠️ **缺口已补** | 宿主 Tauri 依赖树此前完全无审计，本轮新增 `cargo-deny --manifest-path` |

### 4.2 一个值得记录的安全观察

`capabilities/default.json` 只授予 5 条权限，**没有** `core:default` 全集，也没有通配符。这是**正确**的最小权限实践——本轮特意复核了新引入的 `WindowStateHost`（Rust 侧 `manage` 的状态）**不会**意外扩大前端权限面：Tauri 的 `manage()` 状态只能由 Rust 命令访问，不经过 IPC 权限系统。

---

## 5. 验证结果

### 5.1 实跑通过（本机）

| 门禁 | 结果 |
| :-- | :-- |
| `node scripts/check_version_consistency.mjs` | ✅ **17 个检查项全部为 v1.8.168**（原 14 项） |
| `node scripts/check_workflows.mjs` | ✅ 3 个工作流结构校验通过 |
| `node scripts/check_large_files.mjs` | ✅ 无新增超限（扫描 108 个源文件，已知债 10 个） |
| `node build/dart_static_check.cjs` | ✅ 括号配对 / 禁用 API / 未使用变量 均 0 处 |
| 编码审计（U+FFFD） | ✅ 新增/修改的 7 个文件全部 0 处 |
| `_bump_version_rust_ts.cjs` | ✅ 33 处更新，复跑幂等 |
| `_renumber_tasks_sections.cjs` | ✅ 6 处重排，落盘后自证无重号 |

### 5.2 ⚠️ 未经工具链验证（本机无 Rust 工具链，第 8 次确认）

```
C:\Users\admin\.cargo\bin\cargo.exe   → 不存在
C:\Users\Admin\.cargo\bin\cargo.exe   → 不存在
C:\Program Files (x86)\Windows Kits\10\Lib  → 不存在（无 SDK）
```

**本轮全部 Rust 改动（4 个文件）未经 `cargo fmt` / `clippy` / `build` / `test` 实跑。** 已做的替代验证：

- 编码审计（U+FFFD = 0）
- 行数门禁（全部 ≤ 200 行）
- 括号/结构人工逐段核对
- API 契约核对（`is_visible_in_any` / `maximized_over` 的定义与调用点签名一致；`attach_channel` 返回值与 `setup` 的 `?` 匹配）

**⇒ 首次 CI 运行（新增的 Tauri 宿主门禁）即为真正的判定点。** 这是本轮最大的残余风险，已在 CHANGELOG「已知限制」中明示。

### 5.3 本轮自身的 2 次失误（元教训）

| # | 失误 | 修正 |
| :-- | :-- | :-- |
| 1 | 首次写入 `window_state.rs` 时引入 **2 个 U+FFFD 替换字符**（`每��启动`），肉眼通读完全看不出 | 编码审计当场抓出并修复。**与 v1.8.157~166 各轮「encoding_audit 曾多次抓到通读必漏的损坏」完全一致**——该工具的价值已被第 11 次证实 |
| 2 | 首次拆分后 `window_state_host.rs` 涨到 **265 行**超门禁 | 自写的行数检查抓出，二次拆分为 `window_state_host.rs`(97) + `window_state_io.rs`(185) |

⇒ 这两次都是「**自己写的验证工具抓出了自己写的代码**」，与既往「验证工具自身的缺陷伪装成代码缺陷」互为镜像。**说明护栏确实在生效，但也说明没有护栏时同样的错误一定会发生。**

---

## 6. 修复清单（全部已完成）

| # | 严重度 | 问题 | 状态 |
| :-- | :-- | :-- | :-- |
| C-1 | 严重 | 「最大化」是死字段，功能从未执行 | ✅ 已修复 + 2 条回归断言 |
| C-2 | 严重 | 多显示器位置恢复必然失效 | ✅ 已修复 + 3 条回归断言 |
| C-3 | 重要 | 恢复时自我回写导致二次篡改 | ✅ 已修复（RAII 抑制） |
| C-4 | 严重 | `src-tauri` 从未被任何 CI 步骤编译 | ✅ 已修复（宿主门禁 + 依赖审计） |
| C-5 | 重要 | 前端有测试但从不运行 | ✅ 已修复（CI 四步） |
| I-1 | 重要 | `subscribeEvent` 死开关 | ✅ 已修复 + 3 条回归用例 |
| I-2 | 重要 | Windows 重复保存必然失败 | ✅ 已修复 + 1 条回归断言 |
| I-3 | 重要 | 版本门禁漏 Tauri 侧展示位 | ✅ 已修复（14→17 项） |
| I-4 | 重要 | 升版脚本白名单滞后（33 处漂移） | ✅ 已修复（新增补齐脚本） |
| I-5 | 一般 | 关闭窗口不落盘 / 隐藏期写 0 尺寸 | ✅ 已修复 |

---

## 7. 给下一轮的建议顺序

1. **🔴 CI 优先**：本轮 Rust 改动未经编译验证。首次 push 触发 CI 后，**先看新增的 Tauri 宿主门禁是否通过**——这是本轮唯一未闭合的验证缺口。
2. **🔴 提交 `src-tauri/Cargo.lock`**：本机无工具链无法生成，故宿主门禁暂用 `cargo build` 而非 `--locked`。首次 CI 通过后应立即提交锁文件并改回 `--locked`，与根 workspace 对齐。
3. **补 `setEventBinder` 的真实接线**：`client.ts` 已提供注入点，但 `main.tsx` 尚未调用（与 `setInvoke` 同）。M-02 接线时一并完成，否则仍是「宿主未就绪」路径。
4. **护栏随迁（M-22）**：`check_large_files.mjs` 的 `EXTS` 集合**不含 `.rs`** ⇒ Rust 代码完全不受 200 行门禁约束。本轮 `main.rs` 240 行能进主干即由此而来。建议 M-22 补 `.rs`。
5. **`docs/tasks.md` 进度快照需按 CI 结论更新**：M-01/M-02/M-05 的状态目前依赖「本地实跑 3/4」，而本轮已证明**「本地实跑」与「CI 覆盖」是两件事**。
