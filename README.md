# SysMaster Pro

SysMaster Pro 是一款功能全面的系统工具，使用Dart/Flutter开发，旨在帮助用户监控、管理和优化系统性能，提供跨平台支持和现代化UI体验。

## 主要功能

-   **进程管理**：查看、结束和优先级调整。
-   **性能监控**：CPU、内存、磁盘和网络使用率实时监控。
-   **系统信息收集**：获取详细的系统硬件和软件信息。
-   **内存优化**：清理和优化系统内存使用。
-   **系统日志查看**：查看应用程序日志记录。
-   **设置管理**：配置应用程序行为和偏好。

## 技术栈

-   **开发语言**：Dart
-   **UI 框架**：Flutter
-   **配置存储**：JSON
-   **窗口管理**：window_manager
-   **屏幕信息**：screen_retriever

## 项目结构

```
SysMaster-Pro/
├── .gitattributes
├── .gitignore
├── .metadata
├── App.config
├── LICENSE
├── README.build.md
├── README.en.md
├── README.md              (此文件)
├── analysis_options.yaml
├── build/                 (构建输出目录)
├── dist/                  (发布分发目录)
├── lib/                   (Dart/Flutter 项目代码)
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
│       ├── base_config_manager.dart
│       ├── config_manager.dart
│       ├── error_handler.dart
│       ├── file_util.dart
│       ├── security_util.dart
│       ├── system_info_util.dart
│       ├── system_monitor_util.dart
│       ├── system_status_reporter.dart
│       └── version_manager.dart
├── pubspec.yaml
├── test/                  (测试代码)
└── 构建脚本/               (各种构建和调试脚本)
    ├── build_minimal_version.bat
    ├── check_app.ps1
    ├── check_dll.ps1
    ├── debug_app.ps1
    ├── detailed_debug.ps1
    ├── fixed_debug.ps1
    ├── run_as_admin.bat
    ├── simple_build_minimal.bat
    ├── simple_debug.bat
    ├── test_app.ps1
    ├── test_fix.bat
    └── test_fix2.bat
```

## 如何运行项目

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

## 许可证

本项目采用 GNU General Public License Version 2 (GPL v2) 开源许可证 - 详细信息请参阅 [LICENSE](LICENSE) 文件。