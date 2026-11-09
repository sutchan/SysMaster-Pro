# VS 2026 支持解决方案（Flutter 时代文档，Rust 重构后按 MS-4 里程碑归档）

> **🟢 纯 Rust 主线（已切换，当前 v1.8.205 · 2026-11-07 文档同步）**：桌面 UI 为 **纯 Rust（Iced 0.13，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见 [`standards/README.md`](../standards/README.md)，任务追踪见 [`tasks.md`](../tasks.md)。

## 问题分析

经过分析，我们发现当前 Flutter 版本（3.38.5）存在以下问题：

1. **Flutter 环境快照版本错误**：
   - 错误信息：`Wrong full snapshot version, expected 'c7a14e8e2a87c24124d24f8c78ffdfa6' found '1ce86630892e2dca9a8543fdb8ed8e22'`
   - 这是 Flutter 工具链的内部错误，可能是由于缓存损坏或版本不匹配导致的

2. **VS 2026 支持问题**：
   - 当前 Flutter 版本主要支持 VS 2019 (v142) 和 VS 2022 (v143)
   - VS 2026 (v144) 是较新的版本，可能尚未被 Flutter 官方完全支持

## 解决方案

### 方案 1：安装 VS 2019 构建工具组件（推荐）

Flutter 明确支持 VS 2019 的 MSVC v142 构建工具，这是最可靠的解决方案：

1. 打开 Visual Studio Installer
2. 点击 "修改" 按钮
3. 在 "工作负载" 选项卡中，选择 "使用 C++ 的桌面开发"
4. 在右侧 "可选组件" 中，确保勾选：
   - MSVC v142 - VS 2019 C++ x64/x86 生成工具
   - C++ CMake 工具 for Windows
   - Windows 10 SDK (10.0.19041.0) 或更高版本
5. 点击 "修改" 按钮安装这些组件

### 方案 2：尝试更新 Flutter 到最新版本

较新的 Flutter 版本可能已经添加了对 VS 2026 的支持：

```powershell
# 切换到 beta 频道
flutter channel beta

# 升级 Flutter
flutter upgrade

# 验证版本
flutter --version
```

### 方案 3：使用 Web 版本作为替代

如果以上方案都无法解决，可以考虑构建 Web 版本：

```powershell
# 构建 Web 版本
flutter build web -t lib/c_drive_cleaner_main.dart

# 构建结果将在 build/web 目录中
```

## 构建脚本

我们已经创建了一个构建脚本 `build_with_vs2026.ps1`，它会：

1. 设置 VS 2026 环境变量
2. 添加必要的路径到 PATH
3. 清理项目
4. 获取依赖
5. 尝试构建 Windows 版本

## 注意事项

1. **环境变量设置**：
   - 确保 `VSINSTALLDIR` 指向正确的 VS 2026 安装路径
   - 确保 `MSVC_VER` 设置为正确的 MSVC 版本号

2. **Windows SDK**：
   - 确保安装了 Windows 10 SDK 10.0.19041.0 或更高版本

3. **Flutter 版本**：
   - 考虑升级到最新的 Flutter 版本，以获得更好的 VS 2026 支持

## 结论

目前最可靠的解决方案是安装 VS 2019 构建工具组件，因为 Flutter 明确支持这个版本。如果需要使用 VS 2026，建议等待 Flutter 官方更新或尝试使用最新的 Flutter beta 版本。
