# 开发规范

**文档版本**: 1.1.0
**更新日期**: 2026-01-07 15:56
**作者**: Sut
**对应应用版本**: 1.0.13

## 1. 代码规范

### 1.1 Dart 代码规范

#### 1.1.1 代码格式

- 缩进使用 2 个空格
- 每行不超过 80 个字符
- 方法参数超过 3 个时，每行一个参数
- 代码块使用大括号，即使只有一行代码
- 操作符前后加空格

**示例**:

```dart
class PerformanceMonitor {
  final int _refreshInterval;
  late Timer _timer;

  PerformanceMonitor(this._refreshInterval);

  Future<void> startMonitoring() async {
    // 初始化资源
    await _initializeResources();
    // 启动定时器
    _timer = Timer.periodic(
      Duration(seconds: _refreshInterval),
      (_) => _collectPerformanceData(),
    );
  }

  void _collectPerformanceData() {
    // 收集 CPU 数据
    _collectCpuData();
    // 收集内存数据
    _collectMemoryData();
  }
}
```

#### 1.1.2 命名规范

- **类名**: 使用大驼峰命名法（UpperCamelCase）
  ```dart
  class SystemCleanup {
    // 类实现
  }
  ```
- **方法名/函数名**: 使用小驼峰命名法（lowerCamelCase）
  ```dart
  void optimizeMemory() {
    // 方法实现
  }
  ```
- **私有方法/变量**: 以下划线开头
  ```dart
  void _privateMethod() {
    // 私有方法实现
  }
  ```
- **变量名**: 使用小驼峰命名法
  ```dart
  final String appName = 'SysMaster-Pro';
  int counter = 0;
  ```
- **布尔变量**: 以 is/has 开头
  ```dart
  bool isRunning = false;
  bool hasPermission = true;
  ```
- **常量**: 使用全大写加下划线分隔
  ```dart
  const int MAX_RETRY_COUNT = 3;
  const String DEFAULT_THEME = 'light';
  ```

#### 1.1.3 注释规范
- 类和方法必须添加文档注释（///）
- 复杂逻辑添加行内注释（//）
- 注释与代码保持一致
- 主要使用中文注释

**示例**:
```dart
/// 性能监控类，负责收集和分析系统性能数据
class PerformanceMonitor {
  /// 刷新间隔（秒）
  final int _refreshInterval;
  /// 定时器
  late Timer _timer;

  /// 创建性能监控实例
  /// [refreshInterval] 数据刷新间隔（秒）
  PerformanceMonitor(this._refreshInterval);

  /// 启动性能监控
  Future<void> startMonitoring() async {
    // 初始化资源
    await _initializeResources();
    // 启动定时器
    _timer = Timer.periodic(
      Duration(seconds: _refreshInterval),
      (_) => _collectPerformanceData(),
    );
  }
}
```

### 1.2 文件命名规范
- **类文件**: 小驼峰命名法，如 system_cleanup.dart
- **测试文件**: 类名 + _test.dart，如 system_cleanup_test.dart
- **配置文件**: 小写字母加下划线，如 app_config.yaml
- **资源文件**: 小写字母加下划线，如 error_icon.png

### 1.3 目录结构规范
- **lib/models**: 数据模型类
- **lib/modules**: 核心功能模块
- **lib/services**: 服务类，处理业务逻辑
- **lib/utils**: 工具类和函数
- **lib/pages**: 页面组件
- **lib/widgets**: 通用组件
- **test**: 测试文件
- **scripts**: 脚本文件
- **reports**: 报告文件
- **docs**: 文档文件
- **build**: 构建脚本
- **dist**: 构建产物

## 2. 代码质量

### 2.1 错误处理
- 使用 try-catch 处理异常
- 自定义异常类，提供详细错误信息
- 记录错误日志
- 向用户提供友好的错误提示

**示例**:
```dart
Future<void> optimizeSystem() async {
  try {
    await _cleanupTempFiles();
    await _optimizeRegistry();
    await _defragmentDisk();
  } on FileSystemException catch (e) {
    _logger.error('文件系统错误: ${e.message}', 'SystemOptimizer');
    throw CustomError(
      type: ErrorType.fileOperation,
      message: '清理临时文件失败',
      details: e.message,
      originalError: e,
    );
  } catch (e) {
    _logger.error('系统优化失败: $e', 'SystemOptimizer');
    throw CustomError(
      type: ErrorType.unknown,
      message: '系统优化失败',
      details: '未知错误',
      originalError: e,
    );
  }
}
```

### 2.2 测试规范
- 为所有核心功能编写单元测试
- 测试覆盖率目标：核心模块 > 80%
- 使用 mockito 模拟依赖
- 测试文件与源文件对应
- 测试方法命名：test + 测试内容

**示例**:
```dart
void main() {
  group('SystemCleanup', () {
    test('cleanupTempFiles should return true on success', () async {
      // 准备测试数据
      final systemCleanup = SystemCleanup();
      // 执行测试
      final result = await systemCleanup.cleanupTempFiles();
      // 验证结果
      expect(result, isTrue);
    });
  });
}
```

### 2.3 性能优化
- 避免频繁的 I/O 操作
- 使用缓存减少重复计算
- 优化数据库查询
- 使用异步编程处理耗时操作
- 避免内存泄漏

## 3. 架构设计

### 3.1 模块化设计
- 每个功能模块独立封装
- 模块间通过接口通信
- 低耦合，高内聚
- 便于扩展和维护

### 3.2 依赖注入
- 使用 Provider 或 Riverpod 进行状态管理
- 避免硬编码依赖
- 便于测试和替换

### 3.3 分层架构
- **表示层**: 页面和组件
- **业务逻辑层**: 服务类
- **数据访问层**: 数据模型和存储
- **基础设施层**: 工具类和外部依赖

## 4. 文档规范

### 4.1 代码文档
- 每个类和方法都要有文档注释
- 文档注释包含功能描述、参数说明、返回值说明
- 使用 Dartdoc 格式

### 4.2 项目文档
- 使用 Markdown 格式
- 保持文档与代码一致
- 定期更新文档
- 使用 OpenSpec 目录结构

### 4.3 CHANGELOG
- 记录所有版本变更
- 使用语义化版本号
- 按照格式记录每个版本的变更内容

**示例**:
```markdown
# CHANGELOG
## 1.0.10 (2025-12-14)
### 新增功能
- 新增内存清理功能
- 新增启动项管理功能
### 修复问题
- 修复了系统监控模块的内存泄漏问题
- 修复了磁盘分析模块的计算错误
### 优化
- 优化了性能监控模块的响应速度
- 优化了用户界面
```

## 5. 版本控制

### 5.1 Git 规范
- 分支命名：feature/功能名、bugfix/问题描述
- 提交信息：简洁明了，使用中文
- 每个提交只包含一个功能或修复
- 定期合并到主分支

### 5.2 版本号规范
- 使用语义化版本号（SemVer）：MAJOR.MINOR.PATCH
- MAJOR：不兼容的破坏性变更
- MINOR：向下兼容的新功能
- PATCH：向下兼容的问题修复

## 6. 构建与发布

### 6.1 构建流程
- 清理工作区
- 运行测试
- 构建应用
- 生成构建报告

### 6.2 发布流程
- 编写发布说明
- 更新版本号
- 运行自动化测试
- 构建发布版本
- 部署应用

## 7. 安全规范
- 避免硬编码敏感信息
- 使用安全的 API 调用
- 验证用户输入
- 加密存储敏感数据
- 定期更新依赖

## 8. 持续集成/持续部署
- 配置 CI/CD 流程
- 自动运行测试
- 自动构建和部署
- 生成构建报告

## 9. 团队协作
- 遵循代码审查流程
- 使用统一的开发工具和配置
- 定期召开团队会议
- 共享知识和经验

## 10. 代码审查
- 审查代码格式和命名
- 审查错误处理
- 审查性能优化
- 审查安全性
- 审查测试覆盖率

## 11. 维护规范
- 定期更新依赖
- 修复已知问题
- 优化性能
- 改进用户体验
- 文档更新

## 12. 附则
- 本规范适用于 SysMaster-Pro 项目的所有开发人员
- 本规范会根据项目进展定期更新
- 如有疑问，请咨询项目负责人

**最后更新时间**: 2025-12-22
**版本**: 1.1.0

© 2025 Sut. All rights reserved.
SysMaster-Pro - Professional Windows System Optimization Tool
