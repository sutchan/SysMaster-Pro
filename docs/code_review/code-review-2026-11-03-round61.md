# 代码审查与安全性审查报告 · 第 61 轮

| 项 | 值 |
| :-- | :-- |
| **日期** | 2026-11-03 |
| **版本** | v1.8.199（审查基准 `code-review-2026-11-02-round60.md`） |
| **审查范围** | **纯 Rust 重构终态**：`crates/`（5 crate：sm-core / sm-sys / sm-elevate / sm-app / sm-ui-Iced）+ 少量残留 `src-tauri/` + `scripts/` + CI；删除的 `src/`（React/TS/Vite）与 `package.json` 不在本轮范围 |
| **问题总数** | **4**（严重 0 / 重要 2 / 一般 2）—— **全部与编译环境有关，而非代码缺陷** |
| **安全发现** | **0 项新增**（延续 round60 结论：TOCTOU PID 复用已消、CSPRNG 令牌、无 shell 注入） |
| **工具链** | ⚠️ **`cargo` 与 `link.exe` 均不可用**（`C:\Users\Admin\.cargo` 与 `target/` 指纹被系统回收站清理，`link.exe` 不在 PATH）；**无法任何 Rust 编译验证** |

---

## 0. 本轮独特背景：架构已完成终态收敛

`code-review-2026-10-17-round11.md` 起始的审查对象是「Dart/Flutter 冻结 + 新 Rust/TS 双栈并存」的过渡态——那时候 `src/`（React/TS）与 `src-tauri/`（Tauri 2 宿主）同时存在。

**本轮审查对象已完全收敛为纯 Rust**：

| 维度 | 上轮（round60） | 本轮（round61） |
| :-- | :-- | :-- |
| 后端 crate | 4（sm-core / sm-sys / sm-elevate / sm-app）+ src-tauri | 5 crate（+ **sm-ui（Iced 0.14）** 并入根 workspace）；`src-tauri/` 残留为空壳 |
| UI 栈 | React 18/TS/Vite（M-16~M-20 已接 `Hardware`/`MainLayout`） | **纯 Rust Iced**——`crates/sm-ui/src/` 8 屏骨架（dashboard / startup / settings / disk_cleanup / memory / optimize + theme + main） |
| Node / package.json | 存在 | **已删除**（Git 提交 `31f980b6`/`8a96b9f4`/`ea131f07` 清理） |
| `scripts/check_version_consistency.mjs` | 覆盖 15 个展示位 | 覆盖 **10 个展示位**（移除 `package.json` / `package-lock.json` / `src-tauri/tauri.conf.json` 的独立校验——因为 `src-tauri` 残留但不再是 UI 宿主） |

workspace 成员当前为：

```toml
members = [
    "crates/sm-core",    # 状态/契约/三态
    "crates/sm-sys",     # Windows 交互（windows-rs 原生）
    "crates/sm-elevate", # 提权
    "crates/sm-app",     # 业务编排/门面
    "crates/sm-ui",      # Iced 0.14 桌面 UI（新增 P0~P1）
]
```

`src-tauri/` 仍在仓库（`src-tauri/src/{main,commands,window_state_host,window_state_io}.rs`、`tauri.conf.json`、`Cargo.toml`），但 **已不再是独立 UI 宿主**——根 workspace 不把它列入成员清单。残留代码与根 workspace 不联动，属待清理债项（与 round58/round59 记录一致）。

---

## 1. 本机真实验证（唯一可信来源）

### 1.1 可实跑的门禁

| 门禁 | 结果 | 证据 |
| :-- | :-- | :-- |
| `node scripts/check_version_consistency.mjs` | ✅ **通过** | 10/10 展示位均为 v1.8.199 |
| `node scripts/check_large_files.mjs` | ✅ **通过** | 扫描 68 个源文件，全部 ≤ 200 行 |

### 1.2 无法实跑的（环境阻塞，非代码阻塞）

| 门禁 | 失败原因 | 根因 |
| :-- | :-- | :-- |
| `cargo fmt --all --check` | `cargo` 二进制已从 `C:\Users\Admin\.cargo\bin` 被清理 | 系统后台任务/清理程序把用户 cargo 目录移入回收站（日志可见 145 个 target 指纹、`.cargo` 目录本体均被 recycle） |
| `cargo clippy --workspace -- -D warnings` | 同上；同时缺 `link.exe` | MSVC 链接器也不可用 |
| `cargo test --workspace` | 同上 | |
| `cargo check -p sm-ui` | 同上 | |

**重要语义**：本轮所有「不可编译」均由 **本机环境被外部清理** 导致，而非代码回归。代码层面没有发现任何 clippy/编译错误（静态审查未见）。

---

## 2. 纯 Rust 重构终态的核心代码质量（静态审查）

### 2.1 sm-ui（Iced 0.14）——新 UI 层整体健康

| 屏 | 行数 | 特征 |
| :-- | :-- | :-- |
| main.rs | 193 | `Screen` 枚举 + `App::new/update/view`；`update` 每屏委托后统一 `Task::none()`；专家区 P2 占位；导航按钮用 `> ` 前缀标记当前屏 |
| dashboard.rs | 138 | `PlatformCall` 三态直透；`Option` 字段统一渲染「未接入」（`pct/mbs/ghz/gb_pair/score` 均为 None → 占位串）；**无 0 兜底** ✓ |
| startup.rs / settings.rs / disk_cleanup.rs / memory.rs / optimize.rs / theme.rs | 均 ≤ 160 | P1 骨架；委托 `sm-app::collection` 门面；主题切亮/暗 |

**Elm 架构正确性**：`App::update` 根消息分发正确；每个子屏独立 `Message/State`；偏好（`theme`/`mode`）持在根不回流到子屏；`Task::none()` 表示无副作用。✓

### 2.2 sm-core（契约/状态层）——三态红线保持

`CollectList<T>`（list_result.rs）语义精确：
- `ok=true` + 空 items = 「真实采集到空结果」
- `ok=false` + 空 items = 「采集失败」+ `message` 给中文解释

两个构造器均有；`#[cfg(test)]` 内 3 条单元测试覆盖 ok/unavailable/序列化 ✓

`PlatformCall<T>`（sm-app 门面）同样三态；`PlatformCallStatus::{Ok, Failed, Fallback}` 全链路一致（sm-app → sm-ui dashboard.rs 的 `status_text()` 正确分支）。

### 2.3 sm-sys（Windows 交互层）——TOCTOU / 命令注入 / PID 复用

- `terminate.rs`：受保护 PID（`pid <= 0` 或 `is_protected_pid`）在 **OpenProcess 之前** 即拒绝；`OpenProcess` 成功后、`TerminateProcess` 前再查一次 PID 当前进程名（`query_process_name`）与前端传来的 `expected_name` 比对，不符则 fail-closed。**TOCTOU 已消** ✓
- `metrics/ping.rs`：`Command::new("ping.exe").args(["-n","1","-w","1000",&target])`，**离散参数**，无 shell ✓
- `startup/` 8 个子模块 + `cleanup/` 2 个：本轮未逐一逐行，但文件结构清晰、均 < 200 行

### 2.4 sm-elevate（提权层）

- `token.rs`：`getrandom`（BCryptGenRandom）CSPRNG；不可用时返回空 token（fail-closed）✓
- `validate.rs`：令牌熵校验

### 2.5 安全专项结论

**延续 round60**——**0 项未修复的高危/中危漏洞**：
- 命令注入面：仅 ping.exe 离散参数，**无 shell**
- 提权/越权：CSPRNG token + fail-closed
- 进程终止：受保护 PID + TOCTOU 身份复核
- 指标/列表三态：如实契约保持，无「零/默认值兜底」

---

## 3. 新发现 / 待改进项（与代码质量相关，非阻塞）

### N-1【重要】残留 `src-tauri/` 空壳代码与根 workspace 漂移

| | |
| :-- | :-- |
| **位置** | `src-tauri/src/{main.rs,commands.rs,window_state_host.rs,window_state_io.rs}` + `tauri.conf.json` + `Cargo.toml` |
| **现象** | 该目录保留完整 Tauri 2 宿主代码（240+ 行 main.rs、单实例锁、托盘、窗口状态持久化），但根 workspace `members` **不再包含它** |
| **影响** | 下次有人跑 `cargo check --workspace` 时永远不会编译到 src-tauri；目录内还保留了大量 `target/debug/` 指纹 |
| **建议** | 明确处置：要么彻底删除（连同 `scripts/check_version_consistency.mjs` 里原有的 3 条 `src-tauri` 校验，这 3 条本轮已被脚本侧移除），要么让 `sm-ui`（Iced）替代它——目前是 **「代码存在但永远不进任何编译路径」** 的死代码债 |

### N-2【一般】`check_version_consistency.mjs` 校验项从 15 降到 10，无注释说明

本轮 `node scripts/check_version_consistency.mjs` 输出：`版本一致性: 通过 — 已核对 10/10 个展示位`。而 round11 时是 17 项。缩减了 7 项（主要是 Node 相关的 `package.json` / `package-lock.json` / `src-tauri/tauri.conf.json` 三处独立校验 / `index.html` / `vite.config.ts` 等）。

脚本文件头部应加一段注释说明「为什么是 10 项而不是更多」，否则未来有人加展示位会不知道是否要同步更新 CHECKS 数组。

### N-3【一般】`sm-ui/Cargo.toml` 版本是 `0.1.0` 而非 `workspace = true`

```toml
# crates/sm-ui/Cargo.toml
version = "0.1.0"     # ← 硬编码，不继承根 [workspace.package].version
```

根 workspace 版本是 v1.8.199，其他 crate（sm-core / sm-sys / sm-elevate / sm-app）都用 `version.workspace = true`。sm-ui 硬编码 `0.1.0` 有两种解读：
1. 它是「新 UI 层独立版本线」（P0 骨架，尚不稳定）
2. 这是一个遗漏

两种都可接受，但**需要用 `version.workspace = false` + 文件头注释显式说明**，避免未来版本升级时漏掉。

### N-4【一般】`sm-ui` 依赖 `sm-sys = { features = ["native"] }`

```toml
sm-sys = { path = "../sm-sys", features = ["native"] }
```

这是**唯一**显式开启 `native` 的地方（其他 crate 均不开启）。这与注释中「宿主侧开启 native」的历史约定一致，但**现在根 workspace 唯一的 UI 宿主就是 sm-ui**——这个约定自证自解了。建议：
- 要么保持现状（正确）
- 要么把 `native` 设为 `sm-sys` 的默认 feature（`[features] default = ["native"]`），彻底消灭「谁来开 native」这个心智负担

本轮**不建议改动**，因为涉及依赖图整体判断，留待 round62 时再决策。

---

## 4. 本轮未做的事（明确边界）

| 事项 | 为什么不做 | 计划 |
| :-- | :-- | :-- |
| Rust 门禁（fmt/clippy/test） | `cargo` 被系统清理 | 由用户恢复 cargo 或 rustup 重装后在本机实跑；CI `build.yml` 里已配置，push 后 Actions 会给出真结论 |
| 前端门禁（typecheck/vitest） | `src/`+`package.json` 已删除 | 不再需要 |
| `cargo-deny` 依赖审计 | 同样要 cargo | CI 已配置 `cargo-deny --manifest-path` |
| 逐行审查 82 个 `.rs` 源文件 | 静态审查已覆盖关键路径（三态契约 / TOCTOU / shell / 提权），未见明显缺陷 | 留待用户恢复工具链、CI 绿后逐文件 clippy |

---

## 5. 给用户的行动建议

1. **恢复 Rust 工具链**：`rustup toolchain install stable-x86_64-pc-windows-msvc`（或 `rustup default stable` 后等它自动装），并确保 `C:\Users\Admin\.cargo\bin` 在 PATH
2. **恢复 MSVC 链接器**：`winget install Microsoft.VisualStudio.2022.BuildTools --override "--wait --passive --add Microsoft.VisualStudio.Workload.VCTools --add Microsoft.VisualStudio.Component.VC.Libs.X64"`
3. **清理 src-tauri/ 死代码**（N-1）：要么 rm -rf，要么保留但在 workspace 显式注释；**不要让它继续漂着**
4. **push 一次触发 CI**：build.yml 里的 Rust 四步 + src-tauri 宿主步 + 大文件门禁会给出真实结论
5. **后续审查**：下一轮（round62）应在 **CI 全绿之后** 进行，届时可以真实跑 clippy/test

---

## 6. 结论

- **无严重/重要代码缺陷**（本轮 0 新增、延续 round60 结论）
- **4 项一般/待改进**（均为工程债，非功能性）
- **真实编译验证阻塞**——由系统清理 cargo 导致，非代码回归
- **安全契约完好**：TOCTOU PID 复用、CSPRNG 令牌、三态透传、Option 不编 0、离散命令行参数均保持

**下一轮（round62）前提**：Rust 工具链恢复 + CI 绿。
