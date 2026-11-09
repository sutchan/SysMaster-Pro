# SysMaster-Pro 代码审查流程（Code Review Process · Rust 主线）

**文档版本**: 1.8.208
**更新日期**: 2026-11-08
**作者**: Sut
**对应应用版本**: 1.8.208

> **当前主线：纯 Rust（Iced 0.14 + `crates/` 工作区；`src-tauri` 为过渡宿主，CI 仍构建并交付二进制）**。本文取代 v1.8.x（Flutter/Dart）时代的审查流程。旧版中 `flutter analyze`/`flutter test`/`flutter build windows` 等表述已作废，CI 命令已切换为 `cargo` 门禁（见 `build.yml`）。
>
> 与 [`standard.md`](standard.md) 配套。目标：把「代码质量参差」转为可预期、可度量、可回溯的常态化机制。

---

## 1. 角色与职责

| 角色 | 谁 | 职责 |
|------|----|------|
| **作者 (Author)** | PR 提交者 | 自查、写清动机、对 🔴 全改、积极回应评审意见 |
| **评审者 (Reviewer)** | ≥1 名成员 | 按 `standard.md` 给出 🔴🟡💭 意见；关注正确性/安全/可维护性 |
| **批准者 (Approver)** | 维护者/负责人 | 最终批准合并；对安全与架构把关 |
| **CI 机器人** | GitHub Actions | 跑 `cargo fmt`/`clippy`/`build`/`test`/`cargo-deny`/版本门禁/200 行/不漂移守卫 |

> 安全相关变更（涉及 SEC-001~013、命令执行、权限、密钥、token）**必须**有一名熟悉安全规范的评审者通过。

## 2. 触发时机

- 所有进入 `main` 的 PR（`build.yml` 已配置 `pull_request: branches: [main]`）。
- `develop` 合入 `main`、发布前 release 分支也需走评审。
- 仅文档（`docs/**`）且无代码改动可走轻量评审（仍建议 1 人过目）。

## 3. 评审流程（5 步）

1. **作者自查**：对照 [`checklist.md`](checklist.md) 与 PR 模板自查清单，确认 `cargo clippy --workspace --all-targets --exclude sm-ui -- -D warnings`、`cargo fmt --all --check`、`cargo test --workspace --locked --exclude sm-ui` 本地零错误、已加/改测试、无 `dbg!`/临时 `println!`、版本号同步。
2. **提交 PR**：用 `.github/PULL_REQUEST_TEMPLATE.md`，勾选变更类型，填动机与测试说明，关联 Issue（`Closes #`）。
3. **CI 门禁**：`build.yml` 自动跑 fmt + clippy + build + test + `--all-features` native 测试 + cargo-deny + 版本一致性 + 200 行 + 不漂移守卫。**任一失败，PR 不可合并**。
4. **人工评审**：评审者按 `standard.md` 逐条给 🔴🟡💭；至少 1 个 **Approval**（安全变更需安全评审者 Approval）。
5. **迭代与合并**：作者处理 🔴（必须）与 🟡（应改，可协商）；resolved 后由批准者 Squash Merge，同步 `CHANGELOG.md`。

> 单 PR 建议 ≤ 400 行有效改动；超过请拆分，保证评审深度。

## 4. CI 门禁（现状）

`build.yml` 四个 job（`rust` / `sm-ui` / `windows-app` / `auto-release`；后者仅在 `main` push 且三门禁全绿时执行）：

```yaml
# rust job（根 workspace，排除 sm-ui 重编译）
- cargo fmt --all --check
- cargo clippy --workspace --all-targets --exclude sm-ui -- -D warnings
- cargo build --workspace --locked --exclude sm-ui
- cargo test --workspace --locked --exclude sm-ui
- cargo test --workspace --all-features --locked --exclude sm-ui   # 覆盖 native 测试
- cargo-deny check
- node scripts/check_version_consistency.mjs                      # 10 展示位版本一致
- node scripts/check_large_files.mjs                              # 源文件 >200 行拦截
# Tauri 宿主门禁（src-tauri 独立 workspace）
- (working-directory: src-tauri) cargo fmt/clippy/build/test -- -D warnings
# sm-ui job（Iced 独立重编译）
- cargo fmt -p sm-ui -- --check
- cargo clippy -p sm-ui --all-targets -- -D warnings
- cargo build -p sm-ui --locked
- cargo test -p sm-ui --locked
```

**增强路线（建议，分里程碑）**：

| 阶段 | 动作 | 门禁 |
|------|------|------|
| M1 | `cargo clippy -D warnings` 零告警（存量抑制须带理由） | clippy 零 warning |
| M2 | 新代码强制单测；引入 `cargo llvm-cov` 收集 | 新增代码行覆盖 ≥ 70% |
| M3 | 核心逻辑（`sm-sys`/`sm-app`/`sm-core`）覆盖 ≥ 80% | 核心模块覆盖门禁 |
| M4 | 依赖审计常态化（`cargo-deny` 已接入 CI） | 高危依赖阻断 |

> **切 v2.0.0 后**：CI 门禁维持 `cargo` 体系；`sm-ui` 屏面齐备且 CI 全绿后由 `release.yml` 打 tag 发布（tag 版本须与根 `Cargo.toml` 逐字符一致）。

## 5. 合并规则

- ✅ 至少 **1 个 Approval**（安全/架构变更需指定评审者 Approval）。
- ✅ CI 全绿（fmt + clippy + build + test + 版本门禁 + 200 行 + 不漂移守卫）。
- ✅ 所有 🔴 已 resolved；🟡 已处理或登记为 follow-up issue。
- ✅ `CHANGELOG.md`、版本号（`Cargo.toml`/README/展示位）同步。
- ⛔ 禁止 Self-approve 合并（作者不得批准自己的 PR）。
- ⛔ 禁止强制推送 `main`、禁止 `--no-verify` 跳过钩子。

## 6. 意见分歧处理

- 评审者与作者分歧：先在 PR 评论中引用 `standard.md` 具体条款讨论。
- 仍无法一致：请 **批准者** 仲裁；仲裁结论记入 PR，必要时反哺 `standard.md` 修订。
- 属规范本身模糊：开 issue 修订标准，标准更新后回填到对应 PR。

## 7. 评审质量闭环

- **月度抽检**：批准者每月随机抽 3–5 个已合并 PR，复核评审是否覆盖标准要点（尤其安全与依赖）。
- **标准演进**：每季度或遇新技术栈（如 Iced 大版本升级）时修订 `standard.md`，升版本号并记录变更。
- **存量清理**：clippy 存量告警登记为 tech-debt issue 分批消化，逐步把 warning 规则升级为 error。
- **度量**：跟踪「平均评审轮次」「🔴 密度」「覆盖率趋势」，作为质量健康度指标。

## 8. 落地路线图

| 里程碑 | 交付物 | 出口准则 |
|--------|--------|----------|
| M1 | `standard.md`/`process.md`/`checklist.md`/PR 模板（Rust 对齐） | 团队评审通过 |
| M2 | 补关键路径单测（PID/路径校验/token/采集） | 新代码覆盖 ≥ 70% |
| M3 | 核心逻辑覆盖 ≥ 80% | 门禁生效 |
| M4 | 依赖审计 + 安全扫描常态化 | 高危阻断 |

> 本流程与 [`../../CONTRIBUTING.md`](../../CONTRIBUTING.md) 的命名/提交/分支规范、[`../../docs/openspec/AGENTS.md`](../../docs/openspec/AGENTS.md) 的不漂移约束共同构成质量体系。
