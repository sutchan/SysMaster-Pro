---
trigger: always_on
---

# SysMaster-Pro 项目规则

## 1. 项目概述
SysMaster-Pro 是基于 Flutter 开发的 Windows 系统性能优化工具，提供性能监控、内存清理、系统优化等功能，注重单元测试和代码质量。已完成从 Python/Node.js 到纯 Dart/Flutter 技术栈的转换。

## 2. 目录结构规范

### 核心目录说明
```
├─ assets/       # 资源目录（icons/images）
├─ build/        # 构建输出目录
├─ dist/         # 发布产物目录
├─ openspec/     # 项目规范文档
├─ lib/          # 主要源代码
│  ├─ main.dart  # 应用入口
│  ├─ models/    # 数据模型
│  ├─ modules/   # 功能模块
│  ├─ pages/     # 页面组件
│  ├─ providers/ # 状态管理
│  ├─ screens/   # 完整页面
│  ├─ services/  # 服务层
│  ├─ utils/     # 工具类
│  └─ widgets/   # 通用组件
└─ test/         # 测试代码
    ├─ integration/  # 集成测试
    └─ modules/      # 模块测试
```

### 目录使用规则
- **assets/**: 只存静态资源，图标优先使用 SVG 格式
- **lib/modules/**: 核心功能模块独立封装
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
