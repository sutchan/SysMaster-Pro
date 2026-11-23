# 代码审查体系（Code Review System · Rust 主线）

**文档版本**: 1.8.216
**更新日期**: 2026-11-21
**作者**: Sut
**对应应用版本**: 1.8.216

> **当前主线：纯 Rust（Iced 0.14 桌面 UI + `crates/` 后端工作区 + windows-rs）**。本文取代 v1.8.x（Flutter/Dart）时代的审查体系说明。旧版中 `lib/**`、`Provider`、`analysis_options.yaml` 等 Flutter/Dart 表述已作废；行为契约（安全基线 / 不漂移守卫 / 反模式）不变，已落到 `sm-sys` / `sm-elevate` 真实模块。

SysMaster-Pro 的代码质量保障机制。把「代码质量参差」转为 **可预期、可度量、可回溯** 的常态化审查。

## 文档地图

| 文件 | 作用 | 受众 |
|------|------|------|
| [`code-review-2026-11-21-round82.md`](code-review-2026-11-21-round82.md) | **最新审查报告**（第 82 轮）：全仓静态审查 + 安全专项，门禁全绿（10/10=v1.8.216、85 文件 0 超限、site/ 0/0/62）；0 严重/一般缺陷新增，0 高危/中危漏洞；HEAD `97cde456` 基线稳定，无运行时改动、安全契约无回归；F-9 `junk.rs::expand_env` 纵深防御缺口仍开放 | 全体 |
| [`code-review-2026-11-20-round81.md`](code-review-2026-11-20-round81.md) | 第 81 轮：全仓静态审查 + 安全专项 + 版本漂移订正；HEAD `97cde456` 版本漂移 v1.8.215→v1.8.216 已订正 | 全体 |
| [`code_review_report.md`](code_review_report.md) | 审查总报告索引 | 全体 |
| [`standard.md`](standard.md) | **审查标准**：按优先级 🔴🟡💭 列出审查要点，锚定本仓库真实约定（crates 分层 / SEC-001~013 / Iced / 不漂移） | 评审者 / 作者 |
| [`process.md`](process.md) | **审查流程**：角色、触发、5 步流程、CI 门禁、合并规则、分歧处理、质量闭环 | 团队 / 负责人 |
| [`checklist.md`](checklist.md) | **速查清单**：单页勾选表，评审前过一遍 | 评审者（打印友好） |
| [`../../.github/PULL_REQUEST_TEMPLATE.md`](../../.github/PULL_REQUEST_TEMPLATE.md) | **PR 模板**：作者自查清单已接入上述标准 | 作者 |
| [`../../.github/workflows/build.yml`](../../.github/workflows/build.yml) | **CI**：`cargo fmt`/`clippy`/`build`/`test`/`--all-features`/cargo-deny/版本门禁/200 行/不漂移守卫 | 机器人 |

> 历次轮次报告（`code-review-2026-*` / `round*`）为历史存档，记录演进；新审查以最新一轮为准，结论见 `code_review_report.md`。

## ⚠️ 审查工具的适用边界（务必先读）

**自动静态分析以 `cargo clippy` / `cargo fmt` / `cargo test` 为准（CI 强制），Rust 代码必须人工评审其安全与行为。**

- `code-reviewer` 类自动脚本主要覆盖 `site/` 的 HTML/JS（零依赖静态介绍页），**不能替代 Rust 安全评审**；`crates/**` 的真实缺陷（命令注入、PID/路径校验、token 构造、`unsafe` 不变式）必须由人工按 `standard.md` 核查。
- clippy 仅覆盖静态 lint；**安全 sink 与业务逻辑正确性需人工**：例如 `Command` 是否真正参数数组化（而非 `.arg(format!(...))` 拼接）、`None` 缺测是否被正确传播、token 是否真随机。

### 🔴 本仓库的头号反模式：静默回退 + 虚假成功 + 缺测伪造

三轮审查累计确认的三类同源缺陷，**新增/修改系统调用与 UI 动作时必须逐条规避**：

| 反模式 | 表现 | 正确做法 | 锚点 |
| :--- | :--- | :--- | :--- |
| **静默回退占位数据** | `catch { return 默认值; }`，UI 无法分辨真实数据与演示数据 | 返回 `Result<T,E>` / `Option<T>`，区分 ok / unavailable / failed | `sm-sys/src/lib.rs` 安全契约 |
| **虚假成功提示** | 文案断言「已成功完成 X」，但代码里没有任何实现 X 的系统调用 | 只陈述真实发生的动作；未接入就明说未接入 | `code-review-*` 各轮报告 |
| **缺测伪造数据** | 指标缺测以 `0` / 占位值填充，UI 显示虚假「正常」 | 缺测返回 `None`，UI 显式标注「无数据」 | `sm-sys/src/lib.rs`：`指标缺测必须返回 None（缺键 ≠ 零）` |

**这三类缺陷不产生任何错误日志，只会让用户基于虚构的系统状态做决策** —— 比崩溃更危险。

## 如何使用

1. **作者**：提交前按 PR 模板自查 → 跑 `cargo clippy --workspace --all-targets --exclude sm-ui -- -D warnings`、`cargo fmt --all --check`、`cargo test --workspace --locked --exclude sm-ui`（另跑 `sm-ui` 独立 job 命令）→ 开 PR。
2. **评审者**：打开 [`checklist.md`](checklist.md) 逐项核对，引用 [`standard.md`](standard.md) 给 🔴🟡💭 意见。
3. **批准者**：确认 🔴 全 resolved、CI 绿、安全评审到位后合并。

## 与既有体系的关系

- [`../../CONTRIBUTING.md`](../../CONTRIBUTING.md)：命名 / 提交 / 分支 / 版本规范（本体系在其上叠加审查门禁）。
- [`../../docs/openspec/AGENTS.md`](../../docs/openspec/AGENTS.md)：不漂移硬约束（桌面 UI 仅 Rust/Iced，禁 React/TS/Node 前端回流）。
- `crates/sm-ui/src/theme.rs` + `crates/sm-sys/src/lib.rs`：主题令牌与「缺测返回 None」安全契约（标准 §2/§6/§7 强制项）。

## 状态

- v1.8.202（2026-11-04）：由 Flutter/Dart 审查体系重写为纯 Rust（Iced）体系；保留反模式与安全基线并映射到 `sm-sys`/`sm-elevate`；CI 命令切换为 `cargo` 门禁。
- v1.8.203~v1.8.207（2026-11-05 ~ 11-08）：随文档治理推进——SEC 覆盖扩至 001~013（`docs/security-regression.md`）、审查体系并入 `docs/ARCHIVE.md` 三层归档模型（L3 冻结层不回刷版本）、历轮报告按日期+轮次命名归档。
- 历史：v1.3（2026-10-07）确立「静默回退 / 虚假成功」三类头号反模式；v1.0（2026-08-25）标准/流程/速查/PR 模板一次性落地（Flutter 时代，已作废）。
- 下一步：M2 补关键路径单测与覆盖率门禁（详见 `process.md` §4/§8）。
