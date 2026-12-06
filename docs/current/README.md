# SysMaster-Pro 现行文档集（L2）

**文档版本**: 1.8.225
**更新日期**: 2026-12-06
**作者**: Sut
**对应应用版本**: 1.8.225

> 本目录是**现行（L2）用户与接口文档集**，内容以当前代码、CI 与权威规范为事实来源。权威链：根 [`CONTRIBUTING.md`](/CONTRIBUTING.md)（SSOT）→ [`docs/ARCHIVE.md`](/docs/ARCHIVE.md)（归档治理）→ [`docs/INDEX.md`](/docs/INDEX.md)（总导航）。历史 Flutter / React 文档为 L3 冻结档案，见 `ARCHIVE.md`，**不得作为现行实现依据**。

## 1. 文档索引

| # | 文档 | 覆盖内容 | 主要事实来源 |
|---|------|----------|--------------|
| 1 | [01-overview.md](01-overview.md) | 项目概述：背景、目标、技术栈、架构设计 | `Cargo.toml`、`crates/*/src/lib.rs`、`docs/standards/architecture-spec.md` |
| 2 | [02-installation.md](02-installation.md) | 安装部署：依赖清单、配置、多环境、验证 | `README.md`、`CONTRIBUTING.md §12`、`.github/workflows/build.yml` |
| 3 | [03-features.md](03-features.md) | 功能模块：10 屏、13 命令、关键逻辑、业务流程图 | `crates/sm-ui/src/*`、`src-tauri/src/commands.rs` |
| 4 | [04-api.md](04-api.md) + [openapi.yaml](openapi.yaml) | API 接口：OpenAPI 3.1 契约、参数、返回、错误码、示例 | `src-tauri/src/commands.rs`、`crates/sm-app/src/{collection,ipc}.rs` |
| 5 | [05-user-guide.md](05-user-guide.md) | 用户操作：角色权限、流程图、逐步操作 | 10 屏 UI、`README.md` 功能标注 |
| 6 | [06-faq.md](06-faq.md) | FAQ 与故障排除：典型症状、证据、处置 | `sm-sys` 错误路径、`.github/SUPPORT.md` |
| 7 | [07-optimization.md](07-optimization.md) | 优化建议 / 未来展望：背景、方案、效果、优先级 | 静态代码审查、`docs/tasks.md §A/§B` |

## 2. 版本控制信息

- **权威版本**：仓库根 `VERSION`（单行 `X.Y.Z`），由 `scripts/version_sync.mjs` 同步、`scripts/check_version_consistency.mjs` 校验全部登记槽位。
- 本目录所有 `.md` 均带**头部四字段**（文档版本 / 更新日期 / 作者 / 对应应用版本），修订时同步为权威版本；`.md` 不按 200 行规则拆分（`ARCHIVE.md §3.4`）。
- 新增或修订文档按 `ARCHIVE.md §6`：判定层级 → 补四字段 → 在 `docs/INDEX.md` 与 `docs/standards/README.md` 登记 → `docs/docs-changelog.md` 追加条目 → 同步版本展示位。

## 3. 使用约定

1. 本文集描述**当前实现**，包括未完成项的如实标注（🚧）；不得将占位能力写成既成事实。
2. 术语统一：桌面 UI = Iced 0.14（`crates/sm-ui`）；`src-tauri` = 过渡宿主；`site/` = 项目介绍页。旧栈术语仅可出现在历史叙述。
3. 发布状态：`RELEASE_READY=none`，当前为开发 WIP；发布准入差距见 `docs/tasks.md §A.1`（G-1~G-8）。
4. 文档与代码冲突时**以代码为准**，并在 `docs/tasks.md §C` 登记待订正项。
