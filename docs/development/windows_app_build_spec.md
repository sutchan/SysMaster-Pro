# Windows 应用构建规范

**文件版本**: 1.8.166
**更新日期**: 2026-11-07
**作者**: Sut
**对应应用版本**: 1.8.205

> **🟢 纯 Rust 主线（已切换，当前 v1.8.205 · 2026-11-07 文档同步）**：桌面 UI 为 **纯 Rust（Iced 0.13，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见 [`standards/README.md`](../standards/README.md)，任务追踪见 [`tasks.md`](../tasks.md)。

## 1. 构建环境准备

### 1.1 系统要求

- **操作系统**: Windows 10/11（64 位）
- **.NET Framework**: 4.8 或更高版本- **内存**: 至少 8GB RAM
- **磁盘空间**: 至少 20GB 可用空间
- **CPU**: 至少 4 核处理器

### 1.2 开发工具
- **Visual Studio**: 2022 或更高版本，安装"使用 C++ 的桌面开发工作负载
- **Flutter SDK**: 3.0+ 稳定版- **Git**: 2.30+ 版本
- **CMake**: 3.19+ 版本
- **Ninja**: 1.10+ 版本

### 1.3 环境变量配置

- **FLUTTER_HOME**: Flutter SDK 安装目录
- **PATH**: 包含 Flutter bin 目录、Git bin 目录、CMake bin 目录
- **VSCODE_HOME**: Visual Studio Code 安装目录（可选）

## 2. Flutter Windows 构建配置

### 2.1 项目配置

#### 2.1.1 pubspec.yaml 配置

```yaml
name: sysmaster_pro
description: Windows系统专业性能优化工具
# 版本号以 pubspec.yaml 的 version 字段为单一来源，此处不硬编码，避免与产品版本脱节
version: 1.8.27

environment:
  sdk: ">=3.0.0 <4.0.0"

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  provider: ^6.1.0
  intl: ^0.20.2
  shared_preferences: ^2.2.2
  fl_chart: ^0.69.0
  process_run: ^1.2.4
  system_info2: ^4.0.0
  path_provider: ^2.1.0
  file: ^7.0.0
  window_manager: ^0.4.2
  logging: ^1.1.1
  url_launcher: ^6.2.0
  dio: ^5.4.0
  sqlite3: ^2.4.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^2.0.0

flutter:
  uses-material-design: true
  assets:
    - assets/icons/
    - assets/images/
```

#### 2.1.2 Windows 特定配置

**windows/runner/CMakeLists.txt**:

```cmake
cmake_minimum_required(VERSION 3.14)

project(runner LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(Flutter REQUIRED)
if (NOT Flutter_FOUND)
  message(FATAL_ERROR "Could not find Flutter")
endif()

add_executable(runner
  runner.cpp
  flutter_window.cpp
  main.cpp
)

flutter_install_application(runner)

set_target_properties(runner PROPERTIES
  WIN32_EXECUTABLE ON
  MACOSX_BUNDLE FALSE
)

target_link_libraries(runner PRIVATE flutter)
target_link_libraries(runner PRIVATE FlutterEmbedder)
```

**windows/runner/runner.cpp**:

```cpp
#include "runner.h"

#include <flutter_windows.h>
#include <shobjidl.h>

#include "flutter_window.h"

bool RunLoop::Run() {
  MSG msg;
  while (GetMessage(&msg, nullptr, 0, 0)) {
    TranslateMessage(&msg);
    DispatchMessage(&msg);
  }
  return msg.wParam == FALSE;
}
```

### 2.2 构建类型

| 构建类型     | 命令                              | 用途       | 输出目录                |
| ------------ | --------------------------------- | ---------- | ----------------------- |
| 调试构建     | `flutter build windows --debug`   | 开发和调试 | `build\windows\debug`   |
| 配置文件构建 | `flutter build windows --profile` | 性能分析   | `build\windows\profile` |
| 发布构建     | `flutter build windows --release` | 最终发布  | `build\windows\release` |

## 3. 构建流程

### 3.1 开发构建流程
1. **克隆代码仓库**

   ```bash
   git clone https://github.com/sutchan/SysMaster-Pro.git
   cd SysMaster-Pro
   ```

2. **安装依赖**

   ```bash
   flutter pub get
   ```

3. **运行开发版本**

   ```bash
   flutter run -d windows
   ```

4. **构建调试版本**

   ```bash
   flutter build windows --debug
   ```

### 3.2 发布构建流程

1. **更新版本号**

   - 修改 `pubspec.yaml` 中的 version 字段
   - 更新 `windows/runner/resources/app.manifest` 中的版本信息

2. **运行测试**

   ```bash
   flutter test
   ```

3. **代码分析**

   ```bash
   flutter analyze
   ```

4. **构建发布版本**

   ```bash
   flutter build windows --release
   ```

5. **验证构建结果**

   - 检查 `build\windows\release` 目录是否生成了可执行文件
   - 运行应用程序，确保功能正常
## 4. 应用打包

### 4.1 目录结构

```
SysMaster-Pro/
│││││││││││││││││││││││││││││││├── build/
││││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││└── windows/
││││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││└── release/
││││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││├── runner.exe          # 主可执行文件
││││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││├── flutter_windows.dll  # Flutter 运行时│││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││└── data/              # 资源文件
│││││││││││││││││││││││││││││││├── assets/                         # 静态资││││││││││││││││││││││││││││││││├── lib/                           # 源代││││││││││││││││││││││││││││││││└── windows/                       # Windows 特定代码
```

### 4.2 安装程序打包

#### 4.2.1 使用 Inno Setup

**安装 Inno Setup**:

1. 访问 [Inno Setup 官网](https://jrsoftware.org/isinfo.php) 下载并安装最新版本2. 安装 Inno Setup Unicode 版本

**创建安装脚本** (`installer.iss`):

```iss
[Setup]
AppName=SysMaster-Pro
AppVersion=1.0.13
AppPublisher=Sut
AppPublisherURL=https://github.com/Tanox
AppSupportURL=https://github.com/sutchan/SysMaster-Pro/issues
AppUpdatesURL=https://github.com/sutchan/SysMaster-Pro
DefaultDirName={pf}\SysMaster-Pro
DefaultGroupName=SysMaster-Pro
OutputBaseFilename=sysmaster-pro-setup
Compression=lzma2/ultra64
SolidCompression=yes

[Files]
Source: "build\windows\release\runner.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "build\windows\release\flutter_windows.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "build\windows\release\data\*"; DestDir: "{app}\data"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\SysMaster-Pro"; Filename: "{app}\runner.exe"
Name: "{commondesktop}\SysMaster-Pro"; Filename: "{app}\runner.exe"

[Run]
Filename: "{app}\runner.exe"; Description: "运行 SysMaster-Pro"; Flags: nowait postinstall skipifsilent
```

**构建安装程序**:

1. 打开 Inno Setup Compiler
2. 加载 `installer.iss` 脚本
3. 点击 "Compile" 按钮
4. 安装程序将生成在脚本所在目录
#### 4.2.2 使用 WiX Toolset

**安装 WiX Toolset**:

1. 访问 [WiX Toolset 官网](https://wixtoolset.org/) 下载并安装最新版本2. 安装 WiX Visual Studio 扩展（可选）

**创建 WiX 项目**:

1. 创建 `Product.wxs` 文件
2. 配置产品信息和文件打包3. 构建 MSI 安装包
## 5. 签名和发布
### 5.1 代码签名

#### 5.1.1 准备数字证书

- 从可信的证书颁发机构 (CA) 获取代码签名证书
- 或使用自签名证书（仅用于测试）
#### 5.1.2 签名可执行文件
```powershell
# 使用 signtool.exe 签名
& "C:\Program Files (x86)\Windows Kits\10\bin\10.0.19041.0\x64\signtool.exe" sign /f "certificate.pfx" /p "password" /t "http://timestamp.digicert.com" "build\windows\release\runner.exe"
```

### 5.2 发布流程

1. **创建发布分支**

   ```bash
   git checkout -b release/1.0.13
   ```

2. **提交发布更改**

   ```bash
   git add .
   git commit -m "chore: 发布版本 1.0.13"
   git push origin release/1.0.13
   ```

3. **创建 GitHub Release**

   - 登录 GitHub
   - 导航到仓库   - 点击 "Releases" 或 "Draft a new release"
   - 填写版本信息和发布说明   - 上传构建产物

4. **发布到应用商店** （可选）

   - 准备 Windows 应用商店提交材料
   - 遵循 Microsoft Store 发布指南

## 6. 故障排查

### 6.1 常见构建错误

#### 6.1.1 Visual Studio 相关错误

- **错误**: 找不到 Visual Studio
  **解决方案**: 安装 Visual Studio 2022 并确保安装了"使用 C++ 的桌面开发工作负载

- **错误**: 找不到 Windows SDK
  **解决方案**: 安装最新的 Windows SDK 或在 Visual Studio 安装程序中添加 Windows SDK

#### 6.1.2 Flutter 相关错误

- **错误**: Flutter 版本不兼容  **解决方案**: 使用 Flutter 3.0+ 稳定版- **错误**: 依赖项冲突  **解决方案**: 运行 `flutter pub upgrade` 更新依赖

#### 6.1.3 构建工具错误

- **错误**: CMake 版本过低
  **解决方案**: 安装 CMake 3.19+ 版本

- **错误**: Ninja 未找到  **解决方案**: 安装 Ninja 并添加到 PATH

### 6.2 调试技巧
- **查看详细构建日志**:

  ```bash
  flutter build windows --release -v
  ```

- **检查 Flutter 环境**:

  ```bash
  flutter doctor -v
  ```

- **清理构建缓存**:

  ```bash
  flutter clean
  flutter pub get
  ```

## 7. 性能优化

### 7.1 构建优化

- **使用预编译二进制文件**
- **启用增量构建**
- **优化依赖项**
- **减少资源文件大小**

### 7.2 运行时优化
- **使用 AOT 编译**
- **优化启动时间**
- **减少内存使用**
- **优化 UI 渲染性能**

## 8. 自动化构建
### 8.1 CI/CD 配置

#### 8.1.1 GitHub Actions

**创建 `.github/workflows/build.yml`**:

```yaml
name: Windows Build

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main]

jobs:
  build:
    runs-on: windows-latest

    steps:
      - uses: actions/checkout@v3

      - name: Set up Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: "3.3.0"

      - name: Install dependencies
        run: flutter pub get

      - name: Run tests
        run: flutter test

      - name: Build release
        run: flutter build windows --release

      - name: Read app version
        id: app_version
        run: |
          $version = (Select-String -Path pubspec.yaml -Pattern '^version:\s*([^\s#]+)').Matches[0].Groups[1].Value
          "version=$version" >> $env:GITHUB_OUTPUT

      - name: Upload build artifact
        uses: actions/upload-artifact@v3
        with:
          name: SysMaster-Pro-${{ steps.app_version.outputs.version }}-windows-x64
          path: build/windows/release
```

#### 8.1.2 Azure DevOps

**创建管道配置**:

- 选择 "Windows" 作为代理平台- 添加 Flutter 工具安装步骤
- 配置构建和测试步骤- 设置 artifact 发布

### 8.2 自动化测试
- **单元测试**:

  ```bash
  flutter test
  ```

- **集成测试**:

  ```bash
  flutter test integration_test
  ```

- **代码覆盖率**:

  ```bash
  flutter test --coverage
  ```

## 9. 版本管理

### 9.1 版本号规则
使用语义化版本号 (SemVer): MAJOR.MINOR.PATCH

- **MAJOR**: 不兼容的破坏性变更- **MINOR**: 向下兼容的新功能
- **PATCH**: 向下兼容的问题修复
### 9.2 发布分支管理

- **main**: 稳定版本
- **develop**: 开发版本- **release/x.y.z**: 发布准备
- **hotfix/x.y.z**: 紧急修复
### 9.3 变更日志

**CHANGELOG.md**:

```markdown
# CHANGELOG

## 1.0.13 (2026-01-07)

### 新增功能

- 新增内存清理功能
- 新增启动项管理功能
### 修复问题

- 修复了系统监控模块的内存泄漏问题
- 修复了磁盘分析模块的计算错误

### 优化

- 优化了性能监控模块的响应速度
- 优化了用户界面```

## 10. 最佳实践
### 10.1 代码规范

- **遵循 Flutter 风格指南**
- **使用 null 安全**
- **添加适当的注释**
- **保持代码简洁**

### 10.2 构建规范

- **使用稳定版Flutter 版本**
- **锁定依赖版本**
- **定期更新依赖**
- **测试所有构建类型**

### 10.3 发布规范

- **遵循语义化版本**
- **提供详细的发布说明*
- **签名所有发布构建**
- **保持发布历史完整**

## 11. 附录

### 11.1 有用的工具
- **Visual Studio Code**: 推荐的代码编辑器
- **Flutter DevTools**: 性能分析和调试工具- **Process Explorer**: Windows 进程分析工具
- **Dependency Walker**: DLL 依赖分析工具

### 11.2 参考文献
- [Flutter Windows 文档](https://docs.flutter.dev/desktop/windows)
- [Visual Studio 文档](https://docs.microsoft.com/en-us/visualstudio/)
- [Inno Setup 文档](https://jrsoftware.org/ishelp/)
- [GitHub Actions 文档](https://docs.github.com/en/actions)

### 11.3 联系信息

- **项目主页**: https://github.com/sutchan/SysMaster-Pro
- **问题跟踪**: https://github.com/sutchan/SysMaster-Pro/issues
- **邮箱**: dev@sysmaster-pro.com

**最后更新时间**: 2026-01-07 16:33
**版本**: 1.1.0
