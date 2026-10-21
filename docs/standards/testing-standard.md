# 测试规范
**文档版本**: 1.8.189
**更新日期**: 2026-10-21
**作者**: Sut
**对应应用版本**: 1.8.189

> **🟢 Rust 重构（2026-10-15 启动）已完成并切换（当前 v1.8.189，[tasks.md §0](../tasks.md) M-24）**：项目已全面转用 **Rust + Tauri 2 + React/TS** 重写（R-13）。本文 **v1.8.x（Flutter/Dart）部分已转为历史归档（仅供回溯）**，行为契约与现行 Rust/TS 对照见「Rust/Tauri 对照（v2.0）」节，门禁为 `cargo clippy/fmt/test` + `tsc --noEmit` + `vitest`。

## Rust/Tauri 对照（v2.0）

| 本文（v1.8.x Flutter/Dart） | v2.0（Rust/Tauri） |
|---|---|
| 单测 `test/**/*_test.dart`（`flutter test`） | Rust：`crates/*/tests/*.rs`（`cargo test`）；前端：`src/**/*.test.tsx`（`vitest`） |
| Widget 测试 `test/widgets/` | React 组件测试（vitest + @testing-library/react） |
| 门禁 `flutter analyze` 优先 | 门禁 `cargo clippy -D warnings` + `cargo fmt --check` + `tsc --noEmit` |
| 覆盖率（`test_cov`/lcov，M2/M3 里程碑） | `cargo llvm-cov` / vitest coverage，门槛沿用 |

测试隔离、按行为命名、核心模块覆盖不达标不合并等**行为契约不变**；`_test.dart` 命名约定 v2.0 起分别由 Rust `tests/` 与 `*.test.ts(x)` 承接。

## 1. 测试目标
- 确保代码质量，减少 bug
- 提高代码覆盖率，确保核心功能被测试- 支持持续集成，确保代码变更不会破坏现有功能- 提供文档，说明功能的预期行为

## 2. 测试分类

> ⚠️ **勘误（2026-10-05）**：当前测试目录为 `test/services/`（业务逻辑单测）与 `test/widgets/`（组件 Widget 测试），`test/modules/`、`test/integration/`、`test/functional/` 子目录已不存在。T-14（v1.8.151）补齐 `MaintenanceExecutor` / `IdleTriggerService` 单测；T-15（v1.8.152）补齐组件 Widget 测试。

### 2.1 单元测试
- **测试对象**: 单个函数、类或服务- **测试范围**: 隔离测试，不依赖外部系统
- **测试文件位置**: `test/services/`
- **命名规范**: 测试文件以`_test.dart` 结尾
- **示例**: `test/services/maintenance_executor_test.dart`（T-14，v1.8.151）

### 2.2 集成/组件测试
- **测试对象**: 多个组件交互或组件渲染契约- **测试范围**: 组件层协作与边界取值
- **测试文件位置**: `test/widgets/` 与 `test/widget_test.dart`
- **命名规范**: 测试文件以`_test.dart` 结尾
- **示例**: `test/widgets/component_widget_test.dart`（T-15，v1.8.152）

### 2.3 功能测试
- **测试对象**: 完整功能流程
- **测试范围**: 从用户界面到后端逻辑的完整流程- **测试文件位置**: `test/functional/`
- **命名规范**: 测试文件以`_test.dart` 结尾
- **示例**: `test/functional/cleanup_memory_test.dart`

### 2.4 性能测试
- **测试对象**: 系统性能指标
- **测试范围**: 响应时间、资源使用等性能指标
- **测试文件位置**: `test/performance/`
- **命名规范**: 测试文件以`_test.dart` 结尾
- **示例**: `test/performance/memory_performance_test.dart`

## 3. 测试覆盖率要求- **核心功能模块**: 不低于 80%
- **非核心功能模块**: 不低于 60%
- **新增功能**: 必须添加测试用例
- **修复 bug**: 必须添加回归测试用例

## 4. 测试编写规范
### 4.1 测试方法命名
- 测试方法名以 `test` 开头- 方法名清晰表达测试的功能和预期结果- 示例：  ```dart
  test('cleanupMemory should return success when using simulate mode', () async {
    // 测试实现
  });
  ```

### 4.2 测试结构
- 使用 `setUp` 和 `tearDown` 进行测试准备和清理- 每个测试方法只测试一个功能点
- 使用 `group` 组织相关测试用例
- 示例：  ```dart
  group('MemoryCleanupService', () {
    late MemoryCleanupService service;
    
    setUp(() {
      service = MemoryCleanupService();
    });
    
    test('cleanupMemory should return success when using simulate mode', () async {
      final result = await service.cleanupMemory(CleanupLevel.light, simulate: true);
      expect(result.success, true);
    });
    
    test('optimizeMemoryAllocation should return success when using simulate mode', () async {
      final result = await service.optimizeMemoryAllocation(simulate: true);
      expect(result.success, true);
    });
  });
  ```

### 4.3 测试断言
- 使用 `expect` 函数进行断言
- 断言应清晰表达预期结果- 避免使用模糊断言
- 示例：  ```dart
  // 正确
  expect(result.success, true);
  expect(result.freedMemory, greaterThan(0));
  
  // 错误
  expect(result, isNotNull);
  ```

### 4.4 模拟测试
- 对于依赖外部系统的测试，使用模拟（mock）或模拟模式
- 模拟模式应提供`simulate` 参数
- 示例：  ```dart
  // 内存清理服务中的模拟模式实现
  Future<MemoryCleanupResult> cleanupMemory(CleanupLevel level, {bool simulate = false}) async {
    if (simulate) {
      // 模拟清理操作，不执行实际系统命令
      return MemoryCleanupResult(
        success: true,
        freedMemory: 500 * 1024 * 1024, // 模拟释放500MB内存
        // ...
      );
    } else {
      // 实际清理操作
      // ...
    }
  }
  ```

## 5. 测试执行
### 5.1 运行单元测试
```bash
flutter test test/modules/
```

### 5.2 运行集成测试
```bash
flutter test test/integration/
```

### 5.3 运行所有测试```bash
flutter test
```

### 5.4 生成测试覆盖率报告```bash
flutter test --coverage
```

## 6. 测试最佳实践### 6.1 测试隔离
- 每个测试应该是独立的
- 测试之间不应该共享状态- 测试执行顺序不应该影响测试结果
### 6.2 测试可读性- 测试代码应该易于理解
- 测试方法名应该清晰表达测试意图- 添加必要的注释说明测试目的
### 6.3 测试可维护性- 避免重复测试代码
- 使用测试工具类和辅助方法
- 测试代码应该与生产代码同步更新
### 6.4 测试性能
- 测试应该快速执行- 避免在测试中使用长时间等待- 使用模拟模式加速测试执行
## 7. 测试工具
### 7.1 测试框架
- **Flutter Test**: 核心测试框架
- **Mockito**: 用于创建 mock 对象
- **Mocktail**: 轻量级 mock 框架

### 7.2 测试辅助工具
- **TestWidgetsFlutterBinding**: 用于 widget 测试
- **FakeAsync**: 用于测试异步代码
- **IntegrationTestWidgetsFlutterBinding**: 用于集成测试

## 8. 测试流程
### 8.1 开发流程中的测试 1. 编写功能代码
2. 编写对应的测试用例 3. 运行测试确保通过
4. 提交代码和测试用例
### 8.2 持续集成中的测试
1. 代码提交触发 CI 流程
2. 运行所有测试用例 3. 生成测试覆盖率报告 4. 检查测试覆盖率是否达到要求
5. 测试通过后才能合并代码
### 8.3 回归测试
1. 修复 bug 后，运行相关测试用例
2. 运行所有测试确保没有引入新的 bug
3. 添加回归测试用例，防止 bug 再次出现

## 9. 测试用例设计
### 9.1 等价类划分- 将输入数据划分为等价类- 从每个等价类中选取代表性数据进行测试- 示例：  ```dart
  // 测试不同清理级别
  test('cleanupMemory should handle light cleanup level', () async {
    final result = await service.cleanupMemory(CleanupLevel.light, simulate: true);
    expect(result.success, true);
  });
  
  test('cleanupMemory should handle medium cleanup level', () async {
    final result = await service.cleanupMemory(CleanupLevel.medium, simulate: true);
    expect(result.success, true);
  });
  
  test('cleanupMemory should handle deep cleanup level', () async {
    final result = await service.cleanupMemory(CleanupLevel.deep, simulate: true);
    expect(result.success, true);
  });
  ```

### 9.2 边界值分析- 测试输入的边界值- 测试输出的边界值- 示例：  ```dart
  // 测试内存使用率的边界值  test('memoryUsage should return 0 when no memory is used', () async {
    // 模拟内存使用率为 0 的情况    final result = await service.getMemoryUsage();
    expect(result.memoryUsagePercent, 0.0);
  });
  
  test('memoryUsage should return 100 when all memory is used', () async {
    // 模拟内存使用率为 100% 的情况    final result = await service.getMemoryUsage();
    expect(result.memoryUsagePercent, 100.0);
  });
  ```

### 9.3 错误处理测试
- 测试异常情况
- 测试错误返回值- 示例：  ```dart
  test('cleanupMemory should handle command execution failure', () async {
    // 模拟命令执行失败的情况    final result = await service.cleanupMemory(CleanupLevel.light, simulate: false);
    // 验证错误处理逻辑
    expect(result.success, false);
    expect(result.message, contains('失败'));
  });
  ```

## 10. 测试报告
### 10.1 测试结果报告
- 包含测试通过/失败数量
- 包含测试覆盖率数据- 包含测试执行时间
- 示例：  ```
  Test results:
  - Total tests: 22
  - Passed: 22
  - Failed: 0
  - Coverage: 40%
  - Execution time: 1.2s
  ```

### 10.2 测试覆盖率报告- 生成 HTML 格式的覆盖率报告
- 报告包含每个文件的覆盖率数据
- 报告包含未覆盖的代码- 示例命令：  ```bash
  flutter test --coverage
  genhtml coverage/lcov.info -o coverage/html
  ```

## 11. 测试维护
### 11.1 定期运行测试
- 开发过程中定期运行测试
- 代码合并前必须运行所有测试- 定期运行回归测试

### 11.2 测试用例更新
- 代码修改时，同步更新相关测试用例
- 功能变更时，更新测试用例的预期结果- 移除不再适用的测试用例
### 11.3 测试用例优化
- 优化测试执行速度
- 合并相似的测试用例- 提高测试用例的可读性
## 12. 测试工具配置
### 12.1 pubspec.yaml 配置
```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  mockito:
    ^5.4.2
  build_runner:
    ^2.4.6
  integration_test:
    sdk: flutter
  flutter_driver:
    sdk: flutter
```

### 12.2 测试运行配置
- IDE 中配置测试运行环境- CI 系统中配置测试运行流程- 配置测试超时时间
- 示例：  ```yaml
  # GitHub Actions 配置
  name: Test
  
  on: [push, pull_request]
  
  jobs:
    test:
      runs-on: windows-latest
      
      steps:
        - uses: actions/checkout@v3
        - uses: subosito/flutter-action@v2
          with:
            flutter-version: '3.13.0'
        - run: flutter pub get
        - run: flutter test
        - run: flutter test --coverage
  ```

## 13. 版本历史

| 版本号 | 更新日期   | 更新内容                                                                 | 作作者|
| ------ | ---------- | ------------------------------------------------------------------------ | ---- |
| 1.1.0  | 2026-04-13 | 更新测试规范，添加性能测试分类，完善测试流程和配置                         | Sut  |
| 1.0.13 | 2026-01-10 | 完善测试规范，确保与代码实现同步                                        | Sut  |
| 1.0.11 | 2025-12-18 | 实现了所有功能模块的测试用例，包括单元测试和集成测试                       | Sut  |
| 1.0.6  | 2025-11-29 | 完善测试规范，添加测试用例设计方法和测试报告格式                            | Sut  |
| 1.0.0  | 2025-03-01 | 初始版本发布，包含核心测试规范                                         | Sut  |
