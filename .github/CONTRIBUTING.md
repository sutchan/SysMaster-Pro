# 贡献指南 (Contributing to SysMaster-Pro)

> **🟢 Rust + Tauri 重写（2026-10-15 启动）**：项目已全面转用 **Rust + Tauri 2 + React/TS** 重写。本文描述当前主线（v1.8.x）开发工序；历史 Flutter/Dart 实现（lib/ 等）已在 M-24 移除。

感谢您有兴趣为 **SysMaster-Pro** 贡献力量！本指南将帮助您了解如何参与项目的开发。

## 项目简介

SysMaster-Pro 是一款专业的 Windows 系统性能优化工具，使用 **Rust（系统能力层）+ Tauri 2（桌面宿主）+ React/TS（前端）** 开发，提供系统监控、内存清理、磁盘管理、进程管理、网络监控和系统优化等核心功能。

- **技术栈**：Rust (windows-rs) / Tauri 2 / React 18 + TypeScript + Vite
- **许可证**：MIT
- **版本策略**：语义化版本（SemVer）
- **支持的平台**：Windows 10/11 (64位)

---

## 开发环境

1. 安装 [Rust 工具链](https://www.rust-lang.org/)（stable，含 clippy / rustfmt，具体见 `rust-toolchain.toml`）
2. 安装 [Node.js](https://nodejs.org/)（>= 18，用于前端）
3. 安装 [Visual Studio](https://visualstudio.microsoft.com/)（含 C++ 桌面开发工作负载与 Windows SDK，用于 Tauri 原生构建）
4. 克隆仓库并安装前端依赖：

```bash
git clone https://github.com/sutchan/SysMaster-Pro.git
cd SysMaster-Pro
npm install
```

运行前端开发服务器（在 Tauri 窗口内）：

```bash
npm run dev
```

构建 Windows 安装包：

```bash
cd src-tauri && cargo tauri build
```

---

## 如何参与

### 报告问题 (Issues)

在提交 Issue 前，请先搜索是否已有相同或相似的问题。提交时请包含：

- 环境信息：操作系统版本、Rust / Node 版本
- 复现步骤
- 期望行为与实际行为
- 相关日志或截图（如有）

### 提交代码 (Pull Requests)

1. **Fork** 本仓库并创建你的分支
2. 分支命名遵循规范：`feature/*`（新功能）、`fix/*`（缺陷修复）、`docs/*`（文档）
3. 编写代码并添加/更新测试
4. 确保代码通过质量检查（见下方规范）
5. 提交 Pull Request，说明变更内容与动机

---

## 代码规范

### 命名规范

| 类型 | 规范 | 示例 |
|------|------|------|
| 组件 | PascalCase | `PerformanceMonitor` |
| 函数/变量 | camelCase | `getProcessCount` |
| 常量 | SCREAMING_SNAKE_CASE | `APP_VERSION` |
| 私有成员 | 前缀 `_` | `_isLoading` |

### 编码约定

- 关键逻辑添加中文注释
- 源文件单文件不超过 **200 行**，超限须按职责拆分模块
- 为页面根容器及主要区块添加**语义化 id**（如 `app-header`、`main-content`），便于调试与测试定位
- Rust：`cargo clippy --workspace -- -D warnings` 与 `cargo fmt --check` 保持零告警
- 前端：`npm run lint`（ESLint）+ `npm run typecheck`（tsc --noEmit）保持零告警
- 严禁在代码/日志中泄露密钥、Token 等敏感信息
- 用户输入必须校验，防范注入与路径穿越攻击

### 测试

- 新功能/修复必须附带单元测试（Rust 用 `cargo test`，前端用 `vitest`）
- 运行 Rust 测试：`cargo test --workspace`
- 运行前端测试：`npm run test`
- 目标静态检查：
  `cargo clippy --workspace -- -D warnings`、`cargo fmt --check`、`npm run lint`、`npm run typecheck`

---

## 提交规范 (Commit Message)

提交信息遵循 [Conventional Commits](https://www.conventionalcommits.org/) 规范：

```
<type>: <description>

[可选正文]

[可选页脚]
```

**类型 (type)**：

| 类型 | 用途 |
|------|------|
| `feat` | 新增功能 |
| `fix` | 修复 bug |
| `docs` | 文档更新 |
| `style` | 代码风格调整 |
| `refactor` | 代码重构 |
| `test` | 测试相关 |
| `chore` | 构建/依赖/配置变更 |
| `perf` | 性能优化 |

示例：

```
fix: 修复内存清理时进程句柄泄漏

- 正确释放句柄避免资源泄漏
- 补充对应单元测试

Closes #123
```

---

## 版本号规则

- 每次代码变更至少 **bump 一次 patch 版本**（`x.y.Z` → `x.y.Z+1`）
- 新功能升级 minor（`x.Y+1.0`），破坏性变更升级 major（`X+1.0.0`）
- 版本号同步更新：`Cargo.toml` 的 `[workspace.package].version`（权威源）、`package.json`、`README.md`、`CHANGELOG.md` 及全局展示位
- **禁止**批量刷写所有源文件头注释版本号，仅更新被改动文件的头注释（若存在）

---

## 代码审查清单

提交 PR 前，请自查：

- [ ] 新功能/修复已添加或更新测试
- [ ] 无 `console.log` / `debugger` 遗留调试代码
- [ ] `cargo clippy` / `npm run lint` 通过，无告警
- [ ] 文件头版本号（若存在）已同步
- [ ] `CHANGELOG.md` 已更新
- [ ] 单文件未超过 200 行（已按需拆分）

---

## 分支管理

- `main`：生产环境代码
- `feature/*`：新功能开发
- `fix/*`：缺陷修复
- `docs/*`：文档更新

---

## 获取帮助

如有问题，欢迎通过以下方式联系我们：

- 问题反馈：[GitHub Issues](https://github.com/sutchan/SysMaster-Pro/issues)
- 项目地址：[SysMaster-Pro](https://github.com/sutchan/SysMaster-Pro)
