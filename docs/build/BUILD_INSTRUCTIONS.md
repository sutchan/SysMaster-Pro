# 构建C盘清理工具 - 解决方案（历史归档）

> **⚠️ 历史文档**：本文描述 Flutter/Dart 时代工序，**不再代表现行构建链**；现行说明见 [`ci-cd.md`](./ci-cd.md) 与根 [`CONTRIBUTING.md`](../../CONTRIBUTING.md)。保留仅供回溯。

> **🟢 Rust 重构（2026-10-15 启动）**：项目已全面转用纯 Rust（Iced `sm-ui`）+ Tauri 2 过渡宿主，**无 React/TS 前端**；R-13 / M-24 已完成。本文 v2.0 切换段仅作历史对照。

## Rust/Tauri CI 切换（M-22/M-24，进行中）

- `build.yml` 将由 `flutter analyze/test/build` 切为：
  `cargo fmt --check` + `cargo clippy --workspace -- -D warnings` + `cargo test --workspace` + `pnpm typecheck` + `pnpm test` + `cargo tauri build`。
- `release.yml` 校验 tag 与仓库根 `VERSION`、`tauri.conf.json` 的版本一致性（`VERSION` 为唯一权威源）；发布产物为 **MSI/NSIS 安装包 + SHA256**。
- 新增 `cargo deny` 依赖审计。
- 原有三条流水线（build / release / pages）结构不变，仅替换工序与产物。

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
