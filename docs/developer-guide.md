# SysMaster-Pro 开发指南



**文档版本**: 1.0.15

**更新日期**: 2025-12-25

**对应应用版本**: 1.0.15



## 1. 项目概述



SysMaster-Pro 是基于 Flutter 开发的 Windows 系统性能优化工具，提供实时性能监控、智能内存清理、系统深度优化等全面的系统维护功能。



### 1.1 核心功能

- **性能监控**: CPU、内存、磁盘、网络等系统资源实时监控

- **系统清理**: 智能内存清理、深度磁盘清理、启动项管理

- **系统优化**: 系统服务优化、网络优化、磁盘空间分析

- **维护功能**: 定时任务、系统维护记录、日志管理



### 1.2 技术栈

| 分类 | 技术/框架 | 版本 |

|------|-----------|------|

| 开发语言 | Dart | 3.0+ |

| UI 框架 | Flutter | 3.0+ |

| 状态管理 | Provider | 6.0+ |

| 图表库 | fl_chart | 1.1.1 |

| 进程管理 | process_run | 1.2.4 |

| 系统信息 | system_info2 | 4.0.0 |

| 测试框架 | Flutter Test | 内置 |



## 2. 开发环境搭建



### 2.1 系统要求

- **操作系统**: Windows 10/11（64位）

- **.NET Framework**: 4.8 或更高版本

- **内存**: 至少 8GB RAM

- **磁盘空间**: 至少 10GB 可用空间



### 2.2 安装步骤



#### 2.2.1 安装 Flutter SDK

1. 从 [Flutter 官网](https://docs.flutter.dev/get-started/install/windows) 下载最新版本的 Flutter SDK

2. 解压到合适的目录（如：`C:\src\flutter`）

3. 配置环境变量：将 Flutter bin 目录添加到 PATH 中

4. 验证安装：运行 `flutter doctor` 命令，确保所有依赖都已安装



#### 2.2.2 安装开发工具

1. **Visual Studio Code**: 安装 Flutter 和 Dart 扩展

2. **Visual Studio 2022**: 安装 "使用 C++ 的桌面开发" 工作负载（用于 Windows 开发）

3. **Git**: 用于版本控制



#### 2.2.3 配置项目

1. 克隆代码仓库：

   ```bash

   git clone https://github.com/sutchan/SysMaster-Pro.git

   cd SysMaster-Pro

   ```



2. 安装项目依赖：

   ```bash

   flutter pub get

   ```



3. 运行项目：

   ```bash

   flutter run -d windows

   ```



## 3. 代码结构



### 3.1 目录结构

```

├─ assets/       # 资源目录（icons/images）

├─ docs/         # 文档目录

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



### 3.2 核心目录说明



#### 3.2.1 lib/models/

存放数据模型类，用于定义应用中的数据结构。

- 每个模型类对应一个功能模块

- 使用 immutable 设计模式

- 包含必要的序列化和反序列化方法



#### 3.2.2 lib/modules/

存放核心功能模块的实现代码。

- 每个模块对应一个功能领域

- 模块间通过接口通信，降低耦合度

- 包含模块的核心业务逻辑



#### 3.2.3 lib/providers/

使用 Provider 进行状态管理。

- 每个功能模块对应一个或多个 Provider

- 遵循单一职责原则

- 提供状态的读取和更新方法



#### 3.2.4 lib/services/

存放服务层代码，处理与外部系统的交互。

- 封装底层 API 调用

- 提供统一的服务接口

- 处理异步操作和错误



#### 3.2.5 lib/widgets/

存放通用 UI 组件。

- 可复用的 UI 元素

- 遵循 Flutter 最佳实践

- 支持主题定制



## 4. 开发流程



### 4.1 分支管理

- **main**: 稳定版本代码

- **develop**: 开发分支

- **feature/xxx**: 功能分支

- **fix/xxx**: 修复分支



### 4.2 开发步骤



1. **创建分支**：从 develop 分支创建新的功能分支或修复分支

2. **编写代码**：按照编码规范编写代码，添加必要的注释

3. **运行测试**：确保所有测试通过

4. **代码审查**：提交 Pull Request，等待代码审查

5. **合并分支**：代码审查通过后，合并到 develop 分支

6. **发布版本**：从 develop 分支合并到 main 分支，打标签发布



### 4.3 提交规范



提交信息格式：`类型: 描述`



支持的类型：

- `feat`: 新功能

- `fix`: 修复bug

- `docs`: 文档更新

- `style`: 代码格式调整

- `refactor`: 代码重构

- `test`: 测试代码

- `chore`: 构建/工具变更



示例：

```

feat: 添加性能监控历史记录功能

fix: 修复内存清理模块的空指针异常

docs: 更新用户指南文档

```



## 5. 编码规范



### 5.1 命名规范

- **文件**: 小驼峰命名（如：`performanceMonitor.dart`）

- **类名**: 大驼峰命名（如：`PerformanceMonitor`）

- **函数/方法**: 小驼峰命名，私有方法以下划线开头

- **变量**: 小驼峰命名，常量全大写加下划线（如：`MAX_RETRY_COUNT`）

- **布尔变量**: `is` 或 `has` 开头（如：`isEnabled`）



### 5.2 代码风格

- 2 空格缩进，每行不超过 80 字符

- 大括号 `{` 不单独换行

- 类和方法必须添加 Dartdoc 注释

- 注释语言使用中文，简洁明了

- 导入顺序：标准库 → 第三方库 → 本地库，按字母排序



### 5.3 Flutter 特有规范

- 优先使用 StatelessWidget，单个 Widget 不超过 200 行

- 使用 `const` 构造函数优化性能

- 优先使用 Provider 进行状态管理

- 使用命名路由，页面跳转使用 `Navigator.pushNamed()`



## 6. 测试规范



### 6.1 测试类型

- **单元测试**: 测试单个函数、类或组件

- **集成测试**: 测试多个模块之间的交互

- **端到端测试**: 测试完整的用户流程



### 6.2 测试覆盖率

- 核心功能模块测试覆盖率不低于 85%

- 新增功能和修复 bug 必须添加对应测试用例



### 6.3 测试执行

- 运行所有测试：`flutter test`

- 运行特定测试文件：`flutter test test/modules/system_cleaner_test.dart`

- 生成测试覆盖率报告：`flutter test --coverage`



## 7. 构建和发布流程



### 7.1 开发构建

```bash

# 运行开发版本

flutter run -d windows



# 构建开发版本

flutter build windows --debug

```



### 7.2 发布构建

```bash

# 构建发布版本

flutter build windows --release



# 构建配置文件版本（用于性能分析）

flutter build windows --profile

```



### 7.3 发布步骤

1. 更新版本号：修改 `pubspec.yaml` 中的 version 字段

2. 更新 CHANGELOG.md：记录版本变更内容

3. 构建发布版本：`flutter build windows --release`

4. 打包安装程序：使用 Inno Setup 或其他打包工具

5. 发布到 GitHub Releases



## 8. 常见问题解答



### 8.1 Flutter 开发环境搭建问题

**问题**: 运行 `flutter doctor` 时出现 "Visual Studio not installed" 错误

**解决方案**: 安装 Visual Studio 2022，并确保安装了 "使用 C++ 的桌面开发" 工作负载



### 8.2 Windows 构建问题

**问题**: 构建 Windows 版本时出现链接错误

**解决方案**: 确保 Visual Studio 安装了正确的 Windows SDK 版本，并且 Flutter SDK 版本与项目兼容



### 8.3 性能问题

**问题**: 应用运行时占用过多内存

**解决方案**: 

1. 避免在 build 方法中创建新对象

2. 及时释放资源，使用 `dispose()` 清理 Stream 和 Timer

3. 使用 `ListView.builder()` 代替 `ListView()` 处理长列表



### 8.4 测试问题

**问题**: 测试用例执行超时

**解决方案**: 

1. 优化测试逻辑，减少测试执行时间

2. 为测试用例添加超时设置

3. 避免在测试中访问真实的系统资源



## 9. 联系方式



如果您在开发过程中遇到任何问题或有任何建议，欢迎通过以下方式联系我们：



- GitHub: [https://github.com/sutchan](https://github.com/sutchan)

- 电子邮件: dev@sysmaster-pro.com



---



© 2025 Sut. All rights reserved.

SysMaster-Pro - Professional Windows System Optimization Tool