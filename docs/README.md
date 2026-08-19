# SysMaster-Pro 文档导航

**文档版本**: 1.7.2
**更新日期**: 2026-08-19
**作者**: Sut
**对应应用版本**: 1.7.2

## 1. 项目简述

SysMaster-Pro 是一个专注于 Windows 系统的专业性能和代码优化工具，提供性能监控、内存清理、系统优化等功能。本项目使用 Flutter 框架开发，是一个特色鲜明、功能全面的系统优化工具。

### 1.1 主要功能

- **性能监控**: 实时监控 CPU、内存、磁盘和网络性能
- **内存清理**: 智能清理系统和应用程序内存，释放被占用的物理内存
- **系统优化**: 优化系统设置，提升系统启动和运行速度
- **系统清理**: 清理系统垃圾文件，释放磁盘空间
- **进程管理**: 管理和监控系统进程，优化资源使用
- **系统维护**: 定期执行系统维护任务，保持系统健康

## 2. 文档目录

### 2.1 项目总览

- [项目定义和规范](project.md) - 项目定义和规范
- [技术栈](tech_stack.md) - 技术栈与依赖说明
- [更新日志](CHANGELOG.md) - 项目更新日志
- [文档格式规范](文档格式规范.md) - 文档编写格式规范

### 2.2 系统架构

- [系统架构](architecture/spec.md) - 系统整体架构设计
- [项目架构规范](项目架构规范.md) - 架构分层规范
- [模块详细设计规范](模块详细设计规范.md) - 模块设计细则

### 2.3 开发文档

- [开发指南](development/spec.md) - 开发流程和规范
- [开发规范](development/开发规范.md) - 编码与协作规范
- [UI 规范](development/ui_specification.md) - 用户界面设计规范
- [Windows 应用构建规范](development/windows_app_build_spec.md) - Windows 平台构建指南
- [开发者指南](development/developer-guide.md) - 开发者使用指南
- [架构设计](development/架构设计.md) - 详细架构设计
- [VS2026 支持](development/VS2026_SUPPORT.md) / [Flutter VS2026 升级](development/UPGRADE_FLUTTER_VS2026.md)

### 2.4 功能模块

- [功能模块概述](features/spec.md) - 功能模块总览
- [内存清理模块](features/内存清理模块.md)
- [启动项管理模块](features/启动项管理模块.md)
- [计划任务模块](features/计划任务模块.md)（含原定时任务模块，已合并）
- [性能监控模块](features/性能监控模块.md)
- [日志管理模块](features/日志管理模块.md)
- [磁盘空间分析模块](features/磁盘空间分析模块.md)
- [系统优化模块](features/系统优化模块.md)
- [系统信息监控模块](features/系统信息监控模块.md)
- [系统清理模块](features/系统清理模块.md)
- [维护任务模块](features/维护任务模块.md)
- [维护结果模块](features/维护结果模块.md)
- [网络监控模块](features/网络监控模块.md)
- [进程管理模块](features/进程管理模块.md)
- [设置模块](features/设置模块.md)

### 2.5 安装部署

- [安装部署](installation/spec.md) - 安装部署总览
- [安装说明](installation/安装说明.md) - 系统安装说明
- [配置指南](installation/配置指南.md) - 系统配置指南

### 2.6 运维文档

- [运维文档](operations/spec.md) - 运维文档总览
- [性能优化指南](operations/性能优化指南.md)
- [故障排查指南](operations/故障排查指南.md)
- [日常维护指南](operations/日常维护指南.md)
- [版本恢复指南](operations/版本恢复指南.md)
- [系统监控指南](operations/系统监控指南.md)

### 2.7 技术文档

- [技术总览](technical/spec.md) - 技术文档总览
- [安全设计](technical/安全设计.md)
- [开发环境搭建](technical/开发环境搭建.md)
- [数据存储与访问](technical/数据存储与访问.md)
- [测试策略与方法](technical/测试策略与方法.md)

### 2.8 测试文档

- [测试文档](testing/spec.md) - 测试文档总览
- [功能测试指南](testing/功能测试指南.md)
- [单元测试指南](testing/单元测试指南.md)
- [性能测试指南](testing/性能测试指南.md)
- [测试执行流程](testing/测试执行流程.md)
- [测试用例设计](testing/测试用例设计.md)
- [集成测试指南](testing/集成测试指南.md)

### 2.9 用户指南

- [用户指南总览](user-guide/spec.md)
- [使用指南](user-guide/user_guide.md)
- [使用技巧](user-guide/使用技巧.md)
- [常见问题](user-guide/常见问题.md)
- [操作指南](user-guide/操作指南.md)

### 2.10 其他文档

- [UI 组件设计规范](UI组件设计规范.md)
- [命名与代码风格规范](命名与代码风格规范.md)
- [测试规范](测试规范.md)
- [国际化(L10n)规范](国际化(L10n)规范.md)
- [数据模型与状态管理规范](数据模型与状态管理规范.md)
- [错误处理与日志规范](错误处理与日志规范.md)
- [代码审查清单](代码审查清单.md)

## 3. OpenSpec 规范

OpenSpec 规范体系索引见 [openspec/README.md](../openspec/README.md)，包含 15 个 feature 的 `spec.md`（位于 `openspec/specs/<feature>/`），实现「原型屏幕 id ↔ Flutter 文件 ↔ 规范」的最小颗粒度对齐。

## 4. 设计文档

- [设计系统](design/design_system.md) - 设计令牌与主题规范
- [组件库](design/component_library.md) - UI 组件规范
- [交互标准](design/interaction_standards.md) - 交互行为规范

## 5. 文档更新

文档会定期更新以反映系统的最新状态。重要变更记录在 [CHANGELOG.md](CHANGELOG.md)。

## 6. 联系方式

- **项目地址**: [GitHub](https://github.com/Tanox/SysMaster-Pro)
- **问题反馈**: [GitHub Issues](https://github.com/Tanox/SysMaster-Pro/issues)（优先）
- **讨论区**: [GitHub Discussions](https://github.com/Tanox/SysMaster-Pro/discussions)
- **开发者**: Sut

---

**SysMaster-Pro** - 为您的 Windows 系统提供专业的性能优化解决方案。
