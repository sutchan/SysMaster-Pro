# SysMaster-Pro 技术栈文档

## 1. 项目概述
SysMaster-Pro 是一个专注于 Windows 系统的专业性能及代码优化工具，提供性能监控、内存清理、系统优化等功能。

## 2. 核心技术栈

### 2.1 基础框架
| 技术 | 版本 | 用途 | 来源 |
|------|------|------|------|
| **Dart** | >=3.0.0 | 开发语言 | [pubspec.yaml:7](pubspec.yaml:7) |
| **Flutter** | >=3.0.0 | 跨平台UI框架 | [pubspec.yaml:10-11](pubspec.yaml:10-11) |
| **Flutter Localizations** | 内置 | 本地化支持 | [pubspec.yaml:12-13](pubspec.yaml:12-13) |

### 2.2 状态管理
| 技术 | 版本 | 用途 | 来源 |
|------|------|------|------|
| **Provider** | ^6.1.0 | 状态管理 | [pubspec.yaml:14](pubspec.yaml:14) |

### 2.3 UI/UX
| 技术 | 版本 | 用途 | 来源 |
|------|------|------|------|
| **Material Design 3** | 内置 | UI设计规范 | [main.dart:75-79](lib/main.dart:75-79) |
| **FL Chart** | ^1.1.1 | 图表可视化 | [pubspec.yaml:21](pubspec.yaml:21) |
| **Window Manager** | ^0.4.2 | 窗口管理 | [pubspec.yaml:22](pubspec.yaml:22) |

### 2.4 数据管理
| 技术 | 版本 | 用途 | 来源 |
|------|------|------|------|
| **Shared Preferences** | ^2.2.2 | 配置数据持久化 | [pubspec.yaml:17](pubspec.yaml:17) |
| **Path Provider** | ^2.1.3 | 文件路径管理 | [pubspec.yaml:16](pubspec.yaml:16) |

### 2.5 网络与通信
| 技术 | 版本 | 用途 | 来源 |
|------|------|------|------|
| **Dio** | ^5.4.3 | HTTP客户端 | [pubspec.yaml:20](pubspec.yaml:20) |
| **URL Launcher** | ^6.2.5 | 链接打开 | [pubspec.yaml:23](pubspec.yaml:23) |

### 2.6 系统交互
| 技术 | 版本 | 用途 | 来源 |
|------|------|------|------|
| **Process Run** | ^1.2.4 | 系统命令执行 | [pubspec.yaml:18](pubspec.yaml:18) |
| **System Info 2** | ^4.0.0 | 系统信息获取 | [pubspec.yaml:19](pubspec.yaml:19) |

### 2.7 开发工具
| 工具 | 版本 | 用途 | 来源 |
|------|------|------|------|
| **Flutter Launcher Icons** | ^0.14.4 | 应用图标生成 | [pubspec.yaml:24](pubspec.yaml:24) |
| **Flutter Lints** | ^6.0.0 | 代码检查 | [pubspec.yaml:29](pubspec.yaml:29) |

## 3. 项目架构

### 3.1 分层架构
```
┌───────────────────────────────────────────────────────────┐
│                     表示层 (UI Layer)                     │
├───────────────────────────────────────────────────────────┤
│  Pages / Screens / Widgets                                │
└───────────────────────────────────────────────────────────┘
                              │
┌──────────────────────────────▼────────────────────────────┐
│                    状态管理层 (State Layer)                │
├───────────────────────────────────────────────────────────┤
│  Provider / ChangeNotifier                               │
└───────────────────────────────────────────────────────────┘
                              │
┌──────────────────────────────▼────────────────────────────┐
│                   业务逻辑层 (Logic Layer)                │
├───────────────────────────────────────────────────────────┤
│  Modules / Services                                       │
└───────────────────────────────────────────────────────────┘
                              │
┌──────────────────────────────▼────────────────────────────┐
│                    数据层 (Data Layer)                    │
├───────────────────────────────────────────────────────────┤
│  Models / SharedPreferences / File Storage                │
└───────────────────────────────────────────────────────────┘
                              │
┌──────────────────────────────▼────────────────────────────┐
│                  系统交互层 (System Layer)                │
├───────────────────────────────────────────────────────────┤
│  Process Run / System Info 2 / Windows API               │
└───────────────────────────────────────────────────────────┘
```

### 3.2 目录结构
```
├── lib/
│   ├── models/          # 数据模型
│   ├── modules/         # 核心功能模块
│   ├── pages/           # 页面组件
│   ├── providers/       # 状态管理
│   ├── screens/         # 完整页面
│   ├── services/        # 服务层
│   ├── utils/           # 工具类
│   ├── widgets/         # 通用组件
│   └── main.dart        # 应用入口
├── test/                # 测试代码
│   ├── modules/         # 模块测试
│   └── integration_test.dart # 集成测试
├── openspec/            # 项目规范文档
├── reports/             # 报告文件
└── pubspec.yaml         # 项目依赖配置
```

## 4. 核心功能模块

### 4.1 性能监控模块
- **功能**: 实时监控CPU、内存、磁盘和网络性能
- **技术**: 使用Windows API（typeperf、wmic）获取性能数据
- **实现**: [lib/modules/performance_monitor.dart](lib/modules/performance_monitor.dart)
- **数据模型**: [lib/models/performance_data.dart](lib/models/performance_data.dart)

### 4.2 进程管理模块
- **功能**: 查看、结束和优先级调整进程
- **技术**: 使用process_run执行系统命令
- **实现**: [lib/modules/process_manager.dart](lib/modules/process_manager.dart)
- **数据模型**: [lib/models/process_info.dart](lib/models/process_info.dart)

### 4.3 内存清理模块
- **功能**: 优化内存使用，回收垃圾内存
- **技术**: 调用Windows API进行内存管理
- **实现**: [lib/modules/memory_cleaner.dart](lib/modules/memory_cleaner.dart)

### 4.4 磁盘空间分析模块
- **功能**: 扫描磁盘空间，分析文件占用
- **技术**: 文件系统操作
- **实现**: [lib/modules/disk_space_analyzer.dart](lib/modules/disk_space_analyzer.dart)
- **数据模型**: [lib/models/disk_info.dart](lib/models/disk_info.dart)

### 4.5 网络监控模块
- **功能**: 监控网络活动，包括上传/下载速度
- **技术**: 使用typeperf获取网络性能计数器
- **实现**: [lib/modules/network_monitor.dart](lib/modules/network_monitor.dart)
- **数据模型**: [lib/models/network_info.dart](lib/models/network_info.dart)

### 4.6 启动项管理模块
- **功能**: 管理系统启动项
- **技术**: 读取Windows注册表
- **实现**: [lib/modules/startup_manager.dart](lib/modules/startup_manager.dart)
- **数据模型**: [lib/models/startup_app.dart](lib/models/startup_app.dart)

### 4.7 系统优化模块
- **功能**: 优化系统设置，提升性能
- **技术**: 修改Windows配置
- **实现**: [lib/modules/system_optimizer.dart](lib/modules/system_optimizer.dart)

### 4.8 日志管理模块
- **功能**: 记录应用日志，支持日志查看
- **技术**: 文件存储
- **实现**: [lib/modules/log_manager.dart](lib/modules/log_manager.dart)

## 5. 状态管理

### 5.1 Provider架构
- 使用MultiProvider统一管理所有状态
- 核心Provider：
  - PerformanceMonitorProvider
  - PerformanceOptimizerProvider
  - ProcessManagerProvider
  - SettingsProvider
  - StartupManagerProvider

### 5.2 数据流
```
System Data → Service → Provider → Widget
```

## 6. 数据持久化

### 6.1 配置数据
- 使用SharedPreferences存储应用配置
- 实现：[lib/services/settings_service.dart](lib/services/settings_service.dart)

### 6.2 日志数据
- 文本文件存储
- 支持日志轮转
- 实现：[lib/modules/log_manager.dart](lib/modules/log_manager.dart)

### 6.3 清理历史
- JSON文件存储
- 实现：[lib/services/cleanup_history_service.dart](lib/services/cleanup_history_service.dart)

## 7. 测试框架

### 7.1 测试类型
- **单元测试**: 测试单个模块或函数
- **集成测试**: 测试模块间交互
- **UI测试**: 测试用户界面

### 7.2 测试结构
```
test/
├── modules/               # 模块测试
│   ├── memory_cleaner_test.dart
│   ├── performance_optimizer_test.dart
│   ├── process_manager_test.dart
│   └── system_cleaner_test.dart
├── integration_test.dart  # 集成测试
└── widget_test.dart       # UI测试
```

### 7.3 测试框架
- **Flutter Test**: 官方测试框架
- **测试覆盖率**: 使用lcov.info生成覆盖率报告

## 8. 开发工具链

### 8.1 开发环境
- **IDE**: Visual Studio Code
- **SDK**: Flutter 3.x + Dart 3.x
- **版本控制**: Git

### 8.2 构建流程
```bash
# 运行应用
flutter run

# 构建发布版本
flutter build windows --release

# 运行测试
flutter test

# 代码格式化
flutter format .

# 分析代码
flutter analyze
```

## 9. 部署方案

### 9.1 部署类型
- **安装程序**: 使用Flutter构建Windows安装包
- **绿色版**: 压缩包形式，解压即可运行

### 9.2 部署目录
```
SysMaster-Pro/
├── sysmaster_pro.exe      # 主程序
├── config/                # 配置文件
├── logs/                  # 日志文件
└── data/                  # 数据文件
```

## 10. 技术栈特点

### 10.1 优势
- **跨平台潜力**: 基于Flutter，可扩展到其他平台
- **高性能**: 使用Dart AOT编译，性能接近原生
- **现代化UI**: 基于Material Design 3，界面美观
- **模块化设计**: 代码结构清晰，便于维护和扩展
- **丰富的依赖生态**: 集成了多种成熟的Flutter库

### 10.2 局限性
- **Windows平台特性依赖**: 大量使用Windows特有API，跨平台移植需要适配
- **系统权限要求**: 部分功能需要管理员权限

## 11. 未来技术规划

### 11.1 技术升级
- **Flutter 4.0**: 跟进最新Flutter版本
- **Riverpod**: 考虑迁移到Riverpod进行状态管理
- **Rust集成**: 核心性能模块使用Rust开发，提高性能

### 11.2 功能扩展
- **远程监控**: 支持远程监控多台设备
- **AI辅助优化**: 引入AI算法，提供智能优化建议
- **容器化部署**: 支持Docker容器化运行

## 12. 依赖关系图

```mermaid
graph TD
    A[Flutter] --> B[Dart]
    A --> C[Material Design 3]
    A --> D[Flutter Localizations]
    A --> E[Provider]
    A --> F[FL Chart]
    A --> G[Window Manager]
    A --> H[Shared Preferences]
    A --> I[Path Provider]
    A --> J[Dio]
    A --> K[URL Launcher]
    L[Performance Monitor] --> M[System Info 2]
    L --> N[Process Run]
    O[Process Manager] --> N
    P[Network Monitor] --> N
    Q[Startup Manager] --> N
    R[Log Manager] --> I
    S[Settings] --> H
    T[Memory Cleaner] --> N
    U[Disk Analyzer] --> I
```

## 13. 总结

SysMaster-Pro采用了现代化的Flutter技术栈，结合Windows原生API，实现了一个功能全面的系统优化工具。其技术架构具有良好的扩展性和可维护性，便于未来功能扩展和平台迁移。

通过模块化设计和分层架构，项目实现了高内聚、低耦合的代码结构，便于开发和测试。同时，丰富的测试用例确保了代码质量和功能稳定性。

该技术栈选择兼顾了开发效率和性能要求，适合构建复杂的桌面应用程序。
