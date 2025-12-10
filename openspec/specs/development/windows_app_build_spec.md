# Windows 应用构建规范

**文档版本**: 1.0.10

**更新日期**: 2025-12-08

**作者**: Sut

**对应应用版本**: 1.0.10

## 1. 概述

本规范定义了SysMaster-Pro项目Windows应用的构建流程、配置、产物管理和发布标准，确保构建过程的一致性、可靠性和可追溯性。

## 2. 构建环境要求

### 2.1 操作系统

- Windows 10 版本 1809 或更高版本

- Windows 11 任何版本

### 2.2 开发工具

| 工具名称 | 版本要求 | 用途 | 安装路径 |
|----------|----------|------|----------|
| Flutter SDK | 3.0.0+ | Flutter应用开发和构建 | 建议安装到 `C:\flutter` |
| Dart SDK | 3.0.0+ | Dart代码编译 | Flutter SDK 内置 |
| Visual Studio | 2022+ | Windows应用编译工具链 | 建议安装到默认路径 |
| Windows SDK | 10.0.22000.0+ | Windows应用开发框架 | Visual Studio 安装时包含 |
| MSBuild | 17.0.0+ | Windows应用构建工具 | Visual Studio 安装时包含 |
| Git | 2.30.0+ | 版本控制 | 建议安装到默认路径 |
| PowerShell | 7.0.0+ | 自动化脚本执行 | 建议安装到默认路径 |

### 2.3 环境变量

必须配置以下环境变量：

| 环境变量 | 值 | 用途 |
|----------|-----|------|
| FLUTTER_HOME | Flutter SDK 安装路径 | 指向 Flutter SDK 位置 |
| DART_HOME | Dart SDK 安装路径 | 指向 Dart SDK 位置 |
| PATH | 包含 Flutter, Dart, Visual Studio, Git, PowerShell 的 bin 目录 | 命令行工具可访问 |
| VSINSTALLDIR | Visual Studio 安装路径 | 指向 Visual Studio 位置 |

## 3. 构建流程规范

### 3.1 构建前准备

1. **代码获取**

   - 从 Git 仓库拉取最新代码

   - 切换到正确的分支

   - 确保代码没有未提交的修改

2. **环境检查**

   - 运行 `flutter doctor` 检查 Flutter 环境

   - 验证 Visual Studio 和 Windows SDK 安装

   - 检查依赖项完整性

3. **依赖管理**

   - 运行 `flutter pub get` 更新 Flutter 依赖

   - 运行 `dart pub get` 更新 Dart 依赖

   - 验证依赖版本兼容性

### 3.2 构建执行

1. **清理构建缓存**

   ```powershell

   flutter clean

   ```

2. **构建命令**

   | 构建类型 | 命令 | 用途 |
   |----------|------|------|
   | Debug | `flutter build windows --debug` | 开发调试 |
   | Profile | `flutter build windows --profile` | 性能测试 |
   | Release | `flutter build windows --release` | 正式发布 |

3. **多架构构建**

   | 架构 | 命令 |
   |------|------|
   | x86 | `flutter build windows --release --target-platform windows-x86` |
   | x64 | `flutter build windows --release --target-platform windows-x64` |
   | ARM64 | `flutter build windows --release --target-platform windows-arm64` |

### 3.3 构建产物验证

1. **基本验证**

   - 检查构建产物是否生成

   - 验证可执行文件是否存在

   - 检查依赖文件是否完整

2. **功能验证**

   - 运行可执行文件，检查基本功能

   - 验证应用程序能否正常启动和退出

   - 检查应用程序图标和版本信息

3. **性能验证**

   - 检查应用程序启动时间

   - 验证内存使用情况

   - 检查 CPU 占用率

## 4. 构建配置规范

### 4.1 项目配置

- **pubspec.yaml**: 包含项目依赖、版本信息和构建配置

- **windows/runner/Runner.rc**: Windows 应用程序资源配置（图标、版本信息等）

- **windows/runner/main.cpp**: Windows 应用程序入口点

- **windows/runner/Runner.vcxproj**: Visual Studio 项目配置

### 4.2 构建配置文件

创建 `build-config.yaml` 文件，包含构建相关配置：

```yaml

# 构建配置

build:

  # 应用程序信息

  app:

    name: "SysMaster-Pro"

    version: "1.0.0"

    description: "Windows 系统性能优化工具"

    author: "Sut"

  

  # 构建目标

  targets:

    - platform: "windows"

      architectures:

        - "x64"

        - "x86"

        - "arm64"

      build_types:

        - "debug"

        - "profile"

        - "release"

  

  # 构建选项

  options:

    debug:

      enable_assertions: true

      enable_debugging: true

    release:

      enable_assertions: false

      enable_debugging: false

      enable_optimizations: true

  

  # 输出目录

  output:

    base_dir: "dist"

    windows_dir: "windows"

    installers_dir: "installers"

    reports_dir: "reports"

```

## 5. 构建产物规范

### 5.1 产物目录结构

```

dist/

├── windows/

│   ├── debug/

│   │   ├── x86/

│   │   │   ├── sysmaster_pro.exe

│   │   │   ├── flutter_windows.dll

│   │   │   └── ... (其他依赖文件)

│   │   ├── x64/

│   │   └── arm64/

│   ├── profile/

│   │   ├── x86/

│   │   ├── x64/

│   │   └── arm64/

│   └── release/

│       ├── x86/

│       ├── x64/

│       └── arm64/

├── installers/

│   ├── SysMaster-Pro_Setup_x86.exe

│   ├── SysMaster-Pro_Setup_x64.exe

│   └── SysMaster-Pro_Setup_arm64.exe

└── reports/

    ├── build-20251205-123456/

    │   ├── build.log

    │   ├── test-results.xml

    │   └── build-info.json

    └── latest -> build-20251205-123456/

```

### 5.2 产物命名规范

- **可执行文件**: `sysmaster_pro.exe`

- **安装程序**: `SysMaster-Pro_Setup_{arch}.exe`

- **构建日志**: `build-{yyyyMMdd-HHmmss}.log`

- **测试报告**: `test-results.xml`

- **构建信息**: `build-info.json`

### 5.3 产物版本信息

Windows 应用程序必须包含以下版本信息：

- 产品名称: SysMaster-Pro

- 产品版本: 遵循语义化版本规范（X.Y.Z）

- 公司名称: Sut

- 版权信息: © 2025 Sut. All rights reserved.

- 文件描述: Windows 系统性能优化工具

- 内部版本号: 基于构建时间戳生成

## 6. 构建脚本规范

### 6.1 脚本结构

创建以下 PowerShell 脚本用于自动化构建：

1. **build-windows.ps1** - 主构建脚本

2. **build-clean.ps1** - 清理构建缓存

3. **build-test.ps1** - 运行测试

4. **build-package.ps1** - 生成安装包

5. **build-info.ps1** - 生成构建信息

### 6.2 脚本示例

**build-windows.ps1** 示例：

```powershell

<#

.SYNOPSIS

  Windows 应用构建脚本

.DESCRIPTION

  用于自动化构建 SysMaster-Pro Windows 应用

.PARAMETER BuildType

  构建类型: debug, profile, release

.PARAMETER Architecture

  构建架构: x86, x64, arm64

.EXAMPLE

  .\build-windows.ps1 -BuildType release -Architecture x64

#>

param (

    [Parameter(Mandatory=$true)]

    [ValidateSet("debug", "profile", "release")]

    [string]$BuildType,

    

    [Parameter(Mandatory=$true)]

    [ValidateSet("x86", "x64", "arm64")]

    [string]$Architecture

)

# 脚本目录

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

$ProjectRoot = Join-Path $ScriptDir ".." | Resolve-Path

Write-Host "=== SysMaster-Pro Windows 构建脚本 ===" -ForegroundColor Green

Write-Host "构建类型: $BuildType" -ForegroundColor Cyan

Write-Host "构建架构: $Architecture" -ForegroundColor Cyan

Write-Host "项目根目录: $ProjectRoot" -ForegroundColor Cyan

# 切换到项目根目录

Set-Location $ProjectRoot

# 清理构建缓存

Write-Host "\n1. 清理构建缓存..." -ForegroundColor Yellow

flutter clean

# 更新依赖

Write-Host "\n2. 更新依赖..." -ForegroundColor Yellow

flutter pub get

# 构建应用

Write-Host "\n3. 构建应用..." -ForegroundColor Yellow

$BuildCommand = "flutter build windows --$BuildType --target-platform windows-$Architecture"

Invoke-Expression $BuildCommand

# 验证构建结果

Write-Host "\n4. 验证构建结果..." -ForegroundColor Yellow

$OutputDir = Join-Path $ProjectRoot "build\windows\$BuildType\runner"

if (Test-Path $OutputDir) {

    Write-Host "构建成功！" -ForegroundColor Green

    Write-Host "构建产物目录: $OutputDir" -ForegroundColor Cyan

} else {

    Write-Host "构建失败！" -ForegroundColor Red

    exit 1

}

Write-Host "\n=== 构建完成 ===" -ForegroundColor Green

```

## 7. 构建测试规范

### 7.1 单元测试

```powershell

flutter test

```

### 7.2 集成测试

```powershell

flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart

```

### 7.3 构建后测试

1. **启动测试**

   - 验证应用程序能否正常启动

   - 检查应用程序启动时间

2. **功能测试**

   - 测试核心功能

   - 验证系统交互

   - 检查错误处理

3. **性能测试**

   - 检查内存使用情况

   - 验证 CPU 占用率

   - 测试响应时间

4. **兼容性测试**

   - 在不同 Windows 版本上测试

   - 验证不同分辨率支持

   - 检查高 DPI 支持

## 8. 构建发布规范

### 8.1 发布前准备

1. **版本更新**

   - 更新 `pubspec.yaml` 中的版本号

   - 更新 `windows/runner/Runner.rc` 中的版本信息

   - 更新 CHANGELOG.md

2. **代码签名**

   - 对可执行文件进行代码签名（如适用）

   - 验证签名是否成功

3. **安装包生成**

   - 使用 Inno Setup 或其他安装程序创建工具生成安装包

   - 验证安装包能否正常安装和卸载

   - 检查安装包的数字签名

### 8.2 发布流程

1. **发布渠道**

   - GitHub Releases

   - 官方网站下载

   - Windows 应用商店（如适用）

2. **发布说明**

   - 包含版本号、发布日期

   - 列出新增功能、修复的问题

   - 提供安装说明和系统要求

   - 包含下载链接

3. **发布验证**

   - 验证发布包能否正常下载

   - 检查安装包的完整性

   - 验证安装后的应用程序功能

## 9. 构建最佳实践

### 9.1 性能优化

1. **构建优化**

   - 启用链接时间优化（LTO）

   - 启用代码压缩

   - 优化依赖项

2. **产物优化**

   - 减少可执行文件大小

   - 优化资源文件

   - 移除调试符号（Release 构建）

### 9.2 安全性

1. **代码安全**

   - 定期更新依赖项，修复安全漏洞

   - 验证第三方库的安全性

   - 避免使用已知有安全问题的库

2. **构建安全**

   - 使用安全的构建环境

   - 保护构建服务器的访问权限

   - 验证构建脚本的完整性

### 9.3 可维护性

1. **文档更新**

   - 定期更新构建文档

   - 记录构建流程和配置

   - 文档与实际构建流程保持一致

2. **脚本维护**

   - 定期更新构建脚本

   - 优化脚本性能

   - 修复脚本中的问题

3. **构建环境维护**

   - 定期更新构建工具

   - 验证工具版本兼容性

   - 保持构建环境的清洁和一致性

## 10. 常见问题与解决方案

### 10.1 构建失败

**问题**: Flutter 构建失败，提示缺少依赖项

**解决方案**:

- 运行 `flutter pub get` 更新依赖

- 检查 `pubspec.yaml` 中的依赖项版本

- 验证网络连接，确保能下载依赖

**问题**: Visual Studio 相关错误

**解决方案**:

- 确保 Visual Studio 已安装 Windows 开发工作负载

- 验证 Windows SDK 版本

- 检查 `VSINSTALLDIR` 环境变量

### 10.2 构建产物问题

**问题**: 可执行文件无法运行，提示缺少 DLL 文件

**解决方案**:

- 检查构建产物是否完整

- 验证依赖项是否正确包含

- 考虑使用静态链接减少依赖

**问题**: 应用程序图标未显示

**解决方案**:

- 检查 `windows/runner/Runner.rc` 中的图标配置

- 验证图标文件是否存在

- 重新构建应用程序

### 10.3 性能问题

**问题**: 构建时间过长

**解决方案**:

- 优化构建脚本

- 考虑使用增量构建

- 升级构建硬件

**问题**: 应用程序启动缓慢

**解决方案**:

- 优化应用程序初始化代码

- 减少启动时加载的资源

- 考虑使用延迟加载

## 11. 规范更新与维护

### 11.1 规范版本管理

- 遵循语义化版本规范（X.Y.Z）

- 主版本号（X）：重大变更，不兼容旧版本

- 次版本号（Y）：新增功能，兼容旧版本

- 补丁号（Z）：修复问题，兼容旧版本

### 11.2 规范更新流程

1. 提出规范更新建议

2. 评审规范更新内容

3. 更新规范文档

4. 通知相关人员

5. 实施规范更新

### 11.3 规范执行监督

- 定期检查构建流程是否符合规范

- 验证构建产物是否符合要求

- 收集构建过程中的问题和建议

- 持续改进构建规范

## 12. 相关文档

- [Flutter Windows 构建文档](https://docs.flutter.dev/platform-integration/windows/building)

- [Dart 代码规范](https://dart.dev/guides/language/effective-dart)

- [Visual Studio 文档](https://learn.microsoft.com/zh-cn/visualstudio/)

- [Windows SDK 文档](https://learn.microsoft.com/zh-cn/windows/win32/)

## 13. 联系方式

如有任何疑问或建议，请通过以下方式联系：

- GitHub: [https://github.com/sutchan](https://github.com/sutchan)

- Email: 请通过 GitHub 联系

---

© 2025 Sut. All rights reserved.

SysMaster-Pro Windows 应用构建规范采用 MIT 许可证发布。
