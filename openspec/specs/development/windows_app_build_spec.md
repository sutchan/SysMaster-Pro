# Windows 应用构建规范

**文档版本**: 1.1.0
**更新日期**: 2026-01-07 15:56
**作者**: Sut
**对应应用版本**: 1.0.13

## 1. 构建环境

### 1.1 系统要求
- **操作系统**: Windows 10/11（64位）
- **.NET Framework**: 4.8 或更高版本
- **Visual Studio**: 2019 或 2022（包含 "使用 C++ 的桌面开发" 工作负载）
- **Windows SDK**: 10.0.19041.0 或更高版本
- **内存**: 至少 8GB RAM
- **磁盘空间**: 至少 20GB 可用空间

### 1.2 Flutter 环境
- **Flutter SDK**: 3.0+（Windows 桌面支持）
- **Dart SDK**: 3.0+（与 Flutter 捆绑）
- **Flutter 通道**: stable

### 1.3 环境验证
```bash
# 验证 Flutter 安装
flutter doctor

# 验证 Windows 桌面支持
flutter doctor --windows
```

## 2. 项目配置

### 2.1 pubspec.yaml 配置
```yaml
name: sysmaster_pro
description: Professional Windows System Optimization Tool
version: 1.0.13

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  provider: ^6.0.5
  system_info2: ^4.0.0
  process_run: ^1.2.4
  fl_chart: ^0.65.0
  window_manager: ^0.3.8
  path_provider: ^2.1.0
  shared_preferences: ^2.2.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0

flutter:
  uses-material-design: true

  assets:
    - assets/icons/
    - assets/images/

  fonts:
    - family: Microsoft YaHei
      fonts:
        - asset: assets/fonts/msyh.ttf
        - asset: assets/fonts/msyhbd.ttf
          weight: 700
```

### 2.2 Windows 特定配置

#### 2.2.1 windows/runner/Runner.rc 配置
```rc
// 修改应用版本信息
#define VER_FILEVERSION             1,0,13,0
#define VER_FILEVERSION_STR         "1.0.13.0\0"
#define VER_PRODUCTVERSION          1,0,13,0
#define VER_PRODUCTVERSION_STR      "1.0.13\0"

// 修改公司名称和应用名称
#define COMPANYNAME_STR             "Sut"
#define PRODUCTNAME_STR             "SysMaster-Pro"
#define FILEDESCRIPTION_STR         "Professional Windows System Optimization Tool"
```

#### 2.2.2 windows/runner/main.cpp 配置
```cpp
#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>
#include <windows.h>

#include "flutter_window.h"
#include "utils.h"

int APIENTRY wWinMain(_In_ HINSTANCE instance, _In_opt_ HINSTANCE prev,
                      _In_ wchar_t *command_line, _In_ int show_command) {
  // 初始化 COM
  HRESULT result = CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);
  if (FAILED(result)) {
    return EXIT_FAILURE;
  }

  // 创建 Dart 项目
  flutter::DartProject project(L"data");

  // 创建 Flutter 窗口
  FlutterWindow window(project);
  Win32Window::Point origin(100, 100);
  Win32Window::Size size(1024, 768);
  if (!window.CreateAndShow(L"SysMaster-Pro", origin, size)) {
    return EXIT_FAILURE;
  }

  // 运行消息循环
  window.RunEventLoop();

  CoUninitialize();
  return EXIT_SUCCESS;
}
```

## 3. 构建流程

### 3.1 开发构建
```bash
# 运行开发版本
flutter run -d windows

# 构建开发版本
flutter build windows --debug
```

### 3.2 发布构建
```bash
# 构建发布版本
flutter build windows --release

# 构建配置文件版本（用于性能分析）
flutter build windows --profile
```

### 3.3 构建输出
- **调试构建**: `build\windows\runner\Debug`
- **发布构建**: `build\windows\runner\Release`
- **配置文件构建**: `build\windows\runner\Profile`

## 4. 应用打包

### 4.1 打包工具
- **Inno Setup**: 免费的 Windows 安装程序制作工具
- **Advanced Installer**: 商业级安装程序制作工具

### 4.2 Inno Setup 脚本示例
```iss
[Setup]
AppName=SysMaster-Pro
AppVersion=1.0.13
AppPublisher=Sut
AppPublisherURL=https://github.com/sutchan
AppSupportURL=https://github.com/sutchan/SysMaster-Pro/issues
AppUpdatesURL=https://github.com/sutchan/SysMaster-Pro
DefaultDirName={autopf}\SysMaster-Pro
DefaultGroupName=SysMaster-Pro
OutputBaseFilename=SysMaster-Pro-Setup-1.0.13
Compression=lzma
SolidCompression=yes

[Files]
Source: "build\windows\runner\Release\sysmaster_pro.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "build\windows\runner\Release\*.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "build\windows\runner\Release\data\*"; DestDir: "{app}\data"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\SysMaster-Pro"; Filename: "{app}\sysmaster_pro.exe"
Name: "{commondesktop}\SysMaster-Pro"; Filename: "{app}\sysmaster_pro.exe"

[Run]
Filename: "{app}\sysmaster_pro.exe"; Description: "启动 SysMaster-Pro"; Flags: nowait postinstall skipifsilent
```

### 4.3 打包命令
```bash
# 使用 Inno Setup 编译安装程序
"C:\Program Files (x86)\Inno Setup 6\ISCC.exe" setup.iss
```

## 5. 代码签名

### 5.1 签名工具
- **signtool.exe**: Windows SDK 提供的签名工具
- **SignTool**: Visual Studio 命令提示符中的工具

### 5.2 签名命令
```bash
# 使用 signtool 签名应用
 signtool sign /f certificate.pfx /p password /t http://timestamp.digicert.com /d "SysMaster-Pro" build\windows\runner\Release\sysmaster_pro.exe

# 验证签名
 signtool verify /pa build\windows\runner\Release\sysmaster_pro.exe
```

### 5.3 签名注意事项
- 使用有效的代码签名证书
- 包含时间戳以确保证书过期后签名仍然有效
- 签名所有可执行文件和 DLL

## 6. 性能优化

### 6.1 构建优化
- **启用链接时间优化 (LTO)**: 在 CMake 配置中启用
- **优化编译选项**: 使用 /O2 优化级别
- **剥离调试符号**: 发布构建时移除调试信息

### 6.2 运行时优化
- **内存管理**: 避免内存泄漏，及时释放资源
- **UI 优化**: 使用 const 构造函数，避免不必要的重建
- **后台任务**: 使用 isolate 处理耗时操作
- **缓存策略**: 合理使用缓存减少重复计算

## 7. 调试与测试

### 7.1 调试工具
- **Visual Studio**: 用于 native 代码调试
- **Flutter DevTools**: 用于 Dart 代码调试和性能分析
- **Windows 事件查看器**: 查看应用崩溃日志

### 7.2 测试策略
- **单元测试**: 测试单个函数和类
- **集成测试**: 测试模块间的交互
- **端到端测试**: 测试完整的用户流程
- **性能测试**: 测试应用性能和响应时间

### 7.3 测试命令
```bash
# 运行单元测试
flutter test

# 运行集成测试
flutter test integration_test

# 生成测试覆盖率报告
flutter test --coverage
```

## 8. 错误处理

### 8.1 常见构建错误

#### 8.1.1 Visual Studio 未安装
**错误**: `Visual Studio not installed`
**解决方案**: 安装 Visual Studio 2019 或 2022，并确保安装了 "使用 C++ 的桌面开发" 工作负载

#### 8.1.2 Windows SDK 版本不匹配
**错误**: `Windows SDK version not found`
**解决方案**: 安装正确版本的 Windows SDK，或在 CMake 配置中指定 SDK 版本

#### 8.1.3 依赖项问题
**错误**: `Could not find package`
**解决方案**: 运行 `flutter pub get` 更新依赖项

### 8.2 运行时错误

#### 8.2.1 权限不足
**错误**: `Access denied`
**解决方案**: 以管理员身份运行应用

#### 8.2.2 缺少 DLL
**错误**: `Missing DLL`
**解决方案**: 确保所有必要的 DLL 文件都包含在发布包中

#### 8.2.3 内存不足
**错误**: `Out of memory`
**解决方案**: 优化内存使用，增加系统内存

## 9. 版本控制

### 9.1 版本号规范
- 使用语义化版本号: MAJOR.MINOR.PATCH
- **MAJOR**: 不兼容的破坏性变更
- **MINOR**: 向下兼容的新功能
- **PATCH**: 向下兼容的问题修复

### 9.2 版本更新流程
1. 更新 `pubspec.yaml` 中的版本号
2. 更新 `windows/runner/Runner.rc` 中的版本信息
3. 更新 `CHANGELOG.md` 记录变更内容
4. 提交代码并创建版本标签
5. 构建和发布新版本

## 10. 发布流程

### 10.1 发布准备
- 更新版本号和 CHANGELOG
- 运行所有测试确保通过
- 执行发布构建
- 签名应用程序
- 创建安装程序

### 10.2 发布渠道
- **GitHub Releases**: 主要发布渠道
- **官方网站**: 辅助发布渠道
- **第三方软件平台**: 可选发布渠道

### 10.3 发布检查清单
- [ ] 所有测试通过
- [ ] 应用程序已签名
- [ ] 安装程序已创建
- [ ] 版本号已更新
- [ ] CHANGELOG 已更新
- [ ] 发布说明已编写
- [ ] 应用程序图标和资源已更新

## 11. 维护与更新

### 11.1 自动更新
- **实现方法**: 使用 `package_info_plus` 和自定义更新检查
- **更新流程**: 检查版本 → 下载更新 → 安装更新
- **更新策略**: 增量更新或完整更新

### 11.2 日志管理
- **日志位置**: `%APPDATA%\SysMaster-Pro\logs`
- **日志级别**: DEBUG, INFO, WARNING, ERROR
- **日志轮转**: 定期归档和清理旧日志

### 11.3 崩溃报告
- **实现方法**: 使用 `flutter_crashlytics` 或自定义崩溃报告
- **报告内容**: 错误类型、堆栈跟踪、设备信息
- **报告方式**: 自动上传或用户手动提交

## 12. 最佳实践

### 12.1 代码最佳实践
- **模块化设计**: 将代码分为多个模块，便于维护
- **错误处理**: 全面的错误处理和异常捕获
- **性能优化**: 关注启动时间和运行时性能
- **代码风格**: 遵循 Flutter 和 Dart 代码风格指南

### 12.2 构建最佳实践
- **持续集成**: 使用 GitHub Actions 或 Jenkins 自动化构建
- **构建缓存**: 缓存依赖项和构建输出
- **多平台构建**: 同时构建多个平台版本
- **构建验证**: 构建后运行测试确保质量

### 12.3 发布最佳实践
- **版本管理**: 使用语义化版本号，保持版本历史清晰
- **发布说明**: 详细的发布说明，包括新功能和修复
- **向后兼容**: 保持向后兼容性，避免破坏现有功能
- **用户通知**: 及时通知用户更新内容和重要变更

## 13. 附则

- 本规范适用于 SysMaster-Pro 项目的 Windows 应用构建
- 本规范会根据项目进展和技术发展定期更新
- 如有疑问，请咨询项目负责人

**最后更新时间**: 2025-12-22
**版本**: 1.1.0

© 2025 Sut. All rights reserved.
SysMaster-Pro - Professional Windows System Optimization Tool
