# 贡献指南 (Contributing to SysMaster-Pro)

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../docs/tasks.md) M-24）前仍有效；v2.0 切换后按 Rust 工序收口。

感谢您有兴趣为 **SysMaster-Pro** 贡献力量！本指南将帮助您了解如何参与项目的开发。

## 项目简介

SysMaster-Pro 是一款专业的 Windows 系统性能优化工具，使用 **Flutter** 开发，提供系统监控、内存清理、磁盘管理、进程管理、网络监控和系统优化等核心功能。

- **技术栈**：Flutter 3.x / Dart
- **许可证**：GPL-2.0
- **版本策略**：语义化版本（SemVer）
- **支持的平台**：Windows 10/11 (64位)

---

## 开发环境

1. 安装 [Flutter SDK](https://flutter.dev/)（版本 `>=3.0.0 <4.0.0`）
2. 安装 [Visual Studio](https://visualstudio.microsoft.com/)（含 C++ 桌面开发工作负载，用于 Windows 构建）
3. 克隆仓库：

```bash
git clone https://github.com/sutchan/SysMaster-Pro.git
cd SysMaster-Pro
flutter pub get
flutter run -d windows
```

也可使用 `scripts/build_app.ps1` 构建 Windows Release 版本：

```powershell
powershell -ExecutionPolicy Bypass -File scripts/build_app.ps1
```

---

## 如何参与

### 报告问题 (Issues)

在提交 Issue 前，请先搜索是否已有相同或相似的问题。提交时请包含：

- 环境信息：操作系统版本、Flutter 版本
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
| 组件/类 | PascalCase | `PerformanceMonitorScreen` |
| 函数/变量 | camelCase | `getProcessCount()` |
| 常量 | SCREAMING_SNAKE_CASE | `APP_VERSION` |
| 私有成员 | 前缀 `_` | `_isLoading` |

### 编码约定

- 关键逻辑添加中文注释
- 源文件单文件不超过 **200 行**，超限须按职责拆分模块
- 为页面根 Scaffold 及主要容器添加**语义化 Key**（如 `screen-*`），便于调试与测试定位
- 使用 `flutter analyze` 保持无告警
- 严禁在代码/日志中泄露密钥、Token 等敏感信息
- 用户输入必须校验，防范注入与路径穿越攻击

### 测试

- 新功能/修复必须附带单元测试（位于 `test/` 目录）
- 运行全部测试：`flutter test`
- 运行静态检查：`flutter analyze`
- 目标命令（v2.0 起，当前仍用 `flutter analyze`/`flutter test`）：
  `cargo clippy --workspace -- -D warnings`、`cargo fmt --check`、`cargo test --workspace`、
  `pnpm typecheck`、`pnpm test`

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
- 版本号同步更新：`pubspec.yaml`、`README.md`、`CHANGELOG.md` 及全局展示位
- **禁止**批量刷写所有源文件头注释版本号，仅更新被改动文件的头注释（若存在）

---

## 代码审查清单

提交 PR 前，请自查：

- [ ] 新功能/修复已添加或更新测试
- [ ] 无 `print` / `debugger` 遗留调试代码
- [ ] `flutter analyze` 通过，无告警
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
