---
name: 🤝 贡献代码 (Pull Request)
about: 提交代码变更以改进项目
title: ""
labels: ""
assignees: ''
---

> 规范唯一权威源：根 [`CONTRIBUTING.md`](/CONTRIBUTING.md)。提交信息格式见 §7，分支见 §8，审查流程见 §9。
> PR 标题同样遵循 `<type>: <description>`（description ≤50 字符、首字母小写、动词开头、无句号）。

## 变更类型

请勾选本次 PR 的类型（10 种，与根 `CONTRIBUTING.md` §7 一致）：

- [ ] ✨ feat：新增功能
- [ ] 🐛 fix：修复 bug
- [ ] 📝 docs：文档更新
- [ ] 🎨 style：代码风格调整
- [ ] ♻️ refactor：代码重构
- [ ] ✅ test：测试相关
- [ ] 🔧 chore：构建/依赖/配置变更
- [ ] ⚡ perf：性能优化
- [ ] 👷 ci：CI/CD 配置变更
- [ ] ⏪ revert：回滚提交

## 变更描述

清晰简洁地描述本次变更的**内容与动机**（≤72 字符/行）。

## 关联 Issue

Closes #<issue-number>

## 测试说明

描述如何验证本次变更，包含执行的测试命令与结果。受限环境（无 MSVC 链接器）请如实标注「待 CI 验证」，不得声称已编译通过。

## 自查清单

> 完整标准见 [`docs/code_review/`](/docs/code_review/README.md)：[标准](/docs/code_review/standard.md) · [流程](/docs/code_review/process.md) · [速查](/docs/code_review/checklist.md)

### 质量红线（必须全勾）

- [ ] `cargo fmt --all --check`、`cargo clippy --workspace --all-targets --exclude sm-ui -- -D warnings` 通过
- [ ] `cargo test --workspace --locked --exclude sm-ui` 与 `cargo test --workspace --all-features --locked --exclude sm-ui` 全绿
- [ ] `sm-ui` 独立门禁通过（或如实标注「待 CI `sm-ui` job 验证」）
- [ ] 前端不回流守卫通过：`no_frontend_drift` 随 `cargo test` 执行（不得重新引入 React/TS/Node 前端）
- [ ] 已添加或更新相关测试（成功 / 失败 / 边界 / 缺测路径）
- [ ] 无遗留调试输出（`dbg!` / 临时 `println!`）、生产路径无新增 `unwrap()`
- [ ] 系统操作符合安全红线：命令经参数数组（`args`）调用、不经 shell；PID / 路径先校验；错误信息脱敏；删除类操作具备二次确认与可恢复机制

### 规范与一致性

- [ ] 版本展示位经 `node scripts/check_version_consistency.mjs` 通过（54/54）
- [ ] 大文件门禁经 `node scripts/check_large_files.mjs` 通过（源码 ≤200 行；`.md` 不拆分）
- [ ] `CHANGELOG.md` 已新增对应版本小节；两个 `Cargo.lock` 成员版本已同步
- [ ] 仅被改动文件更新了头注释版本号，未批量刷写；归档文件头部版本保持冻结
- [ ] 术语符合根 `CONTRIBUTING.md` §0，未把 `src-tauri` / React / Flutter 写成现行实现
- [ ] 对外文案不把规划功能写成既成事实，功能口径与 [`docs/tasks.md`](/docs/tasks.md) 一致
- [ ] 新增文档已在 `docs/INDEX.md` 与 `docs/standards/README.md` 登记
