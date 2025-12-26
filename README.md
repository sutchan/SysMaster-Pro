# SysMaster-Pro

**更新日期**: 2025-12-18
**项目状态**: 开发中
**许可证**: MIT

## 项目简介

SysMaster-Pro 是一个专注于 Windows 系统的专业性能及系统优化工具，提供实时性能监控、智能内存清理、系统深度优化等全面的系统维护功能。本项目采用 Flutter 框架开发，拥有现代化的用户界面和高效的性能表现，旨在为 Windows 用户提供一个直观、强大的系统优化解决方案。

## ✨ 主要功能

### 📊 性能监控
- **实时性能监控**：CPU、内存、磁盘、网络等系统资源实时监控，数据更新间隔可配置
- **性能历史记录**：系统资源使用历史数据可视化，支持多种图表类型（折线图、柱状图）
- **性能警报**：可配置的性能阈值警报，支持声音和通知提醒
- **性能报告**：生成系统性能分析报告，支持导出为 PDF 格式

### 🧹 系统清理
- **智能内存清理**：一键释放系统内存，优化系统响应速度，支持自动清理
- **深度磁盘清理**：清理临时文件、缓存文件、日志文件、冗余文件等，支持自定义清理规则
- **启动项管理**：管理系统启动项，禁用不必要的自启动程序，优化开机速度
- **进程管理**：查看和管理系统进程，支持结束进程、查看进程详情

### ⚡ 系统优化
- **系统服务优化**：优化系统服务配置，禁用不必要的服务，提升系统性能
- **网络优化**：网络适配器和性能优化，支持多种网络环境配置
- **磁盘空间分析**：可视化磁盘空间使用情况，快速定位大文件和文件夹
- **系统信息监控**：详细的系统硬件和软件信息，支持导出系统信息

### 🔧 维护功能
- **定时任务**：可配置的系统维护定时任务，支持多种触发条件
- **系统维护记录**：维护任务执行结果记录，支持查看历史记录
- **日志管理**：系统日志查看和管理，支持日志过滤和搜索

## 🛠️ 技术栈

| 分类            | 技术                | 版本      |
| --------------- | ------------------- | --------- |
| **开发框架**    | Flutter             | 3.x       |
| **开发语言**    | Dart                | 3.x       |
| **目标平台**    | Windows             | 10/11     |
| **架构设计**    | 模块化、分层架构    | -         |
| **状态管理**    | Provider / Riverpod | 6.x / 2.x |
| **UI 设计**     | Material Design 3   | -         |
| **图表库**      | fl_chart            | 0.65.x    |
| **Windows API** | win32               | 5.x       |
| **工具库**      | path_provider       | 2.1.x     |
| **数据存储**    | shared_preferences  | 2.2.x     |
| **进程管理**    | process_run         | 1.1.x     |

## 📸 项目截图

### 主界面
![主界面](https://github.com/sutchan/SysMaster-Pro/blob/main/assets/images/dashboard.png?raw=true)

### 性能监控
![性能监控](https://github.com/sutchan/SysMaster-Pro/blob/main/assets/images/performance_monitor.png?raw=true)

### 系统清理
![系统清理](https://github.com/sutchan/SysMaster-Pro/blob/main/assets/images/system_cleanup.png?raw=true)

### 进程管理
![进程管理](https://github.com/sutchan/SysMaster-Pro/blob/main/assets/images/process_manager.png?raw=true)

## 📁 项目结构

```
├─ assets/           # 资源目录
│   ├─ fonts/        # 字体资源
│   ├─ icons/        # 图标资源（SVG/PNG）
│   └─ images/       # 图片资源
├─ lib/              # 主要源代码
│   ├─ main.dart     # 应用入口
│   ├─ models/       # 数据模型（实体类）
│   ├─ modules/      # 核心功能模块
│   ├─ pages/        # 页面组件
│   ├─ providers/    # 状态管理（Provider/Riverpod）
│   ├─ screens/      # 完整页面
│   ├─ services/     # 服务层（业务逻辑）
│   ├─ utils/        # 工具类和辅助函数
│   └─ widgets/      # 通用 UI 组件
├─ openspec/         # 项目规范文档
│   ├─ changes/      # 变更管理
│   └─ specs/        # 规范文件
├─ test/             # 测试代码
│   ├─ integration/  # 集成测试
│   └─ modules/      # 模块测试
├─ .gitattributes    # Git 属性配置
├─ .metadata         # Flutter 项目元数据
├─ AGENTS.md         # 代理配置
├─ LICENSE           # 许可证文件
├─ README.md         # 项目说明文档
├─ SysMaster-Pro.code-workspace # VS Code 工作区配置
└─ analysis_options.yaml # Dart 分析选项
```

## 📦 安装说明

### 系统要求
- **操作系统**: Windows 10/11（64位）
- **.NET Framework**: 4.8 或更高版本
- **内存**: 至少 4GB RAM
- **磁盘空间**: 至少 100MB 可用磁盘空间
- **CPU**: 支持 SSE2 指令集的处理器

### 下载和安装

1. **下载安装包**
   - 从 [GitHub Releases](https://github.com/sutchan/SysMaster-Pro/releases) 下载最新版本的安装包
   - 文件命名格式：`SysMaster-Pro-Setup-vX.X.X.exe`

2. **运行安装程序**
   - 双击安装程序文件
   - 选择安装语言（支持中英文）
   - 阅读并同意许可证协议
   - 选择安装路径（建议使用默认路径）
   - 选择创建桌面快捷方式
   - 点击 "安装" 按钮开始安装

3. **完成安装**
   - 安装完成后，勾选 "运行 SysMaster-Pro"
   - 点击 "完成" 按钮退出安装向导

### 卸载
- 从 Windows "设置" > "应用" > "应用和功能" 中找到 SysMaster-Pro
- 点击 "卸载" 按钮，按照提示完成卸载

## 🚀 使用指南

### 首次运行
1. 启动应用后，会自动进行系统初始化检测（约 2-3 秒）
2. 进入 **系统概览** 页面，查看当前系统状态和关键指标
3. 熟悉左侧导航菜单，了解各个功能模块的位置

### 核心功能使用

#### 一键优化
1. 在 **系统概览** 页面，点击 "一键优化" 按钮
2. 系统会自动执行以下优化操作：
   - 智能清理内存
   - 清理临时文件
   - 优化系统服务
   - 检查启动项
3. 优化完成后，查看优化结果报告，了解释放的资源和优化效果

#### 性能监控
1. 点击左侧导航菜单中的 "性能监控"
2. 在 **实时监控** 标签页，查看 CPU、内存、磁盘、网络的实时数据
3. 切换到 **历史记录** 标签页，查看过去 24 小时的性能数据
4. 点击 "设置" 按钮，配置性能警报阈值和更新间隔

#### 系统清理
1. 点击左侧导航菜单中的 "系统清理"
2. 选择要清理的项目类型（临时文件、缓存文件、日志文件等）
3. 点击 "扫描" 按钮，等待扫描完成
4. 查看扫描结果，选择要清理的文件
5. 点击 "清理" 按钮，开始清理操作
6. 清理完成后，查看清理报告

### 高级功能

#### 定时任务
1. 点击左侧导航菜单中的 "定时任务"
2. 点击 "添加任务" 按钮
3. 配置任务名称、执行频率、触发条件和执行的操作
4. 保存任务，系统会按照配置自动执行

#### 系统信息导出
1. 点击左侧导航菜单中的 "系统信息"
2. 查看系统硬件和软件信息
3. 点击 "导出" 按钮，选择导出格式（文本/JSON）
4. 选择保存路径，完成导出

## 🛠️ 开发指南

### 环境搭建

1. **安装 Flutter SDK**
   - 从 [Flutter 官网](https://docs.flutter.dev/get-started/install/windows) 下载 Flutter SDK 3.x
   - 解压到合适的目录（如：`C:\src\flutter`）
   - 配置环境变量：将 Flutter bin 目录添加到 PATH 中

2. **安装开发工具**
   - **Visual Studio Code**: 安装 Flutter 和 Dart 扩展
   - **Visual Studio 2022**: 安装 "使用 C++ 的桌面开发" 工作负载（用于 Windows 开发）

3. **克隆代码仓库**
   ```bash
   git clone https://github.com/sutchan/SysMaster-Pro.git
   cd SysMaster-Pro
   ```

4. **安装依赖**
   ```bash
   # 安装项目依赖
   flutter pub get

   # 安装开发依赖（可选）
   flutter pub get --dev
   ```

### 运行和构建

#### 运行项目
```bash
# 运行 Windows 版本
flutter run -d windows

# 运行调试模式
flutter run -d windows --debug

# 运行发布模式
flutter run -d windows --release
```

#### 构建项目
```bash
# 构建 Windows 发布版本
flutter build windows --release

# 构建 Windows 调试版本
flutter build windows --debug

# 构建 Windows 配置文件版本
flutter build windows --profile
```

### 代码规范

- 遵循 [Dart 代码规范](https://dart.dev/guides/language/effective-dart)
- 使用 `flutter format .` 格式化代码
- 使用 `flutter analyze` 分析代码
- 核心模块测试覆盖率目标：> 80%

## 🤝 贡献指南

我们欢迎社区贡献！如果您想为 SysMaster-Pro 项目做出贡献，请遵循以下步骤：

### 贡献流程

1. **Fork 仓库**
   - 访问 [GitHub 仓库](https://github.com/sutchan/SysMaster-Pro)
   - 点击 "Fork" 按钮，创建自己的 Fork

2. **创建分支**
   ```bash
   # 克隆 Fork 仓库
   git clone https://github.com/your-username/SysMaster-Pro.git
   cd SysMaster-Pro

   # 创建功能分支
   git checkout -b feature/your-feature-name
   ```

3. **开发和测试**
   - 实现功能或修复 bug
   - 编写或更新测试用例
   - 确保所有测试通过：`flutter test`
   - 确保代码格式正确：`flutter format .`
   - 确保代码分析通过：`flutter analyze`

4. **提交更改**
   - 提交信息格式：`类型: 简短描述`
   - 支持的类型：`feat`(新功能)、`fix`(修复bug)、`docs`(文档更新)、`style`(代码格式)、`refactor`(重构)、`test`(测试)、`chore`(构建/工具)
   - 示例：`feat: 添加性能监控历史记录功能`

5. **推送分支**
   ```bash
   git push origin feature/your-feature-name
   ```

6. **创建 Pull Request**
   - 访问原仓库
   - 点击 "Compare & pull request" 按钮
   - 填写 PR 标题和描述
   - 点击 "Create pull request" 按钮

### 代码审查

- 所有 Pull Request 都需要经过代码审查
- 审查内容包括：代码质量、功能实现、测试覆盖率、代码规范等
- 请耐心等待审查结果，根据反馈进行修改

## 📄 许可证

SysMaster-Pro 项目采用 **MIT 许可证**，详见 [LICENSE](LICENSE) 文件。

## 📞 联系方式

- **项目地址**：[GitHub](https://github.com/sutchan/SysMaster-Pro)
- **问题反馈**：[GitHub Issues](https://github.com/sutchan/SysMaster-Pro/issues)（优先）
- **讨论社区**：[GitHub Discussions](https://github.com/sutchan/SysMaster-Pro/discussions)
- **开发者**：Sut

## 📋 版本历史

详见 [CHANGELOG.md](CHANGELOG.md) 文件，包含所有版本的详细变更记录。

## 🙏 致谢

感谢所有为 SysMaster-Pro 项目做出贡献的开发者和用户！

---

**SysMaster-Pro** - 让您的 Windows 系统更高效、更稳定！

**✨ 开源不易，感谢您的支持！**
