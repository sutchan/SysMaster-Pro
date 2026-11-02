# 贡献指南 (Contributing to SysMaster-Pro)

> **当前主线：纯 Rust 重构**：桌面 UI 为 `crates/sm-ui`（Iced 0.14，Elm 架构），后端为 `crates/` 工作区（windows-rs 原生 API）；历史 Flutter/Dart 与 React/TS 前端均已移除。`src-tauri/`（Tauri 2）为过渡参考宿主，已退出应用交付路径。

感谢您有兴趣为 **SysMaster-Pro** 贡献力量！本指南描述当前 Rust 主线的开发与提交工序。

## 项目简介

SysMaster-Pro 是一款 Windows 10/11 (64 位) 系统优化工具：**Rust（windows-rs 原生系统能力）+ Iced（桌面 UI，主线）**。已落地系统概览监控、内存释放、C 盘清理、启动项管理与优化快捷动作；进程管理、网络连接明细、日志查看、定时维护等屏为规划方向（见 `docs/tasks.md`）。

- **技术栈**：Rust 工作区（windows-rs）/ Iced 0.14（`crates/sm-ui` 主线）；`src-tauri/` 为过渡宿主
- **许可证**：GPL-2.0-only
- **版本策略**：语义化版本（SemVer）；稳定发版切 v2.0.0，CI 全绿且屏面齐备前不发 Release
- **支持的平台**：Windows 10/11 (64位)

---

## 开发环境

1. 安装 [Rust 工具链](https://www.rust-lang.org/)（stable，含 clippy / rustfmt，组件见 `rust-toolchain.toml`）
2. 安装 [Visual Studio Build Tools](https://visualstudio.microsoft.com/)（使用 C++ 桌面开发工作负载与 Windows SDK，windows-rs 链接所需）
3. 克隆仓库：

```bash
git clone https://github.com/sutchan/SysMaster-Pro.git
cd SysMaster-Pro
```

运行主线桌面应用（推荐主路径）：

```bash
cargo run -p sm-ui
```

运行全部 Rust 测试（含前端不回流守卫 `crates/sm-core/tests/no_frontend_drift.rs`）：

```bash
cargo test --workspace
```

> 过渡宿主 `src-tauri`：仅在需要 Tauri 窗口打包验证时使用 `cargo tauri build`，不是主线交付路径。历史 npm/React 前端与 `package.json` 已删除，请勿重新引入 Node 构建链。

---

## 如何参与

### 报告问题 (Issues)

在提交 Issue 前，请先搜索是否已有相同或相似的问题。提交时请包含：

- 环境信息：操作系统版本、Rust（rustc / cargo）版本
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
| 类型 / 结构体 / 枚举 | UpperCamelCase | `SystemSnapshot` |
| 函数 / 变量 / 模块 | snake_case | `collect_process_count` |
| 常量 / 全局 | SCREAMING_SNAKE_CASE | `MAX_RETRY` |
| 可见性 | 模块私有优先，必要时 `pub(crate)` 暴露 | — |

### 编码约定

- 关键逻辑添加中文注释
- 源文件单文件不超过 **200 行**，超限须按职责拆分模块
- Rust：`cargo clippy --workspace -- -D warnings` 与 `cargo fmt --check` 保持零告警
- 严禁在代码/日志中泄露密钥、Token 等敏感信息
- 系统命令使用参数数组（`Command::args`），不经 shell 拼接，防范命令注入
- 用户输入与文件路径必须校验，防范注入与路径穿越攻击

### 测试

- 新功能/修复必须附带单元测试：`cargo test --workspace`
- 前端不回流守卫：`cargo test -p sm-core no_frontend_drift`，保证历史 Web 前端文件不再回流
- 目标静态检查：
  `cargo clippy --workspace -- -D warnings`、`cargo fmt --check`、`cargo test --workspace`
- 展示位版本一致性：`node scripts/check_version_consistency.mjs`（退出码 0）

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

- 当前处于 v1.8.x-dev 重构主线；CI 全绿、屏面齐备并稳定发版时再按 SemVer 切 v2.0.0（MAJOR），此前不擅自发 Release
- 新功能升级 minor（`x.Y+1.0`），破坏性变更升级 major（`X+1.0.0`）
- 版本号唯一权威源：根 `Cargo.toml` 的 `[workspace.package].version`；展示位（README、CHANGELOG、`site/`、`src-tauri/tauri.conf.json` 等）由 `scripts/check_version_consistency.mjs` 校验，已无 `package.json`
- **禁止**批量刷写所有源文件头注释版本号，仅更新被改动文件的头注释（若存在）

---

## 代码审查清单

提交 PR 前，请自查：

- [ ] 新功能/修复已添加或更新测试（`cargo test --workspace`）
- [ ] 无 `dbg!` / `println!` 遗留调试输出
- [ ] `cargo clippy --workspace -- -D warnings` 与 `cargo fmt --check` 通过，无告警
- [ ] `node scripts/check_version_consistency.mjs` 通过（展示位版本一致）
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
