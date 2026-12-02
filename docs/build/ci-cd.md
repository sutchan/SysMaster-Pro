# CI/CD 架构与流水线说明

**文档版本**: 1.8.223
**更新日期**: 2026-12-02
**作者**: Sut
**对应应用版本**: 1.8.223

> **🟢 纯 Rust 主线（已切换，当前版本以根 `Cargo.toml` 为准）**：桌面 UI 为 **纯 Rust（Iced 0.14，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为**过渡宿主**（独立 workspace，CI 仍构建并交付 `sysmaster-tauri.exe`，待 P3 移植进 `sm-ui` 后弃用）；`site/` 仅为纯 HTML 项目介绍页（无 Node 构建步骤）。

## 1. 总览

仓库已完成从 Flutter/Dart + React/TS/Node 到 **纯 Rust（crates 工作区 + Iced `sm-ui`）+ Tauri 2 过渡宿主** 的迁移，CI 不再依赖 Flutter / npm 构建链；**仍执行五个零依赖 Node 门禁脚本**（`scripts/*.mjs`），Node 不参与应用构建：

- **唯一版本权威源**：根 `Cargo.toml` 的 `[workspace.package].version`（具体值以该文件实读为准，正文不写死）。`src-tauri` 为独立 workspace，其 `Cargo.toml` 通过 `version.workspace = true` 继承同一权威版本。
- **版本一致性门禁**：`scripts/check_version_consistency.mjs` 校验 **10 个展示位**（根 `Cargo.toml` / `src-tauri/Cargo.toml` / `README.md` / `CHANGELOG.md` / `docs/design/prototype/{js/app.js,prototype.html,wireframes.html}` / `site/{index.html,app.js}` / `src-tauri/tauri.conf.json`），任一不一致 CI 即失败。
- **大文件门禁**：`scripts/check_large_files.mjs` 扫描 `crates/` + `src-tauri/src/`（`site/` 静态页豁免），源码 `.rs` > 200 行即阻断，强制按职责拆分。
- **不漂移守卫**：`crates/sm-core/tests/no_frontend_drift.rs` 在 `rust` job 内随 `sm-core` 运行，拦截 React/TS/Node/Flutter 前端回流。
- **依赖审计**：`cargo-deny check` 在 `rust` job 与 `release.yml` 各跑一次（根 + `src-tauri` 两个 workspace）。

## 2. 工作流矩阵

| 工作流 | 文件 | 触发 | Runner | 主要动作 | 产物 / 结果 |
|---|---|---|---|---|---|
| **Rust 门禁** | `build.yml` (`rust`) | push `main`、PR → `main` | windows-latest | `cargo fmt --check` → `clippy --workspace --all-targets --exclude sm-ui -D warnings` → `cargo build/test --workspace --locked --exclude sm-ui`（含 `--all-features` 原生测试轮）→ Tauri 宿主门禁（`src-tauri`：`fmt/clippy/build/test --locked` + `cargo-deny`）→ `node scripts/check_version_consistency.mjs` → `node scripts/check_large_files.mjs` | 仅 debug 编译门禁，不交付产物 |
| **sm-ui 门禁** | `build.yml` (`sm-ui`) | 同上 | windows-latest | `cargo fmt -p sm-ui -- --check` → `clippy -p sm-ui --all-targets -D warnings` → `cargo build -p sm-ui --locked` → `cargo test -p sm-ui --locked` | Iced 编译 + 单测（GPU 渲染仅本地，CI 仅编译+单测） |
| **Windows 应用构建** | `build.yml` (`windows-app`) | 同上 | windows-latest | `cd src-tauri && cargo build --release --features custom-protocol --locked` | 上传 `sysmaster-tauri.exe` 为 Actions Artifact（保留 7 天） |
| **自动发布** | `build.yml` (`auto-release`) | 仅 `push main` 且三门禁全绿 | ubuntu-latest | 解析权威版本 → 护栏校验 → 推送 `v<ver>` tag → `gh workflow run release.yml -f tag=<tag>` | 显式 dispatch `release.yml`（tag push 由 `GITHUB_TOKEN` 产生，不会自行触发工作流） |
| **发布** | `release.yml` | tag `v*.*.*` push / 手动 dispatch | windows-latest | 按 tag ref checkout（`git rev-parse HEAD` 定位真实提交）→ 校验 tag≡Cargo.toml 版本 → 轮询同 SHA 的全绿 `Windows Build`（PR-07）→ 校验 CHANGELOG 小节 → 构建 `sysmaster-tauri.exe` → 校验 exe 版本资源（PR-06）→ 打包 zip + SHA256 → 抽取 CHANGELOG → 发布 Release | `SysMaster-Pro-<ver>-windows-x64.zip` + `.sha256` |

> 历史 Flutter 流水线（`flutter analyze/test/build`、`pnpm typecheck`、`cargo tauri build`、`.dart` 重名护栏脚本、`pages.yml`）**已随栈移除**；`site/` 部署经 `cloudbaserc.json` 静态托管，无独立 CI 构建步骤。

## 3. 关键约束（写流水线前必须知道）

1. **Windows-only**：所有与 `windows-rs` 原生采集/编译相关的构建与测试必须在 `windows-latest` 上跑；`ubuntu-latest` 仅用于 `auto-release`（纯 git/版本解析，无 Windows 工具链）。
2. **`--locked` 一致性**：CI 全程 `--locked`；本地开发也建议 `cargo run -p sm-ui --locked`，保证 `Cargo.lock` 解析确定性。根 workspace 排除了 `sm-ui`（iced/wgpu 重编译隔离到专属 job），`src-tauri` 为独立 workspace（自带 `Cargo.lock`）。
3. **版本强校验**：`release.yml` 抽取 tag 版本须与 `Cargo.toml` `[workspace.package].version` 逐一字符相等，否则直接失败；`auto-release` 的 tag 一律取自该权威版本。
4. **发布就绪门（PR-05 / G-2）**：`.github/RELEASE_READY` 首个非注释非空行须精确等于权威版本；默认 `none` ⇒ WIP 版本即使 CHANGELOG 已含本版本小节也不会被自动发布。置位须经 PR 评审。
5. **自动发布护栏（缺一不可发）**：① `RELEASE_READY` 已置位；② `rust`/`sm-ui`/`windows-app` 三门禁全绿且为 `push main`；③ `CHANGELOG.md` 已含 `## [<ver>]` 小节；④ tag 不存在（幂等跳过）；⑤ tag 取自权威版本，与 `release.yml` 天然一致。
6. **无代码签名**：当前 `sysmaster-tauri.exe` 未签名，Windows SmartScreen 会提示，需在 Release 说明中告知用户。
7. **`--features custom-protocol` 必开**：Tauri v2 下裸 `cargo build --release` 不含该 feature，release 二进制会回退加载 devUrl（用户机无 dev server ⇒ 白屏）；开启后走 `frontendDist=../site`（已由 `tauri-build` 嵌入）自包含加载。
8. **`GITHUB_TOKEN` 反递归（第 91 轮修复）**：用 `GITHUB_TOKEN` 推送的 tag **不会**触发 `release.yml` 的 `push.tags`（GitHub 抑制 token 产生的事件）；自动发布必须在推 tag 后显式 `gh workflow run release.yml -f tag=<tag>`（`workflow_dispatch` 是官方例外），job 需 `contents: write` + `actions: write`。若改用 PAT，仍建议保留显式 dispatch 以避免链路依赖隐式触发。
9. **发版三道一致性门（PR-06 / PR-07）**：① tag commit 必须有全绿 `Windows Build`；② `CHANGELOG.md` 含 `## [<ver>]`；③ tag / `Cargo.toml` / exe 版本资源（`ProductVersion` 或 `FileVersion`）三方一致。任一不满足即失败，避免「未经门禁 / 说明缺失 / 版本漂移」的产物被发布。

## 4. 本地开发与验证命令

```bash
# Iced 原生窗口（无需 Node / WebView2）
cargo run -p sm-ui --locked

# 过渡宿主（CI 仍构建交付的二进制；需 WebView2 Runtime）
cd src-tauri && cargo build --release --features custom-protocol --locked

# 对齐 CI 的本地门禁
cargo fmt --all --check
cargo clippy --workspace --all-targets --exclude sm-ui -- -D warnings
cargo test --workspace --locked --exclude sm-ui
cargo test --workspace --all-features --locked --exclude sm-ui   # 原生测试轮
cargo build -p sm-ui --locked
node scripts/check_version_consistency.mjs
node scripts/check_large_files.mjs
node scripts/check_docs_contracts.mjs
node scripts/check_i18n_parity.mjs      # 三语 parity + 代码引用缺键
node scripts/check_semantic_ids.mjs     # 原型/站点 id + screen:<id> + nav 覆盖
```

> 正式发布产物由 `release.yml` 在打 tag 时构建并发布 GitHub Release；日常开发无需本地打包。

## 5. 常见问题排查

| 现象 | 原因 | 处理 |
|---|---|---|
| `cargo build --locked` 报「locked package iced 0.14.0 does not match requirement ^0.13.0」 | 清单 `iced` 版本与 `Cargo.lock` 不一致 | 以 `Cargo.lock` 为准，清单须为 `iced = "0.14"`（v1.8.200 的「回退 0.13」未落到 `Cargo.lock`，已订正） |
| 版本一致性门禁失败 | 10 个展示位中某处版本字面量与 `Cargo.toml` 不符 | 统一 bump 到权威版本后重跑脚本 |
| 大文件门禁失败 | 某 `.rs` 文件 > 200 行 | 按职责拆分（如 `sm-sys/src/cleanup.rs` → `cleanup/junk.rs` + `trim.rs`） |
| release 报「标签与 Cargo.toml 版本不一致」 | 先改版本未打 tag 或反之 | 先 bump 版本并合入 main，再打同名 tag（或经 `auto-release` 自动推送） |
| Windows 应用白屏 | release 二进制漏开 `--features custom-protocol` | 构建命令须含该 feature |
| `sysmaster-tauri.exe` 未找到 | 误用 Flutter 时代产物名 `sysmaster_pro.exe` | 宿主产物名现为 `sysmaster-tauri.exe`（见 `src-tauri/Cargo.toml` `[package].name`） |
