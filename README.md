# SysMaster Pro

SysMaster Pro 是一款功能全面的Windows系统工具，使用Dart/Flutter开发，旨在帮助用户监控、管理和优化Windows系统性能，提供现代化UI体验。

## 主要功能

-   **进程管理**：查看、结束和优先级调整。
-   **性能监控**：CPU、内存、磁盘和网络使用率实时监控，支持CSV、JSON和PDF格式的性能报告导出功能。
-   **系统信息收集**：获取详细的系统硬件和软件信息。
-   **内存优化**：清理和优化系统内存使用。
-   **系统优化**：优化启动项、系统服务和网络设置。
-   **系统日志查看**：查看应用程序日志记录。
-   **设置管理**：配置应用程序行为和偏好。
-   **维护中心**：集成内存清理、系统优化和性能监控的一站式维护平台。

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
├── docs/                  (项目文档)
├── lib/                   (Dart/Flutter 项目代码)
│   ├── main.dart
│   ├── models/
│   │   └── app_config.dart
│   ├── modules/
│   │   ├── log_manager.dart
│   │   ├── memory_cleaner.dart
│   │   ├── performance_monitor.dart
│   │   ├── process_manager.dart
│   │   ├── system_cleanup.dart
│   │   ├── system_optimizer.dart
│   │   ├── system_maintenance_provider.dart
│   │   └── system_maintenance_scheduler.dart
│   ├── pages/
│   │   └── maintenance_center_page.dart
│   ├── screens/
│   │   ├── disk_manager_screen.dart
│   │   ├── home_screen.dart
│   │   ├── log_viewer_screen.dart
│   │   ├── memory_optimizer_screen.dart
│   │   ├── network_monitor_screen.dart
│   │   ├── process_manager_screen.dart
│   │   ├── settings_screen.dart
│   │   └── system_optimizer_screen.dart
│   ├── services/
│   └── utils/
│       ├── config_manager.dart
│       ├── date_time_util.dart
│       ├── device_utils.dart
│       ├── file_util.dart
│       ├── system_monitor_util.dart
│       └── system_optimizer_util.dart
│   └── widgets/
│       ├── performance_gauge.dart
│       ├── progress_dialog.dart
│       └── result_card.dart
├── pubspec.yaml
└── 构建脚本/               (各种构建和调试脚本)
    ├── build_minimal_version.bat
    ├── check_app.ps1
    ├── check_dll.ps1
    ├── debug_app.ps1
    ├── detailed_debug.ps1
    ├── fixed_debug.ps1
    ├── find_unused_files.ps1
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

### 构建发布版本
1.  构建 Windows 版本：`flutter build windows --release`

## 系统要求

- Windows 10/11
- Flutter 3.0 或更高版本（用于开发）
- 管理员权限（某些操作需要）

## 作者

SutChan

## 许可证

本项目采用 GNU General Public License Version 2 (GPL v2) 开源许可证 - 详细信息请参阅 [LICENSE](LICENSE) 文件。