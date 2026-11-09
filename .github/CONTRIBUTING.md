# 贡献指南

> **本文件为指针，不是规范正文。** SysMaster-Pro 的开发规范（术语基线、编码风格、
> 命名约定、目录组织、提交信息格式、分支管理、代码审查流程、CI 门禁、版本策略、
> 文档治理、安全红线）**唯一权威源是仓库根 [`CONTRIBUTING.md`](/CONTRIBUTING.md)**。
> 细则见 [`docs/standards/README.md`](/docs/standards/README.md)，PR 自查见
> [`.github/PULL_REQUEST_TEMPLATE.md`](/.github/PULL_REQUEST_TEMPLATE.md)，归档治理见 [`docs/ARCHIVE.md`](/docs/ARCHIVE.md)。
>
> 两处常见过时表述请勿沿用（以根 CONTRIBUTING.md 为准）：
> - 桌面 UI 为 **Iced 0.13**（不是 0.14）；`src-tauri/` 为过渡宿主，CI 仍在构建。
> - 提交 type 共 **10 种**；`dev` / `develop` 分支已废除，PR 一律面向 `main`。

快速开始：

```powershell
cargo run -p sm-ui                                  # 运行桌面应用
node scripts/check_version_consistency.mjs         # 版本门禁
```

完整可执行门禁清单见根 `CONTRIBUTING.md` §12。
