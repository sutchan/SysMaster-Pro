# SysMaster-Pro

**更新日期**: 2025-12-30
**项目状态 \*寮 € 开发中
**许可证:\* MIT

## 项目简介

SysMaster-Pro 是一个专注于 ows 绯荤粺鐨系统的专业性能和代码优化工具，提供性能监控、内存清理、系统优化等功能。本项目使用婄 € 鍙戯紝鎷ユ湁鐜框架开发，是一个特色鲜明、单元测试完善的综合优化工具。

## ✨ 主要功能

### 📊 性能监控

- \*\*实时性能监控锛欳：C 佸唴、内存、磁盘、网络等系统资源实时监控，数据更新间隔可配置
- \*\*性能历史记录锛氱：系统资源使用趋势数据可视化，支持多种图表类型（折线图、热力图）
- \*\*性能告警锛氬：可配置的性能阈值提醒，支持声音和通知提醒
- \*\*性能报告锛氱：生成系统性能分析报告，支持导出为兘紡格式

### 🧹Ч 系统清理

- **智能内存清理**：一键释放系统内存，优化系统响应速度，支持自动清理
- **深度磁盘清理**：清理临时文件、缓存文件、日志文件、垃圾文件等，支持自定义清理规则
- \*\*启动项管理鍚嗙：管理系统启动项，禁用不需要的自启动程序，优化启动速度
- \*\*进程管理锛氭：查看和管理系统进程，支持结束进程、查看进程详情

### ⚡ 系统优化

- **系统服务优化**：优化系统服务配置，禁用不必要的服务，提升系统性能
- **网络优化**：网络适配器和性能优化，支持多种网络环境配置
- **磁盘空间分析**：可视化磁盘空间使用情况，快速定位大文件和文件夹
- \*\*系统信息监控锛氳：详细的系统配置和硬件信息，支持导出系统信息

### 🛠️ 维护功能

- **定时任务**：可配置的系统维护定时任务，支持多种触发条件
- **系统维护记录**：维护操作结果记录，支持查看历史记录
- **日志管理**：系统日志查看和管理，支持日志过滤和搜索

## 🛠️€ 技术栈

| 类别 技术                     | 鐗堟湰       | 版本 |
| ----------------------------- | ------------ | ---- |
| **开发框架**鍙 ter            | 3.x          |
| \*\*开发语言 Dart             | 3.x          |
| \*\*目标平台                  | dows         | 10/  |
| \*_状态管理_                  | 鍖栥 er      | 6.x  |
| \*_UI 设计_                   | ial Design 3 | -    |
| **图表库**                    | hart         | 1.1. |
| **工具库**                    | \_provider   | 2.3. |
| **数据存储** ared_preferences | 2.           |
| \*\*进程管理                  | cess_run     | 1.2  |
| **窗口管理** ndow_manager     | 0.           |
| **屏幕获取**绱 een_retriever  | 0.2          |
| **图像处理** age              | 4.           |

## 📱 项目截图

### 主界面

![主界面]https://github.com/sutchan/SysMaster-Pro/blob/main/assets/images/dashboard.png?raw=true)

### 性能监控

![性能监控](https://github.com/sutchan/SysMaster-Pro/blob/main/assets/images/performance_monitor.png?raw=true)

### 系统清理

![系统清理](https://github.com/sutchan/SysMaster-Pro/blob/main/assets/images/system_cleanup.png?raw=true)

### 进程管理

![进程管理](https://github.com/sutchan/SysMaster-Pro/blob/main/assets/images/process_manager.png?raw=true)

## 📁 项目结构

```
├─ assets/           # 资源目录
│  ├─ fonts/        # 字体资源
│  ├─ icons/        # 图标资源（SVG/PNG）
│  └─ images/       # 图片资源
├─ lib/              # 主要源代码
│  ├─ main.dart     # 应用入口
│  ├─ models/       # 数据模型（实体类）
│  ├─ modules/      # 核心功能模块
│  ├─ pages/        # 页面组件
│  ├─ providers/    # 状态管理（Provider/Riverpod）
│  ├─ screens/      # 完整页面
│  ├─ services/     # 服务层（业务逻辑）
│  ├─ utils/        # 工具类和辅助函数
│  └─ widgets/      # 通用 UI 组件
├─ openspec/         # 项目规范文档
│  ├─ changes/      # 变更管理
│  └─ specs/        # 规范文件
├─ test/             # 测试代码
│  ├─ integration/  # 集成测试
│  └─ modules/      # 模块测试
├─ .gitattributes    # Git 属性配置
├─ .metadata         # Flutter 项目元数据
├─ AGENTS.md         # 代理配置
├─ LICENSE           # 许可证文件
├─ README.md         # 项目说明文档
├─ SysMaster-Pro.code-workspace # VS Code 工作区配置
└─ analysis_options.yaml # Dart 分析选项
```

##🚀 存安装说明

### 系统要求

- **操作系统**: Windows 10/11（6 浣位）
- **.NET Framework**: 4.8 或更高版本
- **内存**: 至少 4GB RAM
- **磁盘空间**: 至少 100MB 纾可用磁盘空间
- **CPU**: 支持 SE2 鎸囦指令集的处理器

### 下载和安装

1. **下载安装包**

   - 从 [GitHub Releases](https://github.com/sutchan/SysMaster-Pro/releases)新的安装包
     -S 文件名格式：`ysMaster-Pro-Setup-vX.X.X.exe`

2. \*\*运行安装程序

   -嬪双击安装程序文件 -鎸选择安装语言（支持中英文） -许可协议 -よ选择安装路径（建议使用默认路径） -鏂选择创建桌面快捷方式

   - 点击 "安装 畨按钮开始安装

3. \*_完成安装_
   - 安装完成后，勾选  运行 yaster-Pro"
   - 点击 "完成" 按钮退出安装向导

### 卸载

- 从 Windows "设置" > "应用" > "应用和功能" 中找到 sMaster-Pro
- 点击 "卸载" 按钮，按照提示完成卸载

## 📖 使用指南

### 首次运行

1. 启动应用后，会自动进行系统初始化检查（约  绉掞級秒）
2. 进入 \*_系统概览_ 椤页面，查看当前系统状态和关键指标
3. 浏览左侧导航菜单，了解各个功能模块的位置

### 核心功能使用

#### 一键优化

1. 在 \*_系统概览_ 椤页面，点击涓一键优化"按钮
2. 系统会自动执行以下优化操作：
   - 智能清理内存
   - 清理临时文件
   - 优化系统服务
   - 检查启动项
3. 优化完成后，查看优化结果报告，了解释放的资源和优化效果

#### 性能监控

1. 点击左侧导航菜单中的 ц 性能监控
2. 在 **实时监控** 标签页面，查看 U 銆佸、内存、磁盘、网络的实时数据
3. 切换到 **历史记录** 标签页面，查看过去  灏忔小时的性能数据
4. 点击 "设置"存按钮，配置性能告警阈值和更新间隔

#### 系统清理

1. 点击左侧导航菜单中的绯荤系统清理 2.楁选择要清理的项目类型（临时文件、缓存文件、日志文件等）
2. 点击 "扫描鎸夐按钮，等待扫描完成 4.佹查看扫描结果，选择要清理的文件
3. 点击 "清理" 按钮，开始清理操作
4. 清理完成后，查看清理报告

### 高级功能

#### 定时任务

1. 点击左侧导航菜单中的瀹氭定时任务
2. 点击 "添加任务" 按钮 3.名称、执行频率、触发条件和执行的操作 4.保存任务，系统会按照配置自动执行

####瀵系统信息导出

1. 点击左侧导航菜单中的绯荤系统信息 2.鍜查看系统配置和硬件信息
2. 点击 "导出"嫨按钮，选择导出格式（文本、ON 锛?） 4.择保存路径，完成导出

##€🛠️ 戞开发指南

###搭建

1. **安装 Flutter SDK**

   - 从 [Flutter 官网](https://docs.flutter.dev/get-started/install/windows) 下载 Flutter SDK 3.x
     -r 解压到合适的目录（如：`c\flutter`锛?）
   - 配置环境变量：将 utter bin 鐩  目录添加到娣 涓?中

2. **安装开发工具**

   - **Visual Studio Code**: 安装 lutter 鍜和 art 鎵扩展
   - **Visual Studio 2022**: 安装  浣使用 C++ 鐨的桌面开发"闈工作负载（用于紑 ws 寮 € 鍙戯級开发）

3. **克隆代码仓库**

   ```bash
   git clone https://github.com/sutchan/SysMaster-Pro.git
   cd SysMaster-Pro
   ```

4. \*\*安装依赖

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
- 核心模块测试覆盖率目标：> 85%

## 🤝 贡献指南

我们欢迎社区贡献，如果你想为 ㈣aster-Pro 椤圭洰鍋项目做出贡献，请参考以下步骤：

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

3. \*\*开发和测试

   - 实现功能或修复 bug
   - 编写或更新测试用例
   - 确保所有测试通过：` test`
   - 确保代码格式正确：`tter format .`
   - 确保代码分析通过：`tter analyze`

4. **提交更改**

   - 提交信息格式：`类型绠描述` -鐨支持的类型：eat` (鏂板新功能)、``(淇修复g)銆乣d、 `s`(鏂囨。文档更新s、`e`(浠ｇ爜鏍代码样式e、`ctor`(閲嶆瀯)重构e、`(娴嬭瘯)銆测试 o、``(鏋勫缓/宸构建工具
-f示例：`eat: 戞添加性能监控历史记录功能

5. **推送分支**

   ```bash
   git push origin feature/your-feature-name
   ```

6. **创建 Pull Request**
   - 访问原仓库
   - 点击 "Compare & pull request" 按钮
   - 填写 R 鏍杩标题和描述
   - 点击 "Create pull request" 按钮

###代码审查

-€ 所有?ll Request 閮需要经过代码审查 -码质量、功能实现、测试覆盖率、代码规范等 -屼请耐心等待审查结果，根据反馈进行修改

## 📄 许可证

SysMaster-Pro 项目使用 *MIT 璁许可证*锛，详见[CENSE](LICENSE) 鏂囦欢文件。

## 📞 联系方式

- **项目地址**:G[itHub](https://github.com/sutchan/SysMaster-Pro)
- \*\*问题反馈歔 G:H[ub Issues](https://github.com/sutchan/SysMaster-Pro/issues)锛堜紭鍏（优先）
- \*\*讨论区锛歔:t[Hub Discussions](https://github.com/sutchan/SysMaster-Pro/discussions)
- \*\*开发者寮 t:

## 📋 版本历史

详见 [CHANGELOG.md](CHANGELOG.md)粏文件，包含所有版本的详细变更记录。

## 🙏 感谢

感谢所有为 ysMaster-Pro 椤ㄦ项目做出贡献的开发者和用户！

---

**SysMaster-Pro** -╂ 让你的鐨 ndows 绯冲系统更高效、更稳定！

**✨ 开源不易，感谢你的支持！\***
## 📋 版本历史

详见 [CHANGELOG.md](CHANGELOG.md) 文件，包含所有版本的详细变更记录。

## 🙏 致谢

感谢所有为 SysMaster-Pro 项目做出贡献的开发者和用户！

---

**SysMaster-Pro** - 让您的 Windows 系统更高效、更稳定！

**🎯 开源不易，感谢您的支持！**
