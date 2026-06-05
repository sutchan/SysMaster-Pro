# 构建C盘清理工具 - 解决方案

## 问题分析

**构建失败原因**：Flutter 要求特定的 MSVC 版本 (v142/VS 2019)，但系统只安装了 VS 2026 (v144)。

## 已验证信息

✅ **Web 版本构建成功**：`build/web` 目录已生成
✅ **代码正常**：依赖解析和 Web 构建都成功
✅ **环境准备**：Flutter 环境配置正确

## 解决方案

### 方案1：安装 VS 2019 组件（推荐）

1. 打开 Visual Studio Installer：`C:\Program Files (x86)\Microsoft Visual Studio\Installer\vs_installer.exe`
2. 选择 "修改" 现有安装
3. 添加 "使用 C++ 的桌面开发" 工作负载
4. 在 "单个组件" 中确保选中：
   - **MSVC v142 - VS 2019 C++ x64/x86 生成工具**
   - **C++ CMake tools for Windows**
   - **Windows 10 SDK (10.0.19041.0 或更高版本)**
5. 点击 "修改" 完成安装

### 方案2：使用 Web 版本（临时替代）

Web 版本已成功构建，可直接使用：
- 构建输出：`E:\Github\SysMaster-Pro\build\web`
- 启动方式：在浏览器中打开 `index.html`

### 方案3：手动下载 CMake 和 v142 工具

1. 下载并安装 CMake：https://cmake.org/download/
2. 下载 VS 2019 构建工具：https://visualstudio.microsoft.com/zh-hans/visual-cpp-build-tools/
3. 安装时选择 "MSVC v142 - VS 2019 C++ 生成工具"

## 构建命令

安装完成后运行：
```powershell
$env:PUB_HOSTED_URL="https://pub.flutter-io.cn"
$env:FLUTTER_STORAGE_BASE_URL="https://storage.flutter-io.cn"
flutter build windows --release --target lib\c_drive_cleaner_main.dart
```

## 验证

构建成功后，可执行文件将位于：
`E:\Github\SysMaster-Pro\build\windows\x64\runner\Release`
