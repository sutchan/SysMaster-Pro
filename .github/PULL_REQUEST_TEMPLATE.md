---
name: 🤝 贡献代码 (Pull Request)
about: 提交代码变更以改进项目
title: ""
labels: ""
assignees: ''
---

## 变更类型

请勾选本次 PR 的类型：

- [ ] ✨ feat：新增功能
- [ ] 🐛 fix：修复 bug
- [ ] 📝 docs：文档更新
- [ ] ♻️ refactor：代码重构
- [ ] ✅ test：测试相关
- [ ] 🔧 chore：构建/依赖/配置变更
- [ ] ⚡ perf：性能优化

## 变更描述

清晰简洁地描述本次变更的内容与动机。

## 关联 Issue

Closes #<issue-number>

## 测试说明

描述如何验证本次变更，包含执行的测试命令与结果。

## 自查清单

> 完整标准见 [`docs/code_review/`](docs/code_review/)：[标准](docs/code_review/standard.md) · [流程](docs/code_review/process.md) · [速查](docs/code_review/checklist.md)

### 质量红线（必须全勾）
- [ ] `cargo clippy --workspace -- -D warnings`、`cargo fmt --check`、`cargo test --workspace` 通过，零告警 / 零失败
- [ ] 前端不回流守卫通过：`cargo test -p sm-core no_frontend_drift`（不得重新引入已删除的 Web 前端文件）
- [ ] 已添加或更新相关测试（新业务逻辑必带单测）
- [ ] 无遗留调试输出（`dbg!` / 临时 `println!`）
- [ ] 系统操作符合安全规范：命令经参数数组（`args`）调用、不经 shell；PID / 路径先校验；错误信息脱敏；删除类操作具备二次确认与可恢复机制

### 规范与一致性
- [ ] 版本展示位经 `node scripts/check_version_consistency.mjs` 通过
- [ ] `CHANGELOG.md` 已更新
- [ ] 单文件未超过 200 行（已按需拆分）
- [ ] 对外文案不把规划功能写成既成事实，功能口径与 `docs/tasks.md` 一致
