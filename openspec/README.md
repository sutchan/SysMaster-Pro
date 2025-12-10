# SysMaster-Pro OpenSpec 索引

*更新日期：2025-12-05*

## 项目概述

SysMaster-Pro 是一个专注于 Windows 系统的专用性能及编码优化工具，提供功能监控、内存清理、系统维护等功能。本项目采用 Flutter 框架开发，是一个特色鲜明的综合优化工具。

## 主要文件

- [AGENTS.md](AGENTS.md) - OpenSpec 使用说明和指南
- [project.md](project.md) - 项目约定和规范

## 目录结构

### 1. 规范文档 (specs/)

[规范文档索引](specs/README.md)

#### 规范目录结构

- [architecture](specs/architecture/spec.md) - 系统架构
- [development](specs/development/spec.md) - 开发文档
- [documentation](specs/documentation/spec.md) - 文档指南
- [features](specs/features/spec.md) - 功能模块
- [installation](specs/installation/spec.md) - 安装部署
- [operations](specs/operations/spec.md) - 运维文档
- [technical](specs/technical/spec.md) - 技术文档
- [testing](specs/testing/spec.md) - 测试文档
- [user-guide](specs/user-guide/spec.md) - 用户指南

### 2. 变更管理 (changes/)

#### 活跃变更

- [archive-docs-directory](changes/archive-docs-directory/proposal.md) - 存档docs目录提案
- [archive-docs-to-openspec](changes/archive-docs-to-openspec/proposal.md) - 将docs嵌入至openspec并存档提案
- [create-full-review-proposal](changes/create-full-review-proposal/proposal.md) - 创建完整项目审查提案
- [embed-docs-in-openspec](changes/embed-docs-in-openspec/proposal.md) - 嵌入docs至openspec提案
- [fix-file-encoding](changes/fix-file-encoding/proposal.md) - 修复文件编码提案
- [fix-openspec-structure](changes/fix-openspec-structure/proposal.md) - 修复openspec结构提案
- [remove-docs-directory](changes/remove-docs-directory/proposal.md) - 移除docs目录提案
- [review-complete-project](changes/review-complete-project/proposal.md) - 审查完整项目提案
- [review-docs-embedding](changes/review-docs-embedding/proposal.md) - 审查文档嵌入提案

#### 已归档变更

- [归档文档](changes/archive/docs/) - 从docs目录存档的文档

[归档变更目录](changes/archive/)

## 最佳实践

- 查看现有工作：`openspec spec list --long`
- 确定范围：新功能 vs 修改现有功能
- 选择唯一的 `change-id`：短横线分隔格式，动词开头
- 搭建框架：`proposal.md`、`tasks.md`、`design.md`（仅在需要时）
- 编写增量：使用 `## ADDED|MODIFIED|REMOVED|RENAMED Requirements`
- 验证：`openspec validate [change-id] --strict` 并修复问题

## 快速导航

- [项目规范](project.md)
- [变更管理流程](AGENTS.md#三阶段工作流)
- [规范文件格式](AGENTS.md#规范文件格式)
- [工具选择指南](AGENTS.md#工具选择指南)
