# 升级 Flutter 支持 VS 2026 方案（Flutter 时代文档，Rust 重构后按 MS-4 里程碑归档）

> **🟢 纯 Rust 主线（已切换，当前 v1.8.205 · 2026-11-07 文档同步）**：桌面 UI 为 **纯 Rust（Iced 0.13，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见 [`standards/README.md`](../standards/README.md)，任务追踪见 [`tasks.md`](../tasks.md)。

## 问题分析

通过分析 Flutter 构建日志，发现关键问题：

Flutter 构建工具使用 `vswhere.exe` 查找 Visual Studio 时，**只查找 version 16（VS 2019）**：

```
vswhere.exe -format json -products * -utf8 -latest -version 16 -requires Microsoft.VisualStudio.Workload.NativeDesktop
```

而系统安装的是 **VS 2026 (version 18)**，因此被 Flutter 忽略。

## 解决方案

### 方案1：修改 Flutter 构建脚本（推荐）

1. **找到 Flutter 安装目录**
   运行 `where flutter` 查看 Flutter 安装路径

2. **修改构建脚本**
   找到文件：`flutterackageslutter_toolsibrcindowsuild_windows.dart`

3. **修改 vswhere 调用**
   将 `-version 16` 参数改为支持更高版本，例如：
   - 将 `-version 16` 改为 `-version [16,18]`
   - 或者直接移除版本限制

4. **重新构建 Flutter 工具**
   ```powershell
   flutter --version
   ```

### 方案2：安装 VS 2019 构建工具（简单）

1. 下载 VS 2019 构建工具：
   https://visualstudio.microsoft.com/zh-hans/visual-cpp-build-tools/

2. 安装时选择：
   - MSVC v142 - VS 2019 C++ 生成工具
   - C++ CMake 工具

3. 验证安装：
   ```powershell
   flutter doctor
   ```

### 方案3：使用环境变量覆盖

1. **设置环境变量**
   ```powershell
   $env:VSINSTALLDIR='E:\Program Files\Microsoft Visual Studio\18\Community'
   $env:VCINSTALLDIR='E:\Program Files\Microsoft Visual Studio\18\Community\VC'
   $env:WindowsSdkDir='E:\Windows Kits\10'
   $env:WindowsSDKDir='E:\Windows Kits\10'
   ```

2. **直接运行 CMake**
   如果 Flutter 仍然不识别，可以尝试手动运行 CMake 构建。

## 验证方法

安装完成后运行：
```powershell
flutter doctor
```

如果显示：
```
[√] Visual Studio - develop Windows apps (Visual Studio Community 2026 18.3.2)
```

则表示 Flutter 已成功支持 VS 2026。

## 注意事项

- **Flutter 3.38.5** 版本（当前使用）可能需要手动修改才能支持 VS 2026
- **Flutter 4.0+** 版本可能已经支持 VS 2026，可尝试升级
- 若无法升级 Flutter，安装 VS 2019 构建工具是最可靠的解决方案
