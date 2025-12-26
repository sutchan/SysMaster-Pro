# 项目定义
## 项目概述
SysMaster-Pro 是一个专注于 Windows 系统的专业性能及编码优化工具，提供性能监控、内存清理、系统优化等功能。本项目使用 Flutter 框架开发，是一个特色鲜明、单元测试完善的综合性优化工具。
## 技术栈
- **开发框架**: Flutter 3.x
- **开发语言**: Dart
- **目标平台**: Windows 10/11
- **状态管理**: Provider/Riverpod
- **UI 设计**: Material Design 3
## 目录结构规范
### 主要目录说明
```
├─ assets/           # 资源目录
│  ├─ icons/        # 图标资源
│  └─ images/       # 图片资源
├─ build/            # 构建输出目录
├─ dist/             # 发布产物目录
├─ openspec/         # 项目规范文档
├─ lib/              # 主要源代码
│  ├─ main.dart     # 应用入口
│  ├─ models/       # 数据模型
│  ├─ modules/      # 功能模块
│  ├─ pages/        # 页面组件
│  ├─ providers/    # 状态管理
│  ├─ screens/      # 完整页面
│  ├─ services/     # 服务层
│  ├─ utils/        # 工具类
│  └─ widgets/      # 通用组件
├─ public/           # 公共资源
├─ src/              # 辅助源代码
└─ test/             # 测试代码
    ├─ integration/  # 集成测试
    └─ modules/      # 模块测试
```
### 目录使用规则
- **assets/**: 只存储静态资源文件，图标使用 SVG 格式（优先）或 PNG 格式
- **openspec/**: 存放所有项目规范文档，包括功能文档、API 说明等文档
- **lib/modules/**: 存放核心功能模块，每个模块独立封装
- **lib/widgets/**: 存放可复用的 UI 组件
- **lib/utils/**: 存放工具函数和辅助类
- **test/**: 所有测试代码必须放在此目录，与源代码目录结构对应
## 命名规范
### 文件命名
- 文件名使用小驼峰命名法(lowerCamelCase)，例如：`performanceMonitor.dart`、`systemCleanup.dart`
### 类名命名
- 类名使用大驼峰命名法(UpperCamelCase)，例如：`PerformanceMonitor`、`SystemCleanup`
### 函数/方法命名
- 函数和方法名使用小驼峰命名法(lowerCamelCase)，私有方法和变量以下划线开头：`_privateMethod`、`_privateVariable`
### 变量命名
- 变量名使用小驼峰命名法(lowerCamelCase)，常量使用全大写加下划线：`MAX_RETRY_COUNT`
- 布尔变量使用 `is` 或 `has` 开头：`isEnabled`、`hasPermission`
## 代码风格规范
### 缩进与换行
- 使用 2 个空格进行缩进，每行不超过 80 个字符，方法参数超过 3 个时换行
- 大括号 `{` 不单独换行，与前面的代码在同一行
- 小括号 `()`、中括号 `[]`、大括号 `{}` 内侧不空格，外侧空格
### 注释规范
- 类和方法必须添加注释，使用 Dartdoc 格式
- 复杂逻辑必须添加行注释，解释代码意图
- 注释语言使用中文，保持简洁明了
### 导入规范
- 导入顺序：标准库、第三方库、本地库
- 相同类型的导入按字母顺序排列
- 使用相对路径导入本地文件
## Flutter 特有规范
### Widget 编写规范
- 优先使用 StatelessWidget，需要状态管理时使用 StatefulWidget
- Widget 拆分合理，单个 Widget 不超过 200 行
- 使用 const 构造函数优化性能
- 避免在 build 方法中创建新对象
### 状态管理
- 优先使用 Provider 进行状态管理
- 状态分层合理，避免全局状态滥用
- 状态更新遵循不可变原则
### 路由管理
- 使用命名路由，在统一位置管理路由表
- 路由参数传递清晰，避免复杂参数嵌套
- 页面跳转使用 `Navigator.pushNamed()` 方法
## 性能优化规范
### 内存管理
- 及时释放不再使用的资源
- 避免内存泄漏，特别是在使用 Stream 和 Timer 时
- 使用 `dispose()` 方法清理资源
### UI 性能
- 避免不必要的 Widget 重建
- 使用 `const` 构造函数和 `const` 变量
- 优化列表性能，使用 `ListView.builder()` 等懒加载组件
- 图片使用适当的分辨率和压缩格式
### 网络性能
- 合理使用缓存机制
- 减少网络请求次数，合并相关请求
- 使用异步编程，避免阻塞主线程
- 设置合理的超时时间
## 测试规范
### 测试类型
- **单元测试**: 测试单个函数或类的功能
- **集成测试**: 测试多个组件或模块的交互
- **UI 测试**: 测试用户界面的交互和表现
### 测试覆盖率
- 核心功能模块测试覆盖率不低于 80%
- 新增功能必须添加对应的测试用例
- 修复 bug 后必须添加回归测试
### 测试命名
- 测试文件以 `_test.dart` 结尾，例如：`performanceMonitor_test.dart`
- 测试方法名使用 `test` 开头，描述测试场景，例如：`testPerformanceMonitoring()`
## 版本控制规范
### 分支管理
- **main**: 主分支，存放稳定版本代码
- **develop**: 开发分支，所有开发工作在此分支进行
- **feature/xxx**: 功能分支，用于开发新功能
- **fix/xxx**: 修复分支，用于修复 bug
### 提交规范
- 提交信息必须清晰明了，使用中文描述
- 提交粒度合理，每个提交对应一个功能或修复
- 提交信息格式：`类型: 描述`，例如：`feat: 添加性能监控功能`
- 支持的提交类型：`feat`(新功能)、`fix`(修复 bug)、`docs`(文档更新)、`style`(代码风格)、`refactor`(重构)、`test`(测试)、`chore`(构建/工具)
## 构建与发布规范
### 构建流程
- 开发环境：使用 `flutter run` 命令运行
- 测试环境：使用 `flutter build windows --debug` 构建
- 生产环境：使用 `flutter build windows --release` 构建
### 发布版本
- 版本号采用语义化版本：`MAJOR.MINOR.PATCH`
- 发布前必须运行所有测试用例
- 发布前必须进行性能测试和兼容性测试
- 发布时生成完整的发布说明
## 安全规范
- 严禁在代码中硬编码敏感信息
- 网络请求必须使用 HTTPS
- 数据存储必须加密
- 定期进行安全审计
- 遵循最小权限原则
## 文档规范
- 所有功能模块必须有对应的文档
- 文档必须与代码同步更新
- 文档使用 Markdown 格式编写
- 文档结构清晰，包含概述、使用方法、API 说明等
## 团队协作规范
- 定期召开团队会议，沟通项目进展
- 代码变更必须通过代码审查
- 使用 Issue 跟踪任务和 bug
- 保持代码仓库整洁，及时清理无用文件
## 工具与环境
- **开发工具**: Visual Studio Code、Android Studio
- **Flutter SDK**: 3.0+
- **Dart SDK**: 3.0+
- **版本控制**: Git
- **CI/CD**: GitHub Actions
## 常用命令
```bash
# 运行应用
flutter run
# 构建发布版本
flutter build windows --release
# 运行测试
flutter test
# 代码格式化
flutter format .
# 分析代码
flutter analyze
```
