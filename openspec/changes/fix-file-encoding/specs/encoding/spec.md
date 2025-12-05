# 文件编码规范

## 1. 概述

本规范定义了SysMaster-Pro项目中所有文件的编码格式、换行符和乱码处理要求，旨在确保项目文件的一致性、可读性和跨平台兼容性。通过遵循本规范，可以避免因编码问题导致的乱码显示、编译错误和跨平台协作问题。

## 2. 引用文档

- [项目规则文件](../..//../../../project.md)
- [开发规范](../..//../../../specs/development/开发规范.md)

## ADDED Requirements

### 2.1 文件编码格式

#### Requirement: 文件编码统一为UTF-8
**ID**: ENC-001
**Priority**: High
**Type**: Functional
**Scope**: All project files

所有项目文件必须使用UTF-8编码，其中：
- 非Python文件：UTF-8 with BOM
- Python文件：UTF-8 without BOM（特殊处理，符合Python最佳实践）
- 二进制文件：保持原有格式，不进行编码转换

#### Scenario: 新文件创建
**Given**: 开发者创建一个新的Dart源文件
**When**: 使用编辑器保存文件
**Then**: 文件应自动保存为UTF-8 with BOM编码

#### Scenario: Python脚本创建
**Given**: 开发者创建一个新的Python脚本
**When**: 使用编辑器保存文件
**Then**: 文件应自动保存为UTF-8 without BOM编码

### 2.2 换行符规范

#### Requirement: 统一使用Unix LF换行符
**ID**: ENC-002
**Priority**: High
**Type**: Functional
**Scope**: All project files

所有项目文件必须使用Unix LF（\n）作为换行符，禁止使用Windows CRLF（\r\n）和Mac CR（\r）。

#### Scenario: 跨平台协作
**Given**: 开发者在Windows系统上修改文件
**When**: 提交修改到Git仓库
**Then**: 文件应使用Unix LF换行符，确保与其他平台开发者的文件兼容

### 2.3 乱码检测与修复

#### Requirement: 检测并修复文件乱码
**ID**: ENC-003
**Priority**: High
**Type**: Functional
**Scope**: All project files

项目中所有文件必须经过乱码检测，确保无乱码字符。乱码包括：
- UTF-8替换字符（�，即\ufffd）
- 空字符（\x00）
- 常见乱码序列（如"锟斤拷"、"烫烫烫"、"屯屯屯"等）
- UTF-8编码错误导致的字符序列（如"Ã¥"、"Ã¤"、"Ã¶"等）

#### Scenario: 乱码检测
**Given**: 项目中存在一个包含乱码字符的Markdown文件
**When**: 运行乱码检测脚本
**Then**: 脚本应检测到该文件中的乱码字符，并生成报告

#### Scenario: 乱码修复
**Given**: 项目中存在一个包含乱码字符的Markdown文件
**When**: 运行乱码修复脚本
**Then**: 脚本应修复该文件中的乱码字符，使其显示正常

### 2.4 自动化工具支持

#### Requirement: 提供自动化编码检查和修复工具
**ID**: ENC-004
**Priority**: Medium
**Type**: Functional
**Scope**: Project tooling

提供Python脚本工具，用于：
- 批量检查项目文件的编码格式、换行符和乱码问题
- 批量修复项目文件的编码格式、换行符和乱码问题
- 生成详细的检查和修复报告

#### Scenario: 批量检查
**Given**: 项目中有多个文件不符合编码规范
**When**: 运行编码检查脚本
**Then**: 脚本应遍历所有文件，检测出不符合规范的文件，并生成详细报告

#### Scenario: 批量修复
**Given**: 项目中有多个文件不符合编码规范
**When**: 运行编码修复脚本
**Then**: 脚本应自动修复所有不符合规范的文件，生成修复报告

### 2.5 编辑器配置指南

#### Requirement: 提供编辑器配置指南
**ID**: ENC-005
**Priority**: Low
**Type**: Informational
**Scope**: Development environment

提供主流编辑器的配置指南，指导开发者正确设置编辑器的编码和换行符选项，确保新创建的文件符合规范。

#### Scenario: VS Code配置
**Given**: 开发者使用VS Code编辑器
**When**: 按照配置指南设置编辑器
**Then**: VS Code应默认使用UTF-8 with BOM编码和Unix LF换行符保存文件

## 3. 实施计划

### 3.1 工具开发
- 开发文件编码检查脚本（verify_all_files.py）
- 开发文件编码修复脚本（check_and_fix_garbled.py）
- 测试脚本功能和准确性

### 3.2 批量处理
- 运行检查脚本，生成项目文件编码问题报告
- 运行修复脚本，批量修复项目文件编码问题
- 手动验证修复结果
- 重新运行检查脚本，确认所有问题已修复

### 3.3 规范推广
- 编写文件编码规范文档
- 更新项目规则文件，添加编码规范
- 编写编辑器配置指南
- 培训团队成员，确保了解并遵循编码规范

### 3.4 持续保障
- 将编码检查脚本集成到CI/CD流程
- 创建定期检查任务，确保规范持续执行
- 提供本地检查命令，方便开发者使用

## 4. 验证方法

### 4.1 自动化验证
- 运行编码检查脚本，确保所有文件符合规范
- 检查CI/CD流程中的编码检查结果

### 4.2 手动验证
- 随机抽查项目文件，检查编码格式和换行符
- 验证Markdown文档的可读性
- 测试Python脚本的可执行性
- 检查配置文件的有效性

## 5. 例外情况

### 5.1 第三方库和依赖
- 第三方库和依赖的文件不强制要求转换编码
- 但建议在条件允许的情况下，将其转换为符合规范的编码格式

### 5.2 历史遗留文件
- 对于历史遗留的特殊文件，经团队讨论后可例外处理
- 但需在项目文档中记录例外情况和原因

## 6. 术语定义

| 术语 | 定义 |
|------|------|
| UTF-8 | 一种变长的Unicode编码，支持世界上所有的字符 |
| UTF-8 with BOM | 带有字节顺序标记（Byte Order Mark）的UTF-8编码，标记为\xef\xbb\xbf |
| UTF-8 without BOM | 不带有字节顺序标记的UTF-8编码 |
| LF | 换行符（Line Feed），ASCII码为10，表示为\n，Unix系统使用 |
| CRLF | 回车换行符（Carriage Return + Line Feed），表示为\r\n，Windows系统使用 |
| CR | 回车符（Carriage Return），ASCII码为13，表示为\r，早期Mac系统使用 |
| 乱码 | 由于编码错误导致的无法正常显示的字符序列 |

---

**版权所有 © 2025 Sut. 保留所有权利。**