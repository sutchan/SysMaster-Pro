<div align="center">
  <img src="Icons/AppIcon.ico" alt="SysMaster Pro Logo" width="120" />
  <h1>SysMaster Pro</h1>
  <p>强大的系统管理与优化工具</p>
</div>

[中文](README.md) | [English](README.en.md)

## 简介

SysMaster Pro 是一款功能全面的 Windows 系统工具，旨在帮助用户监控、管理和优化系统性能。通过直观的界面和强大的功能，它为普通用户和 IT 专业人员提供了必要的工具，以保持系统运行在最佳状态。

## 主要功能

- **进程管理**：查看、监控和控制正在运行的进程，提供有关 CPU 和内存使用情况的详细信息。
- **性能监控**：实时监控 CPU、内存、磁盘和网络性能，并跟踪历史数据。
- **代理设置**：轻松配置和管理系统代理设置，并具有测试功能。
- **内存优化**：清理和优化系统内存以提高性能。
- **系统信息收集**：收集并显示完整的系统信息，包括硬件、软件、网络和操作系统详情。

## 系统要求

- Windows 10/11
- .NET Framework 4.8 或更高版本
- 管理员权限（某些操作需要）

## 安装

1. 从[发布页面](https://github.com/SutChan/SysMaster-Pro/releases)下载最新版本
2. 运行安装程序并按照屏幕上的说明进行操作
3. 从开始菜单或桌面快捷方式启动 SysMaster Pro

## 使用方法

### 进程管理
- 查看所有正在运行的进程及其详细信息，包括 CPU 使用率、内存占用、线程数等
- 按 CPU 使用率、内存使用率或名称排序进程，快速识别资源占用高的程序
- 终止无响应的进程，释放系统资源
- 调整进程优先级，优化系统资源分配

### 性能监控
- 监控实时 CPU 和内存使用情况，以图表形式直观展示
- 跟踪磁盘读/写速率，监控存储性能
- 监控网络活动，包括上传/下载速度
- 查看历史性能数据，分析系统性能趋势

### 代理设置
- 一键启用/禁用系统代理
- 配置代理服务器地址、端口、用户名和密码
- 设置代理绕过地址，指定不需要通过代理访问的网站
- 测试代理连接，确保代理设置正确无误

### 内存优化
- 查看内存使用统计信息，了解系统内存状态
- 一键清理系统内存，释放被占用的内存资源
- 按进程监控内存使用情况，识别内存占用大户

### 系统信息收集
- 获取完整的系统信息，包括操作系统、硬件、软件和网络信息
- 显示 CPU、主板、内存、硬盘等硬件详情
- 查看已安装软件列表
- 显示网络适配器和连接信息

## 技术架构

SysMaster Pro 采用模块化设计，主要包含以下模块：

- **Core**：核心功能模块，负责协调各个子模块的工作
- **UI**：用户界面模块，提供直观的操作界面
- **Modules**：功能模块集合，包含：
  - ProcessManager：进程管理功能
  - PerformanceMonitor：性能监控功能
  - MemoryCleaner：内存优化功能
  - ProxyManager：代理设置功能
  - SystemInfoMonitor：系统信息收集功能
- **Utils**：工具类模块，提供通用功能支持

## 贡献指南

我们欢迎社区成员贡献代码和想法！如果您想为项目做出贡献，请按照以下步骤：

1. Fork 本仓库
2. 创建您的功能分支 (`git checkout -b feature/AmazingFeature`)
3. 提交您的更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 开启一个 Pull Request

## 许可证

本项目采用 GNU 通用公共许可证第 2 版（GPL v2）- 详情请参阅 [LICENSE](LICENSE) 文件。

## 联系方式

如果您有任何问题、建议或反馈，请通过以下方式联系我们：
- GitHub Issues：[https://github.com/SutChan/SysMaster-Pro/issues](https://github.com/SutChan/SysMaster-Pro/issues)

## 致谢

感谢所有为这个项目做出贡献的开发者和用户！

---

<div align="center">
  <p>© 2025 SutChan. 保留所有权利。</p>
</div>