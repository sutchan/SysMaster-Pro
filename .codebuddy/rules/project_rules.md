# SysMaster-Pro 项目规则

## 1. 项目概述
SysMaster-Pro 是 Windows 系统性能优化工具，提供性能监控、内存清理、系统优化等功能，注重单元测试和代码质量。技术栈沿革：Python/Node.js → Dart/Flutter（v1.x 主线）→ **Rust + Tauri 2 + React/TS（v2.0 重构中，2026-10-15 启动，任务拆分见 docs/tasks.md §0，M-01~M-24）**。重构期间 `lib/`（Flutter）只读冻结、仅修 P0 缺陷；新代码一律写入 Rust/Tauri 目标结构（`src/` + `crates/`），Rust 门禁：`cargo clippy --workspace -- -D warnings` + `cargo fmt --check` + `cargo test`，前端 `tsc --noEmit` + `vitest`。

## 2. 目录结构规范

### 核心目录说明
```
├─ openspec/     # 变更提案与 feature 规范（specs/<feature>/spec.md）
├─ docs/         # 项目文档（ARCHITECTURE 索引 + 11 个分类子目录 + standards/）
├─ scripts/      # CI 门禁与发布脚本（必须入库）
├─ lib/          # 主要源代码
│  ├─ main.dart  # 应用入口
│  ├─ models/    # 数据模型
│  ├─ modules/   # 功能模块（含 mixin 分片 part）
│  ├─ providers/ # 状态管理
│  ├─ screens/   # 页面（大页按子目录拆屏，部件抽到 *parts_*.dart）
│  ├─ services/  # 服务层（file/ system/ elevated/ 子域）
│  ├─ theme/     # 设计令牌与主题
│  ├─ utils/     # 工具类
│  └─ widgets/   # 通用组件（按功能分子目录）
└─ test/         # 测试代码（与源码目录结构对应）
    └─ utils/    # 纯逻辑单测与测试夹具

### 目录使用规则（2026-10-01 修订）
- **pages/ 与 dist/、assets/ 已不存在**：页面统一在 `lib/screens/`，资源不再单独目录
- **lib/modules/ 与 lib/services/ 分层**：modules 负责业务编排，services 负责系统/文件等原子能力
- **超过 200 行的手写源文件必须拆分**：mixin 用 `part`/`part of` 分片；纯 widget 部件抽成独立
  library（注意 `part of` 指令不得与 import 共存）
- **docs/standards/**: 编码、设计、国际化、测试等全局规范集中收纳，文件名英文、正文中文
- **test/**: 测试代码与源码目录结构对应
- **reports/**: 存放项目报告，文件名包含时间戳

## 3. 命名与代码风格规范

### 命名规范
- **文件**: 小驼峰命名（如：`performanceMonitor.dart`）
- **类名**: 大驼峰命名（如：`PerformanceMonitor`）
- **函数/方法**: 小驼峰命名，私有方法以下划线开头
- **变量**: 小驼峰命名，常量全大写加下划线（如：`MAX_RETRY_COUNT`）
- **布尔变量**: `is` 或 `has` 开头（如：`isEnabled`）

### 代码风格
- 2 空格缩进，每行不超过 80 字符
- 大括号 `{` 不单独换行
- 类和方法必须添加 Dartdoc 注释
- 注释语言使用中文，简洁明了
- 导入顺序：标准库 → 第三方库 → 本地库，按字母排序

## 4. Flutter 特有规范
- 优先使用 StatelessWidget，单个 Widget 不超过 200 行
- 使用 `const` 构造函数优化性能，避免在 build 方法中创建新对象
- 优先使用 Provider 进行状态管理，避免全局状态滥用
- 使用命名路由，页面跳转使用 `Navigator.pushNamed()`

## 5. 性能优化规范
- 及时释放资源，使用 `dispose()` 清理 Stream 和 Timer
- 避免不必要的 Widget 重建，列表使用 `ListView.builder()`
- 合理使用缓存，减少网络请求次数，使用异步编程
- 优化 UI 渲染性能，减少不必要的绘制

## 6. 测试规范
- 核心功能模块测试覆盖率不低于 85%
- 测试文件以 `_test.dart` 结尾，测试方法名以 `test` 开头
- 新增功能和修复 bug 必须添加对应测试用例
- 定期运行测试，确保所有测试用例通过

## 7. 版本控制与构建规范

### 分支管理
- **main**: 稳定版本代码
- **develop**: 开发分支
- **feature/xxx**: 功能分支
- **fix/xxx**: 修复分支

### 提交规范
- 提交信息格式：`类型: 描述`（如：`feat: 添加性能监控功能`）
- 支持类型：`feat`(新功能)、`fix`(修复)、`docs`(文档)、`style`(风格)、`refactor`(重构)、`test`(测试)、`chore`(构建/工具)
- 提交前必须运行测试和代码分析

### 构建命令
- 开发运行：`flutter run`
- 发布构建：`flutter build windows --release`
- 运行测试：`flutter test`
- 代码分析：`flutter analyze`

## 8. 安全与文档规范

### 安全规范
- 严禁硬编码敏感信息
- 网络请求使用 HTTPS
- 遵循最小权限原则

### 文档规范
- 所有文档必须使用 UTF-8 编码和 CRLF 行尾
- 功能模块必须有对应文档，使用 Markdown 格式
- 文档必须与代码同步更新
- 报告文件名包含时间戳：`项目审查报告_YYYYMMDD_HHMM.md`

## 9. 团队协作
- 代码变更必须通过代码审查
- 使用 Issue 跟踪任务和 bug
- 保持代码仓库整洁，及时清理无用文件

## 10. 开发环境
- **开发工具**: Visual Studio Code、Android Studio
- **Flutter SDK**: 3.0+
- **Dart SDK**: 3.0+
- **版本控制**: Git

## 11. 代码审查清单
- [ ] 代码符合命名规范
- [ ] 代码符合风格规范
- [ ] 添加了必要的注释
- [ ] 添加了测试用例（覆盖率 ≥ 85%）
- [ ] 性能是否优化
- [ ] 安全性是否考虑
- [ ] 文档是否同步更新

---

© 2025 Sut. All rights reserved. SysMaster-Pro 项目文件使用 MIT 许可证发布。
| 版本  | 日期       | 更新内容 | 作者 |
| ----- | ---------- | -------- | ---- |
| 1.0.0 | 2025-12-17 | 初始版本 | Sut  |
| 1.0.1 | 2026-01-04 | 优化精简文档，保持长度不超1000字 | Trae AI Assistant |