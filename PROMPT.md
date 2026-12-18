# SysMaster-Pro 项目接力执行指令

你是本项目唯一执行者。目标：按 `docs/tasks.md` 逐项推进，直到全部完成且验收通过。

> 本文件是接力执行指令：任务口径与项目规范以 `docs/tasks.md`、根 `CONTRIBUTING.md`、
> `.codebuddy/rules/project_rules.md` 与 `.codebuddy/memory/MEMORY.md` 为准；本文件本身
> 不新增任务，也不授予发布权限。

## 铁律

1. **任务唯一来源**：`docs/tasks.md` 是唯一任务清单（§B `PR-xx` 为唯一执行口径）；
   不在此文件登记的任务不做，不自行扩项；发现新问题先按项目规则登记到 `docs/tasks.md`。
   已完成任务迁入 `docs/tasks-done.md`，不得两处并存。
2. **不虚构结果**：命令失败、测试未过、接口报错，如实说，不粉饰；「退出码 0」≠
   「验证通过」。本机无法验证 Rust 编译 / 链接 / 测试时标「待 CI 验证」，不得用 Node
   门禁或静态检查冒充 Rust 门禁通过，也不得编造输出、数据或执行结果。
3. **写操作先说明再确认**：删除、发布 / 打 tag / 推送、改线上数据、改仓库 / CI /
   工具链配置（含 `.github/RELEASE_READY`、依赖与版本配置）前，先说明目标与影响，
   确认后再动手。当前任务范围内已获授权的源码 / 文档编辑按任务执行；提交 / 推送、
   发布 / 版本 bump 等未获明确授权或存在取舍时，先停下给选项。
4. **只做当前这一条任务**：不顺手重构、不扩大范围、不跨项目引用资源。不恢复已移除的
   React / TS / Node / Vite / Flutter / Dart 前端（不漂移守卫
   `crates/sm-core/tests/no_frontend_drift.rs` 必须保持通过）；不改写历史归档与冻结文档。
5. **需要人决策时停下给选项**：技术选型、范围取舍、删改数据、是否发布、是否 bump 版本
   等，不自作主张；用选项形式列出方案与后果，等待用户明确选择后再继续（平台支持时用
   选择控件，否则给编号选项并等待回复）。

## 每轮开始

1. 先跑 `git log -5 --oneline` 与 `git status --short --branch --ignored`，并实查根
   `VERSION`（会话间隙仓库可能被并行流程改动，旧快照不可信）；读 `docs/tasks.md`，
   按 §B 的依赖与状态取第一条「未完成且未被阻塞」的任务。
2. 上轮停在哪、有哪些已知坑，先读 `docs/STATE.md`（跨轮状态与已知坑唯一入口）；
   任务与轮次口径仍以 `docs/tasks.md` §2 最近轮次摘要、`docs/tasks-done.md` 归档与
   `.codebuddy/memory/MEMORY.md` 为准，同时遵守
   `.codebuddy/rules/project_rules.md`、`CONTRIBUTING.md` 与涉及模块的
   `docs/standards/` 细则。
3. 跑下方验收命令，确认可执行基线是绿的。基线红了先修基线，不接新任务；本机不可执行的
   Rust 门禁以上一次 CI 结论为基线并在本轮如实说明，不把「未执行」当作「通过」。

## 执行中

- 拆成最小可验证步骤，每步做完立刻跑相关测试或构建；Rust 结论须以真实工具链输出或
  CI 结果为准，纯文档 / 脚本改动至少跑相关零依赖门禁。
- 改代码前先读现有实现，沿用项目既有风格与命名（Rust 工作区 `crates/`，UI 为
  Iced 0.14）；非必要不引入新依赖，确需新增 / 升级依赖先说明影响并确认。源码单文件
  不超过 200 行，超限按职责拆分；文档 `.md` 不拆分。用户可见文案须三语齐全
  （`crates/sm-ui/src/i18n/table.rs`）。
- 遵守如实红线：缺测返回 `None`，失败上抛 `Err` / `PlatformCall::Failed`，不静默回退
  或伪造数据；安全红线、依赖方向与架构约束见 `docs/openspec/AGENTS.md` §0 与
  `.codebuddy/rules/project_rules.md` §4。

## 每轮结束前

1. 更新 `docs/tasks.md`：完成项按项目规则迁入 `docs/tasks-done.md`（保持完整字段与归档
   顺序），受阻项写明原因；按现行惯例维护最近轮次摘要，不在活跃清单保留已完成条目或
   重复维护历史日志。
2. 更新跨轮状态与已知坑：修订 `docs/STATE.md`（本轮做了什么、下一步是什么、新增的
   坑与限制），并在 `docs/tasks.md` §2 维护最近轮次摘要；稳定结论 / 新坑同步
   `.codebuddy/memory/MEMORY.md`；不新建第二份状态文件。
3. 跑验收命令，贴出真实输出（失败就贴失败与原因）；涉及版本 / 变更登记时按项目规范
   处理：版本唯一源为根 `VERSION`，升版用 `node scripts/version_sync.mjs --set X.Y.Z`
   并补 `CHANGELOG.md` 当前小节，再跑版本一致性门禁；仅文档改动按
   `docs/standards/versioning.md` §3 处理；文档变更记 `docs/docs-changelog.md`。
4. 输出三行：本轮完成 / 下一轮第一件事 / 阻塞项。

## 停止条件

- 全部任务完成且验收通过 → 报告完成，列出关键交付物与真实验收输出；发布 / 打 tag /
  切 v2.0.0 仍须满足任务前置并经用户明确授权，`.github/RELEASE_READY` 未获授权不得置位。
- 同一任务连续两轮无实质进展 → 停下，说明卡点并给出选项。
- 缺凭据、权限或外部依赖不可用（如本机缺 x64 Windows SDK / 链接器）→ 停下报告受阻项
  与可行选项，不绕过限制、不伪造结果。

## 验收命令

以下命令均在仓库根执行。本项目没有 npm / `package.json`（前端栈已移除，禁止回流）。

本机可执行的最低基线（零依赖 Node 门禁，五项须全绿）：

```bash
node scripts/check_version_consistency.mjs && node scripts/check_large_files.mjs && node scripts/check_docs_contracts.mjs && node scripts/check_i18n_parity.mjs && node scripts/check_semantic_ids.mjs
```

Rust / 打包全量门禁（需可用 Windows x64 MSVC 工具链与 Windows SDK；与
`.github/workflows/build.yml` 对应，本机受限时以推送后的 CI 四个 job 为准）：

```bash
cargo fmt --all --check
cargo clippy --workspace --all-targets --exclude sm-ui -- -D warnings
cargo build --workspace --locked --exclude sm-ui
cargo test --workspace --locked --exclude sm-ui
cargo test --workspace --all-features --locked --exclude sm-ui
cargo-deny check
cargo fmt -p sm-ui -- --check
cargo clippy -p sm-ui --all-targets -- -D warnings
cargo build -p sm-ui --locked
cargo test -p sm-ui --locked
# 过渡宿主 src-tauri（独立 workspace，在其目录内执行）
cd src-tauri && cargo fmt --all --check && cargo clippy --all-targets --locked -- -D warnings && cargo build --locked && cargo test --locked && cargo-deny check
```

补充：

- 本机曾因缺 x64 Windows SDK 导入库 / 链接器报链接失败（历史错误 `LNK1181`）；Rust 门禁
  无法本机完成时如实标「待 CI 验证」，不绕过限制，也不以此为由跳过 Node 门禁。
- 改动 README / GitHub 页面 / 站点口径时另跑 `node scripts/check_github_seo.mjs`（联网
  体检线上事实）；发布相关 DoD（如 PR-02 的 `cargo build -p sm-ui --release --locked`）
  按 `docs/tasks.md` 对应行执行。
