# SysMaster-Pro 代码审查流程（Code Review Process）

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../tasks.md) M-24）前仍有效；行为契约（openspec spec + 验证清单）不变，v2.0 切换后本规范按 Rust 工序收口（cargo clippy/fmt/test + tsc + vitest）。

> 版本：v1.0 · 与 [`standard.md`](standard.md) 配套。
> 目标：把「代码质量参差」转为可预期、可度量、可回溯的常态化机制。

---

## 1. 角色与职责

| 角色 | 谁 | 职责 |
|------|----|------|
| **作者 (Author)** | PR 提交者 | 自查、写清动机、对 🔴 全改、积极回应评审意见 |
| **评审者 (Reviewer)** | ≥1 名成员 | 按 `standard.md` 给出 🔴🟡💭 意见；关注正确性/安全/可维护性 |
| **批准者 (Approver)** | 维护者/负责人 | 最终批准合并；对安全与架构把关 |
| **CI 机器人** | GitHub Actions | 跑 `flutter analyze` + `flutter test` +（后续）覆盖率 |

> 安全相关变更（涉及 SEC-001~010、命令执行、权限、密钥）**必须**有一名熟悉安全规范的评审者通过。

---

## 2. 触发时机

- 所有进入 `main` 的 PR（已在 `build.yml` 配置 `pull_request: branches: [main]`）。
- `develop` 合入 `main`、发布前 release 分支也需走评审。
- 仅文档（`docs/**`）且无代码改动可走轻量评审（仍建议 1 人过目）。

---

## 3. 评审流程（5 步）

1. **作者自查**：对照 [`checklist.md`](checklist.md) 与 PR 模板自查清单，确认 `flutter analyze` 本地零 error、已加/改测试、无 `print`、版本号同步。
2. **提交 PR**：用 `.github/PULL_REQUEST_TEMPLATE.md`，勾选变更类型，填动机与测试说明，关联 Issue（`Closes #`）。
3. **CI 门禁**：`build.yml` 自动跑 analyze + test + Windows 构建。**任一失败，PR 不可合并**。
4. **人工评审**：评审者按 `standard.md` 逐条给 🔴🟡💭；至少 1 个 **Approval**（安全变更需安全评审者 Approval）。
5. **迭代与合并**：作者处理 🔴（必须）与 🟡（应改，可协商）；resolved 后由批准者 Squash Merge，同步 `CHANGELOG.md`。

> 单 PR 建议 ≤ 400 行有效改动；超过请拆分，保证评审深度。

---

## 4. CI 门禁（现状与增强）

当前 `build.yml` 已包含：

```yaml
- flutter pub get
- flutter analyze     # 现因缺 analysis_options.yaml 近乎空跑 → 启用根配置后成为硬门槛
- flutter test        # 现仅 2 个测试，覆盖极低
- flutter build windows --release
```

**增强路线（建议，分里程碑）**：

| 阶段 | 动作 | 门禁 |
|------|------|------|
| M1（本周） | 落地根 `analysis_options.yaml`（strict + 关键规则 error） | `flutter analyze` 零 error（先修存量或 `// ignore` 标注） |
| M2（本迭代） | 新代码强制单测；引入 `test_cov`/lcov 收集 | 新增代码行覆盖 ≥ 70% |
| M3（下迭代） | 核心逻辑（providers/modules/services）覆盖 ≥ 80% | 核心模块覆盖门禁 |
| M4 | 安全扫描（依赖审计 `flutter pub outdated` / `pubspec` 锁文件） | 高危依赖阻断 |

> 沙箱环境无法联网，CI 配置需由团队在本地/云端验证；本仓库 `build.yml` 已具备运行条件。
> **v2.0 切换后**（tasks.md M-22）：CI 门禁改为 `cargo clippy/fmt/test` + `tsc` + `vitest` + `cargo deny`；届时 Rust 变更须额外核对——clippy 警告清零、`unsafe` 块带 `// SAFETY:` 注释、Tauri command 参数已校验、PowerShell 拼接已替换为原生调用。

---

## 5. 合并规则

- ✅ 至少 **1 个 Approval**（安全/架构变更需指定评审者 Approval）。
- ✅ CI 全绿（analyze + test + build）。
- ✅ 所有 🔴 已 resolved；🟡 已处理或登记为 follow-up issue。
- ✅ `CHANGELOG.md`、版本号（`pubspec.yaml`/`README.md`/展示位）同步。
- ⛔ 禁止 Self-approve 合并（作者不得批准自己的 PR）。
- ⛔ 禁止强制推送 `main`、禁止 `--no-verify` 跳过钩子。

---

## 6. 意见分歧处理

- 评审者与作者分歧：先在 PR 评论中引用 `standard.md` 具体条款讨论。
- 仍无法一致：请 **批准者** 仲裁；仲裁结论记入 PR，必要时反哺 `standard.md` 修订。
- 属规范本身模糊：开 issue 修订标准，标准更新后回填到对应 PR。

---

## 7. 评审质量闭环

- **月度抽检**：批准者每月随机抽 3–5 个已合并 PR，复核评审是否覆盖标准要点（尤其安全与依赖注入）。
- **标准演进**：每季度或遇新技术栈（如迁移 Riverpod/BLoC）时修订 `standard.md`，升版本号并记录变更。
- **存量清理**：M1 开启 strict 后产生的 analyze 存量告警，登记为 tech-debt issue 分批消化，逐步把 warning 规则升级为 error（见 `analysis_options.yaml` 注释）。
- **度量**：跟踪「平均评审轮次」「🔴 密度」「覆盖率趋势」，作为质量健康度指标。

---

## 8. 落地路线图（建议排期）

| 里程碑 | 交付物 | 出口准则 |
|--------|--------|----------|
| M1 | `analysis_options.yaml`（已交付）+ 存量告警基线 | analyze 零 error 或已标注 |
| M1 | `standard.md` / `process.md` / `checklist.md` / PR 模板（已交付） | 团队评审通过 |
| M2 | 补关键路径单测（校验器/命令/provider） | 新代码覆盖 ≥ 70% |
| M3 | 核心逻辑覆盖 ≥ 80%；DI 改造试点（1 个 provider 注入化） | 门禁生效 |
| M4 | 依赖审计 + 安全扫描接入 CI | 高危阻断 |

> 本流程与 [`../CONTRIBUTING.md`](../CONTRIBUTING.md) 的命名/提交/分支规范、[`../openspec/README.md`](../openspec/README.md) 的需求对齐共同构成质量体系。
