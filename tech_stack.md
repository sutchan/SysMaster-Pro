# SysMaster-Pro 技术栈文档



## 1. 项目概述

SysMaster-Pro 是基于 Flutter 开发的 Windows 系统性能优化工具，提供性能监控、内存清理、系统优化等功能。



## 2. 核心技术栈



### 2.1 基础框架

| 技术               | 版本 | 用途                           |                               | 源                                       | 版本         | 用途                                     | 来源 |

| ------------------ | ---- | ------------------------------ | ----------------------------- | ---------------------------------------- | ------------ |

| **Drtt* > =.33.0   |      | 开发语言 开发[p u pubspec.yaml | bspec.yaml:7](pubspec.yaml:7) |

| **Ftl              | 3.*. | >=3                            | pubspec.yaml                  | .0.0                                     | 跨平台UI框架 | [pubspec.yaml:10-11](pubspec.yaml:10-11) |

| **terFalu Loianlza | to   | *   内置    本a地化.支a持      |                               | [pubspec.yaml:12-13](pubspec.yaml:12-13) |



### 2.2 状态管理

| 技术              | 版本   |     | 版本溯源    | 用途                               | 来源 |

| ----------------- | ------ | --- | ----------- | ---------------------------------- |

| Pr**Provid 6er*0* | ^6.1.0 | 理  | ubspec.yaml | [pubspec.yaml:14](pubspec.yaml:14) |



### 2.3 系统交互

| 技术                       | 版本                | 用途         | 源                                 |                                    | 版本                  | 用途                    | 来源 |

| -------------------------- | ------------------- | ------------ | ---------------------------------- | ---------------------------------- | --------------------- |

| *rMaersialn                | ign 3 *             | 内置         |                                    | 设计规范                           | [mama.dart7r5i-7.dart | 9](lib/main.dart:75-79) |

| **Ft Chart**               | ^.... 1  图表可视化 | pubspe       | aml                                | [pubspec.yaml:21](pubspec.yaml:21) |

| *in*Wiowan Manag 0.4.er* * | ^0.4.2              | ec 窗口m管理 | [pubspec.yaml:22](pubspec.yaml:22) |



### 2.4 数据处理与存储

| 技术                         | 版本   | 用途            |        | 源                                 | 版本 | 用途 | 来源 |

| ---------------------------- | ------ | --------------- | ------ | ---------------------------------- | ---- |

| *ha*Shedre Preferenc 2es*2*  | ^2.2储 | pub置数据c.yaml | 持久化 | [pubspec.yaml:17](pubspec.yaml:17) |

| *at*thro Provid 2.1.3 er*件* | ^2.1.3 | 文.y件路径      | 管理   | [pubspec.yaml:16](pubspec.yaml:16) |



### 2.5 网络与通信

| 技术                  | 版本     | 用途      |                                    | 版本       | 用途                               | 来源 |

| --------------------- | -------- | --------- | ---------------------------------- | ---------- |

| *io*D 5.4i3           | 网络请o* | *         | ^5.4.yaml                          | HTTP客户端 | [pubspec.yaml:20](pubspec.yaml:20) |

| **URLau Launch 6er*5* | ^6. 链   | p接b打开e | [pubspec.yaml:23](pubspec.yaml:23) |



### 2.6 数据可视化

| 技术 | 版本 | 用途 | 溯 | 版 | 用途 | 来源 |

| ---- | ---- ||------|

| fl_chart | 1.1.1 | 图表绘制 | pubspec.yaml |



### 2.7 工具库

| 技术 | 版本 | 用途 | 溯源 |

|------|------|------|------|

| intl | 0.20.2 | 国际化支持 | pubspec.yaml |

| flutter_localizations | - | 本地化支持 | main.dart |



## 3. 架构设计



### 3.1 分层架构

```

┌─────────────────────────────────────────────────┐

│                   Presentation                  │

│  (UI组件、页面、布局)                            │

├─────────────────────────────────────────────────┤

│                     State                       │

│  (Provider 状态管理)                              │

├─────────────────────────────────────────────────┤

│                Business Logic                   │

│  (Services 业务逻辑层)                            │

├─────────────────────────────────────────────────┤

│                     Data                        │

│  (Models 数据模型)                                │

├─────────────────────────────────────────────────┤

│               System Interaction                │

│  (系统命令调用、Windows API交互)                   │

└─────────────────────────────────────────────────┘

```



### 3.2 核心模块架构



#### 3.2.1 性能监控模块

```

PerformanceMonitorPage (UI)

       ↓

PerformanceMonitorProvider (State)

       ↓

PerformanceMonitorService (Business Logic)

       ↓

System Commands (wmic, etc.) (System Interaction)

```



#### 3.2.2 启动项管理模块

```

StartupManagerPage (UI)

       ↓

StartupManagerProvider (State)

       ↓

StartupManagerService (Business Logic)

       ↓

Windows Registry + Startup Folders (System Interaction)

```



### 3.3 设计模式



1. **单例模式**：服务层（Services）采用单例模式，确保全局只有一个实例

   - 示例：`PerformanceMonitorService`、`StartupManagerService`



2. **工厂模式**：用于创建对象实例

   - 示例：`StartupApp.fromJson()`



3. **观察者模式**：使用 Stream 进行实时数据更新

   - 示例：`PerformanceMonitorService.performanceStream`



4. **依赖注入**：使用 Provider 进行依赖注入

   - 示例：`MultiProvider` 在 `main.dart` 中配置



## 4. 核心功能实现



### 4.1 性能监控

- **实现方式**：通过定期调用 Windows 系统命令（wmic）获取 CPU、内存、磁盘、网络等性能数据

- **更新频率**：每秒更新一次

- **数据流转**：系统命令 → Service → Stream → Provider → UI



### 4.2 启动项管理

- **实现方式**：

  - 从 Windows 注册表读取启动项

  - 从启动文件夹读取快捷方式

  - 使用 `reg` 命令修改注册表

- **支持操作**：查看、启用、禁用、添加、删除启动项



### 4.3 日志管理

- **实现方式**：自定义日志管理器，支持不同日志级别

- **日志存储**：本地文件存储

- **日志级别**：Info、Warning、Error



## 5. 开发工具链



| 工具 | 用途 | 溯源 |

|------|------|------|

| Visual Studio Code | 主要开发工具 | - |

| Flutter SDK | 开发框架 | - |

| Dart SDK | 开发语言 | - |

| Git | 版本控制 | - |

| flutter_test | 测试框架 | pubspec.yaml |

| flutter_lints | 代码检查 | pubspec.yaml |



## 6. 构建与部署



### 6.1 构建命令

- 开发运行：`flutter run`

- 发布构建：`flutter build windows --release`



### 6.2 部署方式

- 构建产物：`build/windows/runner/Release/`

- 发布目录：`dist/`



## 7. 代码质量与测试



### 7.1 代码规范

- 遵循 Dart 官方代码规范

- 使用 `flutter_lints` 进行代码检查

- 函数和类都有详细的注释



### 7.2 测试策略

- 单元测试：测试核心功能模块

- 集成测试：测试模块间的交互

- UI 测试：测试用户界面



## 8. 未来技术规划



1. **性能优化**：

   - 优化系统命令调用频率

   - 实现更高效的数据处理算法



2. **功能扩展**：

   - 添加更多系统优化功能

   - 支持更多系统信息监控

   - 实现远程监控功能



3. **技术升级**：

   - 升级到 Flutter 4.x

   - 考虑使用 Riverpod 替代 Provider

   - 实现 CI/CD 流水线



4. **用户体验**：

   - 优化界面设计

   - 提高响应速度

   - 支持更多主题定制



## 9. 依赖关系图



```

Flutter SDK ──┬── flutter_localizations

              ├── provider

              ├── intl

              ├── path_provider

              ├── shared_preferences

              ├── process_run

              ├── system_info2

              ├── dio

              ├── fl_chart

              ├── window_manager

              └── url_launcher

```



## 10. 关键文件清单



| 文件路径 | 用途 |

|----------|------|

| lib/main.dart | 应用入口文件 |

| lib/models/startup_app.dart | 启动项数据模型 |

| lib/services/performance_monitor_service.dart | 性能监控服务 |

| lib/services/startup_manager_service.dart | 启动项管理服务 |

| lib/providers/ | 状态管理 providers |

| lib/pages/ | 页面组件 |

| pubspec.yaml | 项目依赖配置 |

| openspec/ | 项目规范文档 |



---



**文档版本**：1.0.0

**更新日期**：2025-12-23

**作者**：Sut

