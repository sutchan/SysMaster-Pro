# SysMaster Pro

**文档版本**: 1.0.6
**更新日期**: 2025-11-28
**对应应用版本**: 1.0.6

SysMaster Pro 是一款功能全面的 Windows 专用系统工具，专为 Windows 系统优化设计，使用 Dart/Flutter 开发，旨在帮助用户监控、管理和优化 Windows 系统性能，提供现代化 UI 体验。

## 主要功能

- **进程管理**: 查看、结束和优先级调整，详细监控 CPU 和内存使用。
- **性能监控**: CPU、内存、磁盘和网络使用实时图表，支持 CSV、JSON 和 PDF 格式的性能报告导出功能，提供历史数据回顾。
- **系统清理**: 清理系统临时文件和缓存，扫描磁盘空间。
- **系统信息监控**: 获取完整的系统配置和硬件信息，包括 CPU、主板、内存、磁盘等。
- **系统优化**: 优化启动项、系统服务和网络设置，提升系统整体性能。
- **网络监控**: 完整监控网络活动，包括上传/下载速度。
- **定时任务**: 定时任务和计划维护管理。
- **日志管理**: 查看应用程序日志记录，便于故障排查。
- **维护任务**: 系统维护任务管理，整合各项优化功能。
- **设置管理**: 配置应用程序运行和偏好。

## 技术栈

- **开发语言**: Dart
- **UI 框架**: Flutter 3.35.5
- **状态管理**: Provider、Flutter Riverpod
- **配置存储**: JSON、SharedPreferences
- **窗口管理**: window_manager
- **图表显示**: fl_chart
- **文件操作**: file、path、path_provider
- **系统交互**: process_run、system_info2
- **网络请求**: http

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
├── lib/                   (Dart/Flutter 项目代码)
│   ├── config/            (配置文件)
│   ├── main.dart          (应用入口)
│   ├── models/            (数据模型)
│   ├── modules/           (功能模块)
│   ├── pages/             (页面组件)
│   ├── providers/         (状态管理)
│   ├── screens/           (UI 屏幕)
│   ├── services/          (服务层)
│   ├── utils/             (工具类)
│   └── widgets/           (UI 组件)
└── pubspec.yaml           (Flutter 配置文件)
```

## 文档结构

```
docs/
├── README.md                    (本文档)
├── CHANGELOG.md                 (版本更新记录)
├── 01_文档指南/                 (文档指南)
├── 02_开发文档/                 (开发文档)
├── 03_系统架构/                 (系统架构文档)
├── 04_功能模块/                 (功能模块文档)
├── 05_技术文档/                 (技术文档)
├── 06_安装部署/                 (安装部署文档)
└── index.md                    (文档索引)
```

## 如何运行项目

### 安装依赖

1. 确保已安装 Flutter SDK 3.0 或更高版本
2. 在项目根目录执行 `flutter pub get` 安装依赖

### 运行开发版本

1. 运行 Windows 版本：`flutter run -d windows`

### 构建发布版本

1. 构建 Windows 版本：`flutter build windows --release`

### Windows 构建要求

Windows 版本构建需要：

- Visual Studio 2022 Community 或更高版本
- 使用 C++的桌面开发工作负载
- Windows SDK 组件

详细构建说明请参考 [安装说明](06_安装部署/安装说明.md) 文档。

## 系统要求

### 运行环境

- Windows 10/11(桌面版)
- 管理员权限(某些系统操作需要)

### 开发环境

- Flutter 3.0 或更高版本
- Dart 3.0 或更高版本
- Visual Studio 2022(Windows 构建)

更多开发环境配置信息请参考 [开发环境搭建](05_技术文档/开发环境搭建.md)。

## 相关文档

- [系统架构设计](03_系统架构/README.md) - 了解系统整体架构
- [开发规范](02_开发文档/开发规范.md) - 了解项目开发规范
- [测试策略与方法](05_技术文档/测试策略与方法.md) - 了解测试方法

## 作者

SutChan

## 许可证

本项目使用 GNU General Public License Version 2 (GPL v2) 开源许可证 - 详细信息请参考 [LICENSE](LICENSE) 文档。