# SysMaster Pro

SysMaster Pro 是一款功能全面的 Windows 专用系统工具，专为 Windows 系统优化设计，使用 Dart/Flutter 开发，旨在帮助用户监控、管理和优化 Windows 系统性能，提供现代化 UI 体验。

**文档版本**: 1.0.0  
**最后更新时间**: 2024-10-21  
**对应应用版本**: 1.0.3

## 主要功能

- **进程管理**：查看、结束和优先级调整，详细监控 CPU 和内存占用。
- **性能监控**：CPU、内存、硬盘和网络使用实时图表，支持 CSV、JSON 和 PDF 格式的性能报告导出功能，提供历史数据回顾。
- **系统信息收集**：获取完整的系统配置和硬件信息，包括 CPU、主板、内存、硬盘等。
- **内存优化**：清理和优化系统内存使用，一键释放占用资源。
- **系统优化**：优化启动项、系统服务和网络设置，提升系统整体性能。
- **系统日志查看**：查看应用程序日志记录，便于故障排查。
- **设置管理**：配置应用程序行为和偏好。
- **维护中心**：集成内存清理、系统优化和性能监控的一站式维护平台。
- **磁盘管理**：监控磁盘使用情况和性能。
- **网络监控**：完整监控网络活动，包括上传/下载速度。

## 技术栈

- **开发语言**：Dart
- **UI 框架**：Flutter 3.35.5
- **状态管理**：Provider、Flutter Riverpod
- **配置存储**：JSON、SharedPreferences
- **窗口管理**：window_manager
- **图表展示**：fl_chart
- **文件操作**：file、path、path_provider
- **系统交互**：process_run、system_info2
- **网络请求**：http

## 项目结构

```
SysMaster-Pro/
├── .gitattributes
├── .gitignore
├── .venv/
├── LICENSE
├── README.en.md
├── README.md              (本文档)
├── assets/                (外部资源文件)
│   ├── config/
│   ├── fonts/
│   ├── icons/
│   └── images/
├── build/                 (构建输出目录)
├── dist/                  (发布分发目录)
│   └── sysmaster_pro.exe
├── docs/                  (项目文档)
│   ├── 01_文档指南/        (文档指南)
│   ├── 02_开发文档/        (开发文档)
│   ├── 03_系统架构/        (系统架构文档)
│   ├── 04_功能模块/        (功能模块文档)
│   ├── 05_技术文档/        (技术文档)
│   ├── 06_安装部署/        (安装部署文档)
│   ├── 07_测试文档/        (测试文档)
│   ├── 08_部署文档/        (部署文档)
│   ├── 09_运维文档/        (运维文档)
│   ├── 10_附录/           (附录)
│   ├── CHANGELOG.md       (版本变更记录)
│   ├── README.en.md       (英文版README)
│   ├── README.md          (本文档)
│   ├── index.md           (文档索引)
│   ├── project_review.md  (项目评估)
│   ├── project_review_report.md (项目评估报告)
│   └── 文档格式规范.md     (文档格式规范)
├── lib/                   (Dart/Flutter 项目代码)
│   ├── config/            (配置文件)
│   │   └── appConfig.dart
│   ├── main.dart          (应用入口)
│   ├── models/            (数据模型)
│   │   ├── cleanupHistory.dart
│   │   ├── maintenanceProgress.dart
│   │   └── systemOptimizer.dart
│   ├── modules/           (功能模块)
│   │   ├── logManager.dart
│   │   ├── maintenanceTask.dart
│   │   ├── maintenance_result.dart
│   │   ├── memoryCleaner.dart
│   │   ├── networkMonitor.dart
│   │   ├── performanceMonitor.dart
│   │   ├── processManager.dart
│   │   ├── systemCleanup.dart
│   │   ├── systemCleanupImpl.dart
│   │   ├── systemCleanupWeb.dart
│   │   ├── systemInfoMonitor.dart
│   │   ├── systemOptimizer.dart
│   │   ├── taskScheduler.dart
│   │   └── task_scheduler.dart
│   ├── pages/             (页面组件)
│   ├── providers/         (状态管理)
│   │   ├── maintenanceExporter.dart
│   │   ├── networkMonitorProvider.dart
│   │   ├── performanceMonitorProvider.dart
│   │   ├── systemMaintenanceProvider.dart
│   │   └── systemOptimizerProvider.dart
│   ├── screens/           (UI屏幕)
│   │   ├── cleanupHistoryScreen.dart
│   │   ├── diskManagerScreen.dart
│   │   ├── logViewerScreen.dart
│   │   ├── memoryOptimizerScreen.dart
│   │   ├── networkMonitorScreen.dart
│   │   ├── processManagerScreen.dart
│   │   ├── serviceManagerScreen.dart
│   │   ├── settingsScreen.dart
│   │   ├── startupManagerScreen.dart
│   │   ├── systemInfoScreen.dart
│   │   ├── systemOptimizerScreen.dart
│   │   └── taskSchedulerScreen.dart
│   ├── services/          (服务组件)
│   │   └── maintenance_task.dart
│   ├── utils/             (工具类)
│   │   ├── configManager.dart
│   │   ├── customProvider.dart
│   │   ├── dateTimeUtil.dart
│   │   ├── deviceUtils.dart
│   │   ├── fileUtil.dart
│   │   ├── permissionUtils.dart
│   │   ├── platformUtils.dart
│   │   ├── platformUtilsWeb.dart
│   │   ├── serviceManagerUtil.dart
│   │   ├── systemMonitorUtil.dart
│   │   ├── systemOptimizerUtil.dart
│   │   ├── systemUtils.dart
│   │   └── webPathProvider.dart
│   └── widgets/           (UI组件)
│       ├── chartWidget.dart
│       ├── customAppBar.dart
│       ├── performanceGauge.dart
│       ├── progressDialog.dart
│       ├── resultCard.dart
│       └── sideNavigation.dart
└── pubspec.yaml           (Flutter依赖)
```

## 如何运行项目

### 安装依赖

1. 确保已安装 Flutter SDK 3.0 或更高版本。
2. 在项目根目录执行 `flutter pub get` 安装依赖。

### 运行开发版本

1. 运行 Windows 版本：`flutter run -d windows`

### 构建发布版本

1. 构建 Windows 版本：`flutter build windows --release`

### Windows 构建要求

Windows 版本构建需要：

- Visual Studio 2022 Community 或更高版本
- 使用 C++的桌面开发工作负载
- Windows SDK 组件

详细构建说明请参考 [安装说明](docs/06_安装部署/安装说明.md) 文档。

## 系统要求

### 运行环境

- Windows 10/11(桌面版)
- 管理员权限 (某些系统操作需要)

### 开发环境

- Flutter 3.0 或更高版本
- Dart 3.0 或更高版本
- Visual Studio 2022(Windows 构建)

## 作者
SutChan

## 许可证

本项目使用 GNU General Public License Version 2 (GPL v2) 开源许可证 - 详细信息请参考 [LICENSE](LICENSE) 文档。
