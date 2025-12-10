# 项目上下文

## 目的

SysMaster-Pro 是一个专注于 Windows 系统的专用性能及编码优化工具，提供功能监控、内存清理、系统维护等功能。本项目采用 Flutter 框架开发，旨在提供一个全方面的综合优化工具。

## 技术栈

- **框架**: Flutter 3.0+

- **语言**: Dart 3.0+

- **状态管理**: Provider 6.1.0、Riverpod 2.4.0

- **UI 组件**: Material Design、fl_chart 0.65.0

- **Windows 交互**: win32 5.0.0

- **工具库**: path_provider 2.1.0、shared_preferences 2.2.0、process_run 1.1.0

- **国际化**: intl 0.20.2、flutter_localizations

- **测试**: flutter_test、mockito 5.4.4、build_runner 2.4.7

## 项目约定

### 代码风格

- 文件名使用小驼峰命名法（lowerCamelCase），例如：`performanceMonitor.dart`、`systemCleanup.dart`

- 类名使用大驼峰命名法（UpperCamelCase），例如：`PerformanceMonitor`、`SystemCleanup`

- 函数和方法名使用小驼峰命名法（lowerCamelCase），私有方法和变量以下划线开头：`_privateMethod`、`_privateVariable`

- 变量名使用小驼峰命名法（lowerCamelCase），常量使用全大写加下划线：`MAX_RETRY_COUNT`

- 布尔变量使用 `is` 或 `has` 开头：`isEnabled`、`hasPermission`

- 使用 2 个空格进行缩进，每行不超过 80 个字符

- 类和函数必须添加文档注释

### 架构模式

- 采用分层架构：页面组件、状态管理、服务层、数据模型

- 使用 Provider/Riverpod 进行状态管理

- 服务层封装与系统交互的逻辑

- 数据模型采用不可变设计

### 测试策略

- 所有核心功能模块必须有单元测试

- 重要流程必须有集成测试

- 测试覆盖率目标：核心模块 > 80%

- 测试文件命名格式：`模块名_test.dart`

- 测试函数命名格式：`test_功能描述`

### Git 工作流

- 主分支：main（稳定版），开发分支：develop

- 功能分支：feature/功能名称

- Bug 修复分支：bugfix/问题描述

- 提交信息格式：[类型] 简短描述

- 类型包括：feat（新功能）、fix（修复）、docs（文档）、style（样式）、refactor（重构）、test（测试）、chore（构建过程或辅助工具变动）

## 领域上下文

- 本项目专注于 Windows 系统优化和管理

- 需要了解 Windows 系统架构和 API

- 涉及系统资源监控、内存管理、进程管理等领域

## 重要约束

- 仅支持 Windows 平台

- 遵循 Flutter 最佳实践

- 优先考虑性能和用户体验

- 保持代码可维护性和可扩展性

## 外部依赖

- 无外部服务依赖

- 主要依赖 Flutter 生态系统和 Windows API
