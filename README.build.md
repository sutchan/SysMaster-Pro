# SysMaster Pro 构建指南

本文件描述了如何使用项目中的构建脚本将所有平台构建统一到`build`目录下。

## 构建脚本概述

项目根目录下的`build_all.ps1`是一个PowerShell脚本，用于构建SysMaster Pro项目的各个平台版本，并将构建输出统一管理到`build`目录下，遵循项目文档中"build目录用于存放项目构建文件"的规定。

## 使用方法

在Windows PowerShell中运行以下命令：

```powershell
# 构建Windows平台（默认）
.uild_all.ps1

# 构建特定平台
.uild_all.ps1 -Platform windows
.uild_all.ps1 -Platform android
.uild_all.ps1 -Platform web
.uild_all.ps1 -Platform all  # 构建所有平台

# 选择构建模式
.uild_all.ps1 -BuildMode debug
.uild_all.ps1 -BuildMode release  # 默认
.uild_all.ps1 -BuildMode profile

# 清理现有构建文件
.uild_all.ps1 -Clean

# 组合选项
.uild_all.ps1 -Platform all -BuildMode release -Clean
```

## 构建输出目录结构

执行构建脚本后，所有平台的构建产物将被复制到`build`目录下的相应子目录中：

```
build/
├── windows/      # Windows平台构建产物
├── android/      # Android平台构建产物
├── web/          # Web平台构建产物
├── ios/          # iOS平台构建产物（需要在macOS上构建）
├── macos/        # macOS平台构建产物（需要在macOS上构建）
├── linux/        # Linux平台构建产物
└── .gitkeep      # 确保空目录能被git跟踪
```

## 注意事项

1. iOS和macOS平台的构建通常需要在macOS环境中进行，在Windows环境中可能会失败。
2. 构建脚本会自动清理并重新构建指定平台的产物。
3. 如需查看详细的构建日志，请使用`-v`或`--verbose`选项运行Flutter命令。

## 自定义构建配置

如果需要自定义构建配置，可以直接修改`build_all.ps1`脚本中的相应函数。

## 常见问题解决

1. **构建失败**：确保已安装最新版本的Flutter SDK和相应平台的开发工具。
2. **权限问题**：在运行PowerShell脚本时，可能需要以管理员身份运行PowerShell，或执行`Set-ExecutionPolicy RemoteSigned`命令以允许运行本地脚本。
3. **找不到Flutter命令**：确保Flutter SDK已添加到系统PATH环境变量中。

---

作者：SutChan
日期：2025-10-11