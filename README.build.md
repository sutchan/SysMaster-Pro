# SysMaster Pro 构建指南

本文件描述了如何使用项目中的各种构建脚本进行应用程序构建和调试。

## 可用的构建脚本

项目根目录中包含多个批处理和PowerShell脚本，用于不同场景下的构建和调试：

### 主要构建脚本

1. **build_minimal_version.bat** - 构建精简版本的应用程序，用于测试和问题排查
2. **simple_build_minimal.bat** - 简化版的最小构建脚本

### 调试脚本

1. **debug_app.ps1** - 调试应用程序
2. **detailed_debug.ps1** - 详细调试应用程序
3. **fixed_debug.ps1** - 修复后的调试脚本
4. **simple_debug.bat** - 简化版调试脚本
5. **run_as_admin.bat** - 以管理员权限运行应用程序

### 检查和测试脚本

1. **check_app.ps1** - 检查构建的应用程序
2. **check_dll.ps1** - 检查所需的DLL文件
3. **test_app.ps1** - 测试应用程序
4. **test_fix.bat** 和 **test_fix2.bat** - 测试修复后的应用程序

## 使用方法

### 使用标准Flutter命令构建

可以直接使用标准的Flutter命令进行构建：

```powershell
# 清理构建缓存
flutter clean

# 构建Windows版本（发布版）
flutter build windows --release

# 构建Web版本
flutter build web

# 构建Android版本
flutter build apk
```

### 使用项目提供的脚本

#### 构建精简版本
```powershell
# 运行最小版本构建脚本
build_minimal_version.bat
```
此脚本会：
1. 检查minimal_main.dart文件
2. 临时替换main.dart进行构建
3. 构建完成后恢复原始文件

#### 检查和测试应用程序

```powershell
# 检查构建的应用程序
./check_app.ps1

# 测试应用程序
./test_app.ps1
```

## 构建输出目录结构

使用Flutter命令构建后，默认输出目录如下：

```
build/
├── windows/      # Windows平台构建产物 (build\windows\x64\runner\Release\)
├── web/          # Web平台构建产物
├── app/outputs/apk/  # Android平台构建产物
```

项目中的`dist`目录用于存放分发版本的文件：

```
dist/
├── data/         # 应用程序数据
├── sysmaster_pro.exe  # 主程序可执行文件
├── flutter_windows.dll  # Flutter运行时DLL
└── 其他必要的DLL文件
```

## 注意事项

1. iOS和macOS平台的构建通常需要在macOS环境中进行，在Windows环境中可能会失败。
2. 构建脚本会自动清理并重新构建指定平台的产物。
3. 如需查看详细的构建日志，请使用`-v`或`--verbose`选项运行Flutter命令。

## 自定义构建配置

如果需要自定义构建配置，可以：
1. 直接修改现有的批处理脚本
2. 创建新的构建脚本来满足特定需求
3. 在`pubspec.yaml`中修改应用程序配置和依赖

## 常见问题解决

1. **构建失败**：确保已安装最新版本的Flutter SDK和相应平台的开发工具。
2. **权限问题**：在运行PowerShell脚本时，可能需要以管理员身份运行PowerShell，或执行`Set-ExecutionPolicy RemoteSigned`命令以允许运行本地脚本。
3. **找不到Flutter命令**：确保Flutter SDK已添加到系统PATH环境变量中。

---

作者：SutChan
日期：2025-10-11