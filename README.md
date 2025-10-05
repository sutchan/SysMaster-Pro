# SysMaster Pro

SysMaster Pro 是一款功能全面的 Windows 系统工具，旨在帮助用户监控、管理和优化系统性能。该项目包含两个实现版本：C#/.NET 版本（专注于 Windows 优化）和 Dart/Flutter 版本（提供跨平台支持和现代化 UI）。

## 主要功能

-   **进程管理**：查看、结束和优先级调整。
-   **性能监控**：CPU、内存、磁盘和网络使用率实时监控。
-   **网络代理设置**：快速配置系统代理。
-   **内存释放**：优化系统内存使用。

## 技术栈

### C#/.NET 版本

-   **UI 框架**：WinForms
-   **.NET 版本**：.NET 6
-   **图表控件**：LiveCharts2
-   **配置存储**：JSON

### Dart/Flutter 版本

-   **开发语言**：Dart
-   **UI 框架**：Flutter
-   **状态管理**：Provider
-   **配置存储**：JSON

## 项目结构

```
SysMaster-Pro/
├── .gitattributes
├── .gitignore
├── .metadata
├── App.config
├── AppCore.cs
├── Program.cs
├── README.md              (此文件)
├── Modules/                (C#核心功能模块)
│   ├── LogManager.cs
│   ├── MemoryCleaner.cs
│   ├── PerformanceMonitor.cs
│   ├── ProcessDetailsDialog.cs
│   ├── ProcessManager.cs
│   ├── ProxyManager.cs
│   ├── SystemInfoMonitor.cs
│   ├── SystemInfoTypes.cs
│   └── SystemOptimizer.cs
├── lib/                    (Dart/Flutter 项目代码)
│   ├── app_core.dart
│   ├── main.dart
│   ├── models/
│   │   └── app_config.dart
│   ├── modules/
│   │   ├── log_manager.dart
│   │   ├── memory_cleaner.dart
│   │   ├── performance_chart.dart
│   │   ├── performance_monitor.dart
│   │   ├── process_manager.dart
│   │   ├── system_info_monitor.dart
│   │   └── system_optimizer.dart
│   ├── screens/
│   │   ├── log_viewer_screen.dart
│   │   └── settings_screen.dart
│   ├── services/
│   │   └── window_manager.dart
│   └── utils/
│       ├── config_manager.dart
│       ├── error_handler.dart
│       ├── file_util.dart
│       ├── security_util.dart
│       ├── system_info_util.dart
│       ├── system_monitor_util.dart
│       ├── system_status_reporter.dart
│       └── version_manager.dart
├── android/                (Android平台支持)
├── web/                    (Web平台支持)
├── linux/                  (Linux平台支持)
├── macos/                  (macOS平台支持)
├── windows/                (Windows平台支持)
├── docs/                   (项目文档)
│   ├── 6A_Code_Review.md
│   ├── 6A_Project_Review.md
│   ├── 6A_Workflow_Document.md
│   ├── ALIGNMENT_进程管理模块改进.md
│   ├── DESIGN_进程管理模块改进.md
│   ├── SysMasterPro开发文档.md
│   ├── TASKS_进程管理模块改进.md
│   ├── UI设计建议_6A文档.md
│   └── 重构记录.md
└── SysMaster-Pro.sln
```

## 如何运行 (C#/.NET 版本)

1.  使用 Visual Studio 2022 或更高版本打开 `SysMaster-Pro.sln`。
2.  选择 `Release` 配置和 `Any CPU` 平台。
3.  构建项目。
4.  运行 `SysMaster-Pro.exe` 文件。

## 如何运行 (Dart/Flutter 版本)

### 安装依赖
1.  确保已安装 Flutter SDK。
2.  在项目根目录运行 `flutter pub get` 安装依赖。

### 运行开发版本
1.  运行 `flutter run -d windows` 启动 Windows 版本
2.  运行 `flutter run -d chrome` 启动 Web 版本
3.  在对应平台运行 `flutter run` 启动其他平台版本

### 构建发布版本
1.  构建 Windows 版本：`flutter build windows`
2.  构建 Web 版本：`flutter build web`
3.  在对应平台构建其他版本：`flutter build <platform>`

> 注意：Linux 和 macOS 版本需要在相应的操作系统上构建

## 作者

SutChan