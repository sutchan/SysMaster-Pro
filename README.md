# SysMaster-Pro

## 项目简介

SysMaster-Pro 是一个专注于 Windows 系统的专业性能及编码优化工具，提供功能监控、内存清理、系统维护等全面的系统优化功能。本项目采用 Flutter 框架开发，拥有现代化的用户界面和高效的性能表现。

## 主要功能

### 性能监控
- **实时性能监控**：CPU、内存、磁盘、网络等系统资源实时监控
- **性能历史记录**：系统资源使用历史数据可视化
- **性能警报**：可配置的性能阈值警报

### 系统清理
- **内存清理**：智能释放系统内存，优化系统响应速度
- **磁盘清理**：清理临时文件、缓存文件、日志文件等
- **启动项管理**：管理系统启动项，优化开机速度
- **进程管理**：查看和管理系统进程

### 系统优化
- **系统服务优化**：优化系统服务配置
- **网络优化**：网络连接和性能优化
- **磁盘空间分析**：可视化磁盘空间使用情况
- **系统信息监控**：详细的系统硬件和软件信息

### 维护功能
- **定时任务**：可配置的系统维护定时任务
- **系统维护结果**：维护任务执行结果记录
- **日志管理**：系统日志查看和管理

## 技术栈

- **开发框架**：Flutter 3.x
- **开发语言**：Dart
- **目标平台**：Windows 10/11
- **架构设计**：模块化、分层架构
- **状态管理**：Provider/Riverpod
- **UI 设计**：Material Design 3

## 项目结构

```
├── assets/           # 资源目录
│   ├── icons/        # 图标资源
│   └── images/       # 图片资源
├── docs/             # 项目文档
├── lib/              # 主要源代码
│   ├── main.dart     # 应用入口
│   ├── models/       # 数据模型
│   ├── modules/      # 核心功能模块
│   ├── pages/        # 页面组件
│   ├── providers/    # 状态管理
│   ├── screens/      # 完整页面
│   ├── services/     # 服务层
│   ├── utils/        # 工具类
│   └── widgets/      # 通用组件
├── openspec/         # 项目规范文档
├── public/           # 公共资源
├── test/             # 测试代码
│   ├── integration/  # 集成测试
│   └── modules/      # 模块测试
├── CHANGELOG.md      # 版本变更日志
├── LICENSE           # 许可证文件
└── README.md         # 项目说明文档
```

## 安装说明

### 系统要求
- Windows 10 或 Windows 11（64位）
- .NET Framework 4.8 或更高版本
- 至少 4GB 内存
- 至少 100MB 可用磁盘空间

### 下载和安装
1. 从 [GitHub Releases](https://github.com/sutchan/SysMaster-Pro/releases) 下载最新版本的安装包
2. 运行安装程序 `SysMaster-Pro-Setup-vX.X.X.exe`
3. 按照安装向导完成安装
4. 安装完成后，在开始菜单或桌面快捷方式启动应用

## 使用指南

### 首次运行
1. 启动应用后，会自动进行系统初始化检测
2. 查看系统概览页面，了解当前系统状态
3. 根据需要，使用左侧导航菜单访问各个功能模块

### 快速优化
1. 在首页点击 "一键优化" 按钮
2. 系统会自动执行内存清理、临时文件清理等优化操作
3. 查看优化结果报告

### 性能监控
1. 点击左侧导航菜单中的 "性能监控"
2. 查看实时系统资源使用情况
3. 点击 "历史记录" 标签查看历史数据
4. 点击 "设置" 配置性能警报阈值

## 开发指南

### 环境搭建
1. 安装 Flutter SDK 3.x
2. 安装 Visual Studio 2022 或更高版本（用于 Windows 开发）
3. 克隆代码仓库：
   ```bash
   git clone https://github.com/sutchan/SysMaster-Pro.git
   cd SysMaster-Pro
   ```
4. 安装依赖：
   ```bash
   flutter pub get
   ```

### 运行项目
```bash
flutter run -d windows
```

### 构建项目
```bash
flutter build windows
```

## 贡献指南

我们欢迎社区贡献！如果您想为 SysMaster-Pro 项目做出贡献，请遵循以下步骤：

1. Fork 项目仓库
2. 创建功能分支：
   ```bash
   git checkout -b feature/your-feature-name
   ```
3. 提交您的更改：
   ```bash
   git commit -m "[feat] 添加您的功能描述"
   ```
4. 推送到您的 Fork 仓库：
   ```bash
   git push origin feature/your-feature-name
   ```
5. 创建 Pull Request

## 许可证

SysMaster-Pro 项目采用 MIT 许可证。详见 [LICENSE](LICENSE) 文件。

## 联系方式

- **项目地址**：[GitHub](https://github.com/sutchan/SysMaster-Pro)
- **问题反馈**：[GitHub Issues](https://github.com/sutchan/SysMaster-Pro/issues)
- **开发者**：Sut

## 版本历史

详见 [CHANGELOG.md](CHANGELOG.md) 文件。

---

**SysMaster-Pro** - 让您的 Windows 系统更高效、更稳定！
