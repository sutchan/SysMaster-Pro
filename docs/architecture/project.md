# 项目定义

> **🟢 Rust 重构（2026-10-15 启动）**：本文描述项目定义与规范。**技术栈、目录结构、构建与环境章节以「当前（v1.8.x Flutter）」与「目标（v2.0 Rust/Tauri）」双态呈现**；重构任务拆分见 [../tasks.md §0](../tasks.md)。v2.0 切换后删除当前态内容。

## 项目概览

SysMaster-Pro 是一个**仅适用于 Windows 平台（Windows 10/11，64 位）**的专业系统性能与优化工具，专注于监控系统资源（CPU、内存、磁盘、网络）与执行系统清理 / 优化（临时文件与缓存清理、启动项管理、内存优化、系统优化等），底层依赖 Windows 系统 API（v2.0 起以 Rust `windows-rs` 原生调用为主），不支持非 Windows 平台，是一个特色鲜明、功能全面的系统优化工具。

## 技术栈

| 领域 | 当前（v1.8.x 主线） | 目标（v2.0，Rust 重写中） |
|------|---------------------|---------------------------|
| 开发语言 | Dart 3.x | **Rust**（stable） |
| UI 框架 | Flutter 3.x | **Tauri 2** |
| 前端 | Flutter Widget | **React 18 + TypeScript + Vite** |
| 状态管理 | Provider（未使用 Riverpod） | **Zustand**（前端）+ Tauri commands/events |
| UI 设计 | Material Design 3 | 沿用设计令牌（`docs/design/design_system.md`），CSS 变量化 |
| 目标平台 | Windows 10/11 | Windows 10/11（不变） |

## 目录结构规范

### 主要目录说明（当前 v1.8.x，Flutter）

> 重构目标目录（`src/` + `crates/` workspace）见 [../tasks.md §0.1](../tasks.md)；v2.0 切换后本节替换为目标结构。

```
├── docs/             # 项目文档（规范/设计/指南/特性）
├── lib/              # 主要源代码
│   ├── main.dart     # 应用入口
│   ├── models/       # 数据类型
│   ├── modules/      # 业务模块（纯逻辑，扁平组织）
│   ├── providers/    # 状态管理
│   ├── screens/      # 完整页面（UI）
│   │   └── settings/ # 设置页子组件
│   ├── services/     # 服务层
│   │   ├── file/     # 文件相关服务
│   │   ├── network/  # 网络相关服务
│   │   ├── storage/  # 存储相关服务
│   │   └── system/   # 系统相关服务
│   ├── theme/        # 主题配置
│   ├── utils/        # 工具类
│   └── widgets/      # 通用组件
├── docs/openspec/      # 项目规范文档（specs/ 按 feature 分目录）
├── prototype/        # 可交互原型（prototype.html）
├── scripts/          # 构建/维护脚本
├── test/             # 测试代码（与源代码目录结构对应）
├── web/              # Web 平台支持
└── windows/          # Windows 原生宿主（C++/CMake）
```

### 目录使用规则

- **docs/**: 存放所有项目规范与文档，子目录按主题划分（features/、technical/、testing/、operations/、installation/、user-guide/、design/、development/、build/）
- **docs/openspec/**: 存放 OpenSpec 规范文件，功能需求按 `specs/<feature>/spec.md` 组织
- **lib/modules/**: 存放核心功能模块，每个模块独立封装（扁平组织，不分子目录）
- **lib/services/**: 按领域分子目录（file/network/storage/system）封装底层系统调用
- **lib/widgets/**: 存放可复用的 UI 组件
- **lib/utils/**: 存放工具函数和辅助类
- **test/**: 所有测试代码必须放在此目录，与源代码目录结构对应

## 命名规范

> Rust 对照（v2.0 起生效）：文件 `snake_case.rs`、类型 `UpperCamelCase`、函数/变量 `snake_case`、常量 `SCREAMING_SNAKE_CASE`、布尔 `is_/has_` 前缀——与下述 Dart 规范同构，`clippy` 负责强制。

### 文件命名

- 文件名使用小写蛇形命名法（snake_case），符合 Dart 官方规范，例如：`performance_monitor.dart`、`system_cleanup.dart`

### 类名命名

- 类名使用大驼峰命名法（UpperCamelCase），例如：`PerformanceMonitor`、`SystemCleanup`

### 方法命名

- 方法和函数名使用小写驼峰命名法，私有方法和变量以下划线开头，例如：`_privateMethod`、`_privateVariable`

### 变量命名

- 变量名使用小写驼峰命名法，常量使用全大写加下划线，例如：`MAX_RETRY_COUNT`
- 布尔变量使用 `is` 或 `has` 开头，例如：`isEnabled`、`hasPermission`

## 代码风格规范

> Rust 对照（v2.0 起生效）：缩进与格式由 `cargo fmt`（rustfmt 默认 4 空格、行宽 100）统一，不手工套用下述 2 空格规则；注释仍用中文、文档注释用 `///`。

### 缩进与换行

- 使用 2 个空格进行缩进，每行不超过 80 个字符，方法参数超过 3 个时换行
- 大括号 `{` 不单独换行，与前面的代码在同一行
- 小括号 `()`、中括号 `[]`、大括号 `{}` 内部不空格，外部留空格

### 注释规范

- 类和方法必须添加注释，使用 Dart doc 格式
- 复杂逻辑必须添加行注释，说明代码意图
- 注释语言使用中文，保持简洁明了

### 导入规范

- 导入顺序：标准库 → 第三方库 → 本地库
- 相同类型的导入按字母顺序排列
- 使用相对路径导入本地文件

## Flutter 特有规范

### Widget 编写规范

- 优先使用 StatelessWidget，需要状态管理时使用 StatefulWidget
- Widget 应合理拆分，单个 Widget 不超过 200 行
- 使用 const 构造函数优化性能，避免在 build 方法中创建新对象

### 状态管理

- 使用 Provider 进行状态管理（未采用 Riverpod）
- 状态应合理分层，避免全局状态滥用
- 状态更新应遵循不可变原则

### 路由管理

- 使用命名路由，在统一位置管理路由表
- 路由参数应清晰明确，避免复杂参数传递
- 页面跳转使用 `Navigator.pushNamed()` 方法

## 性能优化规范

### 内存管理

- 及时释放不再使用的资源
- 避免内存泄漏，特别是在使用 Stream 和 Timer 时
- 使用 `dispose()` 方法清理资源

### UI 性能

- 避免不必要的 Widget 重建
- 使用 `const` 构造函数和 `const` 变量
- 优化列表性能，使用 `ListView.builder` 等懒加载组件
- 图片使用适当的分辨率和压缩格式

### 网络性能

- 合理使用缓存策略
- 减少网络请求次数，合并相关请求
- 使用异步编程，避免阻塞主线程
- 设置合理的超时时间

## 测试规范

### 测试类型

- **单元测试**: 测试单个函数或类的功能
- **集成测试**: 测试多个组件或模块的交互
- **UI 测试**: 测试用户界面的交互和表现

### 测试覆盖率

- 核心功能模块测试覆盖率不低于 80%
- 新增功能必须添加对应的测试用例
- 修复 bug 后必须添加回归测试

### 测试命名

- 当前（v1.8.x，Dart）：测试文件以 `_test.dart` 结尾；测试方法名以 `test` 开头，描述测试场景
- 目标（v2.0）：Rust 测试内联于 `crates/*/tests/` 或 `#[cfg(test)]` 模块，函数名描述场景（`assert` 断言）；前端测试 `*.test.tsx`（vitest + Testing Library）

## 版本控制规范

### 分支管理

- **main**: 主分支，存放稳定版本代码
- **develop**: 开发分支，所有开发工作在此分支进行
- **feature/xxx**: 功能分支，用于开发新功能
- **fix/xxx**: 修复分支，用于修复 bug

### 提交规范

- 提交信息必须清晰明了，使用中文
- 提交应合理，每个提交对应一个功能或一个修复
- 提交信息格式：`<类型>: <描述>`，例如：`feat: 添加性能监控功能`
- 支持的提交类型：`feat`(新功能)、`fix`(修复)、`docs`(文档)、`style`(样式)、`refactor`(重构)、`test`(测试)、`chore`(构建/工具)

## 构建与发布规范

### 构建流程

- 当前（v1.8.x）：开发环境 `flutter run`；测试环境 `flutter build windows --debug`；生产环境 `flutter build windows --release`
- 目标（v2.0）：开发环境 `cargo tauri dev`；生产环境 `cargo tauri build`（MSI/NSIS 安装包 + 签名，见 [../tasks.md §0.4](../tasks.md) MS-4）

### 发布版本

- 版本使用语义化版本，格式为 `MAJOR.MINOR.PATCH`
- 发布前必须运行所有测试用例
- 发布前必须进行性能测试和安全测试
- 发布时生成完整的发布说明

## 安全规范

- 严禁在代码中硬编码敏感信息
- 网络请求必须使用 HTTPS
- 数据存储必须加密
- 定期进行安全评估
- 遵循最小权限原则

## 文档规范

- 所有功能模块必须有对应的文档文件
- 文档必须与代码同步更新
- 文档使用 Markdown 格式编写
- 文档结构清晰，包含：概述、功能特点、API 说明、使用示例

## 团队协作

- 定期召开团队会议，沟通项目进展
- 代码变更必须通过代码审查
- 使用 Issue 跟踪任务和 bug
- 保持代码仓库整洁，及时清理无用文件

## 工具与环境

- **开发工具**: Visual Studio Code（当前）；Rust 重构后另需 rustup + Tauri 2 CLI
- **当前工具链**: Flutter SDK 3.0+、Dart SDK 3.0+
- **目标工具链（v2.0）**: Rust stable（`rust-toolchain.toml`）、Node.js 20+（pnpm/npm）、Tauri CLI 2
- **版本控制**: Git
- **CI/CD**: GitHub Actions

## 常用命令

```bash
# ── 当前（v1.8.x，Flutter）─────────────────────
flutter run                      # 运行应用
flutter build windows --release  # 构建发布版本
flutter test                     # 运行测试
flutter analyze                  # 代码分析

# ── 目标（v2.0，Rust/Tauri）────────────────────
cargo tauri dev                  # 开发运行（前端 + Rust 热重载）
cargo tauri build                # 构建发布安装包
cargo test --workspace           # 运行全部 Rust 测试
cargo clippy --workspace -- -D warnings  # 代码检查（门禁）
cargo fmt --all --check          # 格式检查（门禁）
pnpm test                        # 前端测试（vitest）
pnpm typecheck                   # TypeScript 检查（tsc --noEmit）
```

## 愿景与目标

SysMaster-Pro 致力于成为 **Windows 平台本地优先的专业系统优化工具**：在不上传任何用户数据的前提下，提供可解释、可审计、安全的性能与代码优化能力。

**核心目标**：
- **安全优先**：所有系统级操作默认参数化、最小权限、可审计（见 `technical/security_best_practices_report.md`）。
- **本地优先**：不依赖云端账号，AI 能力仅基于本地规则/遥测（见 `ROADMAP.md` §5 非目标）。
- **可演进**：中长期能力（AI 建议、远程监控、插件、跨平台）以 OpenSpec spec 为需求锚点，渐进交付。

## 非功能需求预算

| 类别 | 预算/目标 |
|------|-----------|
| 测试覆盖率 | 核心模块 ≥ 80%（CI 门禁，规划中 R-08） |
| 应用体积 | Release 包增量更新优先，避免整包下发（R-09） |
| 兼容性 | Windows 10 / 11（x64）；跨平台为长期目标 R-11 |
| 安全性 | 命令执行 0 命令注入（SEC-001~004 基线）；新攻击面见安全报告 |
| 可访问性 | 遵循 Material Design 3 语义化结构，关键容器具语义化 id |
| 性能 | 监控轮询不阻塞 UI 主线程；列表懒加载（`ListView.builder`） |

## 相关文档

- 发展路线图：[ROADMAP.md](ROADMAP.md)
- 安全基线：[technical/security_best_practices_report.md](technical/security_best_practices_report.md)
- 规范体系索引：[../openspec/README.md](../openspec/README.md)