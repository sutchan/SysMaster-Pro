# SysMaster-Pro User Guide

> **🟢 纯 Rust 主线（已切换，当前 v1.8.205 · 2026-11-07 文档同步）**：桌面 UI 为 **纯 Rust（Iced 0.13，`crates/sm-ui`）**，后端为 `crates/` 工作区（`sm-core` / `sm-sys` / `sm-app` / `sm-elevate`，`windows-rs` 原生 API）。**原 Flutter/Dart 与 React/TS/Node 前端已彻底移除**，由 `crates/sm-core/tests/no_frontend_drift.rs` 守卫防回流（架构硬约束见 [`AGENTS.md §0`](../openspec/AGENTS.md)）。
> `src-tauri/`（Tauri 2 宿主）为过渡宿主（CI 仍构建并交付二进制，待 P3 移植完成后弃用）；`site/` 仅为纯 HTML 项目介绍页。**本文正文若描述 Flutter/Dart 实现，属 R-13 前历史归档、仅供回溯**；现行规范见 [`standards/README.md`](../standards/README.md)，任务追踪见 [`tasks.md`](../tasks.md)。

**Document Version**: 1.8.189
**Update Date**: 2026-10-21
**Author**: Sut
**Corresponding Application Version**: 1.8.189

## 1. Introduction

SysMaster-Pro is a professional performance and system optimization tool for Windows systems, providing comprehensive system monitoring, memory cleaning, and system optimization features.

## 2. Getting Started

### 2.1 Launching the Application

1. **Desktop Shortcut**: Double-click the SysMaster-Pro icon on your desktop
2. **Start Menu**: Find SysMaster-Pro in the Start menu and click it
3. **System Tray**: If the application is running in the background, click its icon in the system tray

### 2.2 Exiting the Application

1. **Main Window**: Click the close button in the upper-right corner of the main window
2. **System Tray**: Right-click the application icon in the system tray and select "Exit"
3. **Keyboard Shortcut**: Use the keyboard shortcut `Ctrl + Q` to exit the application

## 3. Main Features

### 3.1 Dashboard

The dashboard provides an overview of your system's performance, including CPU usage, memory usage, disk space, and network status.

### 3.2 Process Manager

Manage running processes:
- View a list of all running processes
- End selected processes
- Adjust process priorities
- View detailed process information

### 3.3 Performance Monitor

Monitor real-time system performance:
- View CPU, memory, disk, and network usage in real-time
- Switch between chart types (line chart, heat map, etc.)
- Generate performance reports
- Export performance data

### 3.4 System Cleaner

Clean up system junk files:
- Scan for removable files
- Perform cleaning operations
- Customize cleaning items

### 3.5 System Information

View detailed system information:
- System hardware and software information
- Export system information
- Refresh system information

### 3.6 System Optimization

Optimize system performance:
- Optimize startup items
- Optimize system services
- Optimize network settings
- Perform one-click optimization

### 3.7 Network Monitor

Monitor network status:
- View network upload/download speeds
- View network connection details
- View network traffic statistics
- Export network data

### 3.8 Scheduled Tasks

Manage scheduled tasks:
- Create new scheduled tasks
- Edit existing tasks
- Enable/disable tasks
- Delete tasks

### 3.9 Log Manager

Manage application logs:
- View application logs
- Search for specific logs
- Filter logs by level and date range
- Export logs

### 3.10 Maintenance Tasks

Perform system maintenance tasks:
- Execute maintenance tasks
- View maintenance history
- Generate maintenance reports

## 4. Settings

### 4.1 Opening the Settings Page

1. Click the "Settings" icon at the bottom of the left navigation
2. Or use the keyboard shortcut `Ctrl + ,` to open the settings page

### 4.2 Adjusting Application Settings

1. Select the settings category you want to adjust in the settings page
2. Modify the settings options
3. Click the "Save" button to apply the settings

### 4.3 Restoring Default Settings

1. Click the "Restore Default Settings" button in the settings page
2. Confirm the restore operation
3. Wait for the restore to complete

## 5. Keyboard Shortcuts

### 5.1 General Shortcuts

| Shortcut | Function |
|----------|----------|
| `Ctrl + Q` | Exit the application |
| `F1` | View help information |
| `Ctrl + ,` | Open settings page |
| `F5` | Refresh current content |

### 5.2 Module Switching Shortcuts

| Shortcut | Function |
|----------|----------|
| `Ctrl + 1` | Switch to Process Manager |
| `Ctrl + 2` | Switch to Performance Monitor |
| `Ctrl + 3` | Switch to System Cleaner |
| `Ctrl + 4` | Switch to System Information |
| `Ctrl + 5` | Switch to System Optimization |
| `Ctrl + 6` | Switch to Network Monitor |
| `Ctrl + 7` | Switch to Scheduled Tasks |
| `Ctrl + 8` | Switch to Log Manager |
| `Ctrl + 9` | Switch to Maintenance Tasks |

### 5.3 Function Shortcuts

| Shortcut | Function |
|----------|----------|
| `Del` | End process/delete scheduled task |
| `Ctrl + F` | Open search box |
| `Ctrl + A` | Select all |
| `Ctrl + C` | Copy |
| `Ctrl + V` | Paste |

## 6. Frequently Asked Questions

### 6.1 How to quickly switch between functional modules?

Use the keyboard shortcut `Ctrl + Number` to quickly switch to the corresponding functional module, where the number corresponds to the order of the modules in the left navigation.

### 6.2 How to view help information for the application?

Click the question mark icon in the upper-right corner of the main window, or use the keyboard shortcut `F1` to view help information for the current functional module.

### 6.3 How to export application data?

In each functional module, click the "Export" or "Generate Report" button in the top toolbar to export the corresponding data or report.

### 6.4 How to set the application to start automatically?

In the application settings page, select the "General" category and check the "Start automatically with system" option.

### 6.5 How to contact support?

If you encounter any issues while using SysMaster-Pro, you can contact our support team through the following methods:

## 7. Contact Information

If you have any questions or suggestions about this user guide, please contact us through the following methods:

- GitHub: [https://github.com/Tanox](https://github.com/Tanox)
- Email: support@sysmaster-pro.com

---

漏 2025 Sut. All rights reserved.
SysMaster-Pro - Professional Windows System Optimization Tool


