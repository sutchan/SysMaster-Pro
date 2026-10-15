# 数据模型与状态管理规范**文档版本**: 1.8.166
**更新日期**: 2026-10-15
**作者**: Sut
**对应应用版本**: 1.8.166

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../tasks.md) M-24）前仍有效；行为契约（openspec spec + 验证清单）不变，v2.0 切换后本规范按 Rust 工序收口（cargo clippy/fmt/test + tsc + vitest）。

## Rust/Tauri 对照（v2.0）

| 本文（v1.8.x Flutter/Dart） | v2.0（Rust/Tauri） |
|---|---|
| Provider + `ChangeNotifier`（`notifyListeners()`） | 前端 **Zustand**（React 18）+ Tauri `commands`/`events` 同步状态 |
| `lib/models/` 不可变模型（`final` + `fromMap/toMap`） | Rust `struct` + `serde`（`Serialize/Deserialize`），或前端 TS 类型 |
| 禁 `dynamic`、空安全（`?`/`!`） | Rust 静态类型 + `Option<T>`/`Result<T,E>`（编译期保证） |
| `providers/` 目录 | `src/store/`（Zustand slices）；后端状态在 `crates/` |

模型不可变、类型安全、状态集中管理三条**行为契约不变**，仅实现载体从 Provider 换为 Zustand + Tauri IPC。

## 1. 概述

本文档定义了 SysMaster-Pro 项目的数据模型设计规范和状态管理规范，确保数据层设计的一致性、可维护性和可测试性。
## 2. 数据模型规范

### 2.1 模型分类

| 分类 | 目录 | 说明 |
|------|------|------|
| 领域模型 | `lib/models/` | 业务领域相关的数据模型|
| 进程模型 | `lib/models/process/` | 进程相关的数据模型|
| 服务返回模型 | 随服务定义| API 响应数据结构 |

### 2.2 模型设计原则

- **单一职责**: 每个模型只表示一个业务概念- **不可变性**: 优先使用不可变对象（使用 `final`）- **可序列化**: 支持 JSON 序列化和反序列化
- **类型安全**: 使用明确的类型定义，避免 `dynamic`
- **空安全**: 正确处理可空类型

### 2.3 模型命名规范

- 模型类名使用大驼峰命名法：`ProcessInfo`、`MemoryUsage`
- 模型文件使用小驼峰命名法：`process_info.dart`、`memory_usage.dart`
- 枚举类名使用大驼峰，枚举值使用小驼峰）
```dart
enum CleanupLevel {
  light,
  medium,
  deep,
}
```

### 2.4 模型结构规范

每个模型类应包含：1. **属性定义**: 使用 `final` 修饰符2. **构造函数**: 推荐使用 `required` 命名参数
3. **序列化方法**: `fromMap()` 和 `toMap()`
4. **文档注释**: 类和关键属性添加 Dartdoc 注释

```dart
/// 内存使用状态模型 class MemoryUsage {
  /// 总物理内存（字节）  final int totalMemory;
  
  /// 可用物理内存（字节）
  final int availableMemory;
  
  /// 内存使用率（0-100）  final double memoryUsagePercent;

  /// 创建内存使用状态  const MemoryUsage({
    required this.totalMemory,
    required this.availableMemory,
    required this.memoryUsagePercent,
  });

  /// 从 Map 反序列化
  factory MemoryUsage.fromMap(Map<String, dynamic> map) {
    return MemoryUsage(
      totalMemory: map['totalMemory'] as int,
      availableMemory: map['availableMemory'] as int,
      memoryUsagePercent: (map['memoryUsagePercent'] as num).toDouble(),
    );
  }

  /// 序列化为 Map
  Map<String, dynamic> toMap() {
    return {
      'totalMemory': totalMemory,
      'availableMemory': availableMemory,
      'memoryUsagePercent': memoryUsagePercent,
    };
  }
}
```

### 2.5 嵌套模型规范

对于复杂数据结构，使用嵌套模型：

```dart
class ProcessDetail extends ProcessInfo {
  final List<String> modules;
  final List<NetworkConnection> networkConnections;
  
  ProcessDetail({
    required super.pid,
    required super.name,
    required this.modules,
    required this.networkConnections,
  });
}
```

### 2.6 模型验证规范

在构造函数或专用方法中进行数据验证：

```dart
class ProcessInfo {
  final int pid;
  
  ProcessInfo({required this.pid}) {
    if (pid <= 0) {
      throw ArgumentError('进程ID必须大于0');
    }
  }
}
```

## 3. 状态管理规范
### 3.1 状态管理策略
| 场景 | 推荐方案 | 说明 |
|------|----------|------|
| 全局状态 | Provider | 跨组件共享的状态 |
| 局部状态 | StatefulWidget | 组件内部状态 |
| 异步数据流 | Stream + StreamBuilder | 实时数据更新 |
| 复杂业务逻辑 | 自定义 Provider | 封装业务逻辑 |

### 3.2 Provider 命名规范

- Provider 类名以 `Provider` 结尾：`PerformanceMonitorProviderr`
- Provider 文件以 `_provider.dart` 结尾：`performance_monitor_provider.dart`

### 3.3 Provider 实现规范

```dart
/// 性能监控状态管理类 class PerformanceMonitorProviderr extends ChangeNotifier {
  final PerformanceMonitor _monitor;
  CpuPerformanceData? _cpuData;
  
  /// CPU性能数据
  CpuPerformanceData? get cpuData => _cpuData;

  PerformanceMonitorProviderr() : _monitor = PerformanceMonitor() {
    _initialize();
  }

  Future<void> _initialize() async {
    await _monitor.initialize();
    _monitor.cpuDataStream.listen((data) {
      _cpuData = data;
      notifyListeners();
    });
  }

  Future<void> startMonitoring() => _monitor.startMonitoring();
  
  Future<void> stopMonitoring() => _monitor.stopMonitoring();

  @override
  void dispose() {
    _monitor.close();
    super.dispose();
  }
}
```

### 3.4 状态更新规则
- 使用 `notifyListeners()` 通知状态变化- 状态更新应遵循不可变原则- 避免在 build 方法中更新状态
### 3.5 Provider 依赖注入

在 `main.dart` 中统一配置
```dart
void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PerformanceMonitorProviderr()),
        ChangeNotifierProvider(create: (_) => ProcessManagerProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: const MyApp(),
    ),
  );
}
```

### 3.6 状态使用规则
```dart
class PerformanceScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PerformanceMonitorProviderr>(context);
    final cpuData = provider.cpuData;
    
    return Scaffold(
      body: cpuData != null 
          ? Text('CPU: ${cpuData.usage}%')
          : const CircularProgressIndicator(),
    );
  }
}
```

## 4. 数据持久化规范
### 4.1 存储方案

| 数据类型 | 存储方式 | 说明 |
|----------|----------|------|
| 设置数据 | SharedPreferences | 轻量级键值存储|
| 历史记录 | SQLite | 结构化数据存储|
| 日志数据 | 文件存储 | 文本日志 |

### 4.2 数据迁移

数据库 schema 变更时应提供迁移脚本
```dart
// 数据库版本管理 final database = await openDatabase(
  'sysmaster.db',
  version: 2,
  onCreate: (db, version) {
    // 创建初始表  },
  onUpgrade: (db, oldVersion, newVersion) {
    // 迁移逻辑
    if (oldVersion < 2) {
      db.execute('ALTER TABLE history ADD COLUMN new_column TEXT');
    }
  },
);
```

## 5. 数据流规范
### 5.1 单向数据流
```
UI Layer → Provider → Service → Model

### 5.2 数据更新流程

1. 用户操作触发状态更新2. Provider 调用 Service 方法
3. Service 处理业务逻辑
4. Service 返回数据模型
5. Provider 更新状态并通知监听器6. UI 根据新状态重新渲染
### 5.3 错误处理流程

```dart
try {
  final result = await _service.cleanupMemory(level);
  _cleanupResult = result;
  notifyListeners();
} catch (e) {
  _error = e.toString();
  notifyListeners();
}
```

## 6. 最佳实践
### 6.1 模型复用

- 相似模型可使用继承或组合
- 避免重复定义相同的数据结构
### 6.2 状态管理边界
- 最小化全局状态- 将状态放在最合适的层级

### 6.3 性能优化

- 使用 `const` 构造函数- 避免不必要的状态更新- 使用 `select` 监听特定状态变化
### 6.4 测试支持

- 状态管理类应易于测试- 提供模拟数据支持

## 7. 版本历史

| 版本号 | 更新日期 | 更新内容 | 作者 |
|--------|----------|----------|------|
| 1.0.0 | 2026-05-21 | 初始版本，定义数据模型和状态管理规范| Sut |
