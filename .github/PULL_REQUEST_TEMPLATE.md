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
- [ ] （当前）`flutter analyze` + `flutter test` 通过，零 error（已启用 `analysis_options.yaml` strict 模式）／（v2.0）`clippy` + `fmt` + `cargo test` + `tsc` + `vitest`
- [ ] 已添加或更新相关测试（新业务逻辑必带单测）
- [ ] 无遗留调试代码（`print` / `debugger`）
- [ ] 无硬编码颜色/尺寸：一律用 `colorScheme` / `ExtraTokens` / `SysMasterTokens`
- [ ] 复用 `Sys*` 组件，未用裸 `ElevatedButton` / `Card` / `AlertDialog`
- [ ] 系统操作符合安全规范（SEC-001~010：命令参数数组化、`runInShell:false`、PID/路径校验、错误脱敏、30s 超时）

### 规范与一致性
- [ ] 状态管理器未内部 `new` 服务（依赖注入）
- [ ] 用户可见文案走 l10n，无 widget 内硬编码中文
- [ ] 文件头版本号（若存在）已同步
- [ ] `CHANGELOG.md` 已更新
- [ ] 单文件未超过 200 行（已按需拆分）
