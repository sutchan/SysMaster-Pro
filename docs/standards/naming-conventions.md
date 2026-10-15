# 命名与代码风格规范

**文档版本**: 1.8.166
**更新日期**: 2026-10-15
**作者**: Sut
**对应应用版本**: 1.8.166

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../tasks.md) M-24）前仍有效；行为契约（openspec spec + 验证清单）不变，v2.0 切换后本规范按 Rust 工序收口（cargo clippy/fmt/test + tsc + vitest）。

## Rust/Tauri 对照（v2.0）

- 文件命名：Dart 小驼峰 `memoryCleaner.dart` → Rust **snake_case** `memory_cleaner.rs`、TS **kebab/小驼峰**按前端约定（clippy/cargo fmt 强制 Rust 侧）。
- 函数/方法：小驼峰不变（Rust 同为 snake_case，clippy 强制）；类型/结构体：大驼峰 UpperCamelCase（Rust 同构）。
- 常量：`MAX_RETRY_COUNT` 全大写蛇形（Rust 同为 SCREAMING_SNAKE_CASE）。
- 布尔 `is/has` 前缀、私有可见性（`_` 前缀 → Rust `pub(crate)`/模块私有）语义不变。
- 风格门禁：`cargo fmt --check` + `cargo clippy -D warnings`（v2.0 起替代 `flutter analyze`）。

## 1. 命名规范
### 1.1 文件命名
- 使用**小驼峰命名法**
- 文件名应能清晰表达文件的功能
- 示例：
  - 正确：`performanceMonitor.dart`、`memoryCleaner.dart`
  - 错误：`PerformanceMonitor.dart`、`memory_cleaner.dart`
### 1.2 类名命名
- 使用**大驼峰命名法**
- 类名应使用名词或名词短语
- 示例：
  - 正确：`MemoryMonitorService`、`SystemInfoMonitor`
  - 错误：`memoryMonitorService`、`system_info_monitor`
### 1.3 函数/方法命名
- 使用**小驼峰命名法**
- 函数名应使用动词或动词短语
- 私有方法以下划线开头
- 示例：
  - 正确：`cleanupMemory()`、`_updateMonitorData()`
  - 错误：`CleanupMemory()`、`update_monitor_data()`
### 1.4 变量命名
- 使用**小驼峰命名法**
- 变量名应清晰表达变量的用途
- 布尔变量以 `is` 或 `has` 开头
- 常量全大写，单词之间用下划线分隔
- 示例：
  - 正确：`availableMemory`、`isEnabled`、`MAX_RETRY_COUNT`
  - 错误：`AvailableMemory`、`enabled`、`maxRetryCount`
### 1.5 枚举命名
- 枚举类名使用**大驼峰命名法**
- 枚举值使用**小驼峰命名法**
- 示例：
  ```dart
  enum CleanupLevel {
    light,
    medium,
    deep,
  }
  ```
## 2. 代码风格
### 2.1 缩进与换行
- 使用 2 空格缩进
- 每行不超过 80 字符
- 大括号 `{` 不单独换行
- 示例：
  ```dart
  // 正确
  void cleanupMemory() {
    if (condition) {
      // 代码
    }
  }
  // 错误
  void cleanupMemory()
  {
    if (condition)
    {
      // 代码
    }
  }
  ```
### 2.2 注释规范
- 类和方法必须添加 Dartdoc 注释
- 注释语言使用中文
- 注释应简洁明了，解释 "为什么" 而不是 "是什么"
- 示例：
  ```dart
  /// 清理内存
  /// 功能：根据指定级别清理系统内存，释放被占用的物理内存
  /// 参数：
  ///   - level: 清理级别
  ///   - simulate: 是否模拟清理操作
  Future<MemoryCleanupResult> cleanupMemory(CleanupLevel level, {bool simulate = false}) async {
    // 实现
  }
  ```
### 2.3 导入顺序
- 标准库 → 第三方库 → 本地库
- 按字母顺序排序
- 示例：
  ```dart
  import 'dart:async';
  import 'dart:io';
  
  import 'package:flutter/material.dart';
  import 'package:provider/provider.dart';
  
  import '../models/system_info.dart';
  import '../modules/log_manager.dart';
  ```
### 2.4 空行使用
- 类成员之间空一行
- 函数体内部逻辑块之间空一行
- 不同功能的代码块之间空一行
- 示例：
  ```dart
  class MemoryCleanupService {
    /// 清理内存
    Future<MemoryCleanupResult> cleanupMemory(CleanupLevel level, {bool simulate = false}) async {
      final startTime = DateTime.now();
      String message = '';
      try {
        // 清理前获取内存状态
        final memoryMonitor = MemoryMonitorService();
        final beforeCleanup = await memoryMonitor.getMemoryUsage();
        // 清理逻辑
        if (simulate) {
          // 模拟清理
        } else {
          // 实际清理
        }
        // 清理后处理
        // ...
      } catch (e) {
        // 错误处理
      }
    }
    /// 优化内存分配
    Future<MemoryOptimizationResult> optimizeMemoryAllocation({bool simulate = false}) async {
      // 实现
    }
  }
  ```
## 3. Flutter 特有规范
### 3.1 Widget 设计
- 优先使用 StatelessWidget
- 单个 Widget 不超过 200 行
- 使用 `const` 构造函数优化性能
- 避免在 build 方法中创建新对象
- 示例：
  ```dart
  // 正确
  class MyWidget extends StatelessWidget {
    const MyWidget({Key? key, required this.title}) : super(key: key);
    
    final String title;
    
    @override
    Widget build(BuildContext context) {
      return Container(
        child: Text(title),
      );
    }
  }
  // 错误
  class MyWidget extends StatelessWidget {
    MyWidget({Key? key, required this.title}) : super(key: key);
    
    final String title;
    
    @override
    Widget build(BuildContext context) {
      final style = TextStyle(fontSize: 16);
      return Container(
        child: Text(title, style: style),
      );
    }
  }
  ```
### 3.2 状态管理
- 优先使用 Provider 进行状态管理
- 避免全局状态滥用
- 状态管理类名以 `Provider` 结尾
- 示例：
  ```dart
  class PerformanceMonitorProvider extends ChangeNotifier {
    // 状态管理实现
  }
  ```
### 3.3 路由管理
- 使用命名路由
- 页面跳转使用 `Navigator.pushNamed()`
- 示例：
  ```dart
  // 正确
  Navigator.pushNamed(context, '/dashboard');
  // 错误
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => DashboardPage()),
  );
  ```
## 4. 代码组织
### 4.1 类成员顺序
- 构造函数
- 公共属性
- 私有属性
- 公共方法
- 私有方法
- 示例：
  ```dart
  class MemoryCleanupService {
    // 构造函数
    MemoryCleanupService();
    
    // 公共属性
    final MemoryMonitorService _memoryMonitor = MemoryMonitorService();
    
    // 私有属性
    bool _isCleaning = false;
    
    // 公共方法
    Future<MemoryCleanupResult> cleanupMemory(CleanupLevel level) async {
      // 实现
    }
    
    // 私有方法
    Future<void> _executeCleanupCommand(String command) async {
      // 实现
    }
  }
  ```
### 4.2 函数设计
- 函数参数不超过 5 个
- 复杂参数使用对象封装
- 返回类型明确
- 示例：
  ```dart
  // 正确
  Future<MemoryCleanupResult> cleanupMemory(CleanupLevel level, {bool simulate = false}) async {
    // 实现
  }
  // 错误
  Future cleanupMemory(level, simulate) async {
    // 实现
  }
  ```
## 5. 性能优化规范
### 5.1 资源管理
- 及时释放资源
- 使用 `dispose()` 清理 Stream 和 Timer
- 示例：
  ```dart
  void dispose() {
    _monitorTimer?.cancel();
    _memoryUsageStreamController.close();
  }
  ```
### 5.2 列表优化
- 使用 `ListView.builder()` 优化长列表
- 使用 `const` 优化列表项
- 示例：
  ```dart
  // 正确
  ListView.builder(
    itemCount: items.length,
    itemBuilder: (context, index) {
      return const ListTile(
        title: Text('Item'),
      );
    },
  );
  // 错误
  ListView(
    children: items.map((item) => ListTile(title: Text(item))).toList(),
  );
  ```
### 5.3 异步编程
- 合理使用 Future 和 Stream
- 避免阻塞主线程
- 使用 Isolate 处理耗时操作
- 示例：
  ```dart
  // 正确
  Future<void> cleanupMemory() async {
    // 异步执行
    await Future.delayed(Duration(seconds: 1));
  }
  // 错误
  void cleanupMemory() {
    // 同步执行，阻塞主线程
    sleep(Duration(seconds: 1));
  }
  ```
## 6. 错误处理规范
### 6.1 异常捕获
- 使用 try-catch 捕获异常
- 具体异常类型优先于通用异常
- 记录异常日志
- 示例：
  ```dart
  try {
    // 可能抛出异常的代码
  } on FormatException catch (e) {
    logManager.logError('格式化错误: $e', 'MemoryCleaner');
  } catch (e) {
    logManager.logError('未知错误: $e', 'MemoryCleaner');
  }
  ```
### 6.2 错误返回
- 错误信息清晰明了
- 包含错误代码和详细描述
- 示例：
  ```dart
  return MemoryCleanupResult(
    success: false,
    freedMemory: 0,
    beforeCleanupAvailable: 0,
    afterCleanupAvailable: 0,
    message: '内存清理失败: 权限不足',
    startTime: startTime,
    endTime: DateTime.now(),
    level: level,
  );
  ```
## 7. 代码审查清单
- [ ] 代码符合命名规范
- [ ] 代码符合风格规范
- [ ] 添加了必要的注释
- [ ] 添加了测试用例
- [ ] 性能是否优化
- [ ] 安全性是否考虑
- [ ] 错误处理是否完善
- [ ] 代码可读性是否良好
## 8. 工具支持
### 8.1 代码格式化
- 使用 `flutter format .` 格式化代码
- IDE 配置自动格式化
### 8.2 代码分析
- 使用 `flutter analyze` 进行代码分析
- 修复所有警告和错误
### 8.3 代码质量检查
- 使用 `dart_code_metrics` 检查代码质量
- 保持代码质量评分在 A 以上

## 9. 编码与提交信息规范（UTF-8）

### 9.1 强制 UTF-8，禁止乱码
- 所有源码、文档、提交信息、Git 日志一律使用 **UTF-8**（无 BOM）。
- 禁止在 GBK/GB2312 环境下编写或提交中文内容；编辑器与终端须统一为 UTF-8（Windows 终端 `chcp 65001`）。
- 提交信息（commit message）中的中文必须是合法 UTF-8 字节；Git 仓库以字节存储，乱码只可能来自**终端/传输层编码错配**，而非 Git 本身。

### 9.2 防乱码运行环境约束（Agent / CI 必读）
- 执行任何 `git log` / `git show` / `git commit` 前，确保 PowerShell 输出编码为 UTF-8：
  ```powershell
  $OutputEncoding = [System.Text.UTF8Encoding]::new()
  [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new()
  ```
- 项目已固化本地 Git 配置（见 `git config --local --list`）：
  - `core.quotepath=false`：路径含中文时原样显示，不被 `\nnn` 转义
  - `core.pager=cat`：禁用 less pager，避免 pager 以 GBK 解读 UTF-8 导致回显乱码
  - `i18n.commitencoding=utf-8` / `i18n.logoutputencoding=utf-8`
- Agent 调用 git 命令时推荐显式指定 pager：`git -c core.pager=cat log ...`，不要依赖交互式 less。

### 9.3 提交信息编写要求
- 遵循仓库 `docs/code_review/checklist.md` 与 `CHANGELOG.md` 的提交规范（type/描述/版本号）。
- 禁止在提交信息中混入非 UTF-8 字符；如回显出现 `绉婚櫎…` 类乱码，是**显示层**问题，用 `git log -1 --format=%B <hash>` 配合 UTF-8 终端复核即可，仓库数据无误，无需重写提交。

### 9.4 校验方法
- 字节级核验提交信息是否为 UTF-8：
  ```powershell
  $msg = git -c core.pager=cat log -1 --format=%B <hash>
  [System.Text.Encoding]::UTF8.GetBytes($msg)  # 中文应为 3 字节序列 (0xE4/0xE5/0xE6 开头)
  ```
- 若 `git log` 仍乱码，先 `chcp 65001` 再执行，且确认 `core.pager=cat`。

### 9.5 Agent 回显工作流硬性约束（必读，违者即 bug）
- **根因实测**：CodeBuddy 命令执行沙箱的 stdout 捕获层**固定以 GBK(936) 解读 git 子进程的 UTF-8 输出**。即 `git log` 的真实 UTF-8 字节被沙箱当作 GBK 转发，导致 Agent 任何直接回显都乱码（如 `fix: 淇...` / `寮哄寲缂栫爜...`）。设 `$OutputEncoding`/`[Console]::OutputEncoding`=UTF-8 或 `git -c core.pager=cat` 均无效。
- **这是显示层问题，非仓库数据损坏**：Git 以字节存储提交信息，用户真实终端 `git log` 看到的是正确中文，CI 解析也正确。
- **强制工作流（Agent 每次提交/查看中文日志后必须执行）**：
  1. 将 git 输出写入文件（此时文件里是"UTF-8 字节被当作 GBK 字符串"的乱码 UTF-8 字节）：
     ```powershell
     git -c core.pager=cat log -1 --format=%B <hash> | Out-File -Encoding UTF8 _last_commit.txt
     ```
  2. **逆向还原**（关键，缺此步仍乱码）：用 .NET 按 UTF-8 读成乱码字符串，再按 GBK 编码回字节（即原始 UTF-8 字节），最后按 UTF-8 解码得正确中文：
     ```powershell
     $gbk=[System.Text.Encoding]::GetEncoding('GBK'); $utf8=[System.Text.UTF8Encoding]::new($false)
     $wrong=[System.IO.File]::ReadAllText('_last_commit.txt',$utf8)
     $correct=$utf8.GetString($gbk.GetBytes($wrong))
     [System.IO.File]::WriteAllText('_last_commit_utf8.txt',$correct,$utf8)
     ```
  3. 用 `read_file` 读取 `_last_commit_utf8.txt`（此通道为 UTF-8 文本，显示正确中文），**仅粘贴 read_file 读到的内容**。
  4. **严禁**在回复里直接粘贴 `git log`/`git commit` 的原始 stdout。
  5. 清理：`Remove-Item -Force _last_commit.txt,_last_commit_utf8.txt`（占用则跳过）。
- 此约束适用于所有含中文的命令输出回显（git / flutter analyze 等），统一走「写文件 → GBK 逆向还原 → read_file」通道。
