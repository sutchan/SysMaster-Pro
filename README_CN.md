# SysMaster-Pro

**更新日期**: 2026-05-05
**版本**: v1.4.0
**项目状态**: 开发中
**许可证**: MIT

## 项目简介

SysMaster-Pro 是一个专业的 Windows 系统性能和优化工具，使用 Flutter 开发。它提供全面的系统监控、内存清理、磁盘管理、进程管理、网络监控和系统优化功能，采用现代化的 Material Design 3 UI 设计。

## 主要功能

### 性能监控
- **实时性能监控**：CPU、内存、磁盘、网络等系统资源实时监控，支持配置更新间隔
- **性能历史记录**：系统资源使用趋势数据可视化，支持多种图表类型
- **性能告警**：可配置的性能阈值提醒，支持声音和通知提醒
- **性能报告**：生成系统性能分析报告，支持多种格式导出

### 系统清理
- **智能内存清理**：一键释放系统内存，优化系统响应速度，支持自动清理
- **深度磁盘清理**：清理临时文件、缓存文件、日志文件、垃圾文件，支持自定义清理规则
- **启动项管理**：管理系统启动项，禁用不需要的自启动程序，优化启动速度
- **进程管理**：查看和管理系统进程，支持结束进程、查看进程详情

### 系统优化
- **系统服务优化**：优化系统服务配置，禁用不必要的服务，提升系统性能
- **网络优化**：网络适配器和性能优化，支持多种网络环境配置
- **磁盘空间分析**：可视化磁盘空间使用情况，快速定位大文件和文件夹
- **系统信息监控**：详细的系统配置和硬件信息，支持导出系统信息

### 维护功能
- **定时任务**：可配置的系统维护定时任务，支持多种触发条件
- **系统维护记录**：维护操作结果记录，支持查看历史记录
- **日志管理**：系统日志查看和管理，支持日志过滤和搜索

## 技术栈

| 技术类别 | 技术 | 版本 |
|---------|------|------|
| **开发框架** | Flutter | 3.x |
| **开发语言** | Dart | 3.x |
| **目标平台** | Windows | 10/11 |
| **状态管理** | Provider | 6.x |
| **UI 设计** | Material Design 3 | - |
| **图表库** | fl_chart | 1.1.x |
| **数据存储** | shared_preferences | 2.x |
| **进程管理** | process_run | 1.2.x |
| **窗口管理** | window_manager | 0.4.x |

## 项目结构

```
├─ assets/           # 资源目录
│  ├─ fonts/        # 字体资源
│  ├─ icons/         # 图标资源
│  └─ images/        # 图片资源
├─ data/             # 数据存储目录
├─ docs/             # 项目文档
├─ lib/              # 主要源代码
│  ├─ main.dart      # 应用入口
│  ├─ l10n/          # 国际化配置
│  ├─ models/        # 数据模型
│  ├─ modules/       # 核心功能模块
│  ├─ providers/     # 状态管理
│  ├─ screens/       # 页面组件
│  ├─ services/      # 服务层
│  ├─ utils/         # 工具类
│  └─ widgets/       # 通用 UI 组件
├─ openspec/         # 项目规范文档
├─ scripts/          # 脚本文件
├─ test/             # 测试代码
├─ pubspec.yaml      # 项目依赖
└─ CHANGELOG.md      # 版本更新日志
```

## 安装说明

### 系统要求

- **操作系统**: Windows 10/11（64位）
- **.NET Framework**: 4.8 或更高版本
- **内存**: 至少 4GB RAM
- **磁盘空间**: 至少 100MB 可用磁盘空间

### 开发环境搭建

1. **安装 Flutter SDK**
   ```bash
   # 从 https://flutter.dev 下载 Flutter SDK 3.x
   # 解压到合适目录（如：c:\flutter）
   # 配置环境变量
   ```

2. **安装开发工具**
   - **Visual Studio Code**: 安装 Flutter 和 Dart 扩展
   - **Visual Studio 2022**: 安装 "使用 C++ 的桌面开发" 工作负载

3. **克隆代码仓库**
   ```bash
   git clone https://github.com/sutchan/SysMaster-Pro.git
   cd SysMaster-Pro
   ```

4. **安装依赖**
   ```bash
   flutter pub get
   ```

### 运行和构建

```bash
# 运行 Windows 版本
flutter run -d windows

# 构建发布版本
flutter build windows --release
```

## 代码规范

- 遵循 [Dart 代码规范](https://dart.dev/guides/language/effective-dart)
- 使用 `flutter format .` 格式化代码
- 使用 `flutter analyze` 分析代码
- 核心模块测试覆盖率目标：> 85%

## 贡献指南

我们欢迎社区贡献。请遵循以下步骤：

1. Fork 仓库
2. 创建功能分支：`git checkout -b feature/your-feature-name`
3. 实现功能或修复问题，添加测试
4. 运行测试：`flutter test`
5. 格式化代码：`flutter format .`
6. 分析代码：`flutter analyze`
7. 提交更改并推送
8. 创建 Pull Request

## 许可证

SysMaster-Pro 项目使用 MIT 许可证，详见 [LICENSE](LICENSE) 文件。

## 版本历史

详见 [CHANGELOG.md](CHANGELOG.md) 文件，包含所有版本的详细变更记录。

## 联系方式

- **项目地址**: [GitHub](https://github.com/sutchan/SysMaster-Pro)
- **问题反馈**: [GitHub Issues](https://github.com/sutchan/SysMaster-Pro/issues)
- **开发者**: Sut

---

**SysMaster-Pro** - 让您的 Windows 系统更高效、更稳定！
