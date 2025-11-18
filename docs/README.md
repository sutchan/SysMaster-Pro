# SysMaster Pro

SysMaster Pro 是一款功能全面的 Windows 专用系统工具，专为 Windows 系统优化设计，使用 Dart/Flutter 开发，旨在帮助用户监控、管理和优化 Windows 系统性能，提供现代化 UI 体验。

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
├── .metadata
├── App.config
├── LICENSE
├── README.en.md
├── README.md              (本文档)
├── analysis_options.yaml
├── assets/                (外部资源文件)
├── build/                 (构建输出目录)
├── dist/                  (发布分发目录)
├── docs/                  (项目文档)
│   ├── 01_项目概述/        (项目概述文档)
│   ├── 02_系统架构/        (系统架构文档)
│   ├── 03_功能模块/        (功能模块文档)
│   ├── 04_开发指南/        (开发指南文档)
│   ├── 05_API文档/         (API文档)
│   ├── 06_测试文档/        (测试文档)
│   ├── 07_用户手册/        (用户手册文档)
│   ├── 08_部署文档/        (部署文档)
│   ├── 09_故障排除/        (故障排除文档)
│   ├── 10_版本历史/        (版本历史文档)
│   ├── 11_项目管理/        (项目管理文档)
│   ├── modules/           (模块详细文档)
│   └── 规范/              (规范文档)
├── lib/                   (Dart/Flutter 项目代码)
│   ├── main.dart          (应用入口)
│   ├── models/            (数据模型)
│   ├── modules/           (功能模块)
│   ├── pages/             (页面组件)
│   ├── providers/         (状态管理)
│   ├── screens/           (UI屏幕)
│   ├── services/          (服务组件)
│   ├── utils/             (工具类)
│   └── widgets/           (UI组件)
├── pubspec.yaml           (Flutter依赖)
├── run_as_admin.bat       (管理员权限运行脚本)
├── src/                   (其他源代码)
└── test/                  (测试文件)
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

详细构建说明请参考 [构建指南](docs/08_部署文档/构建指南.md) 文档。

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
