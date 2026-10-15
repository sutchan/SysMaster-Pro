# 国际化（L10n）规范
**文档版本**: 1.8.166
**更新日期**: 2026-10-15
**作者**: Sut
**对应应用版本**: 1.8.166

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../tasks.md) M-24）前仍有效；行为契约（openspec spec + 验证清单）不变，v2.0 切换后本规范按 Rust 工序收口（cargo clippy/fmt/test + tsc + vitest）。

## Rust/Tauri 对照（v2.0）

- 当前（v1.8.x）**未接入任何 i18n**，界面中文硬编码（见下方状态说明）。
- v2.0 前端为 React/TS，i18n 改用**前端 i18n 方案**（Fluent / i18next 等），具体选型 v2.0 时再评估。
- 本文第 3 节起的 gen-l10n（`lib/l10n/`、`AppLocalizations`）目录与代码示例**仅适用于 Flutter 主线**，v2.0 切换后由前端 i18n 机制承接（v2.0 起不再适用）。
- 硬编码禁止原则、字符串统一管理、RTL/复数/格式化等**行为契约不变**，仅实现载体变化。

> ⚠️ **状态：当前应用未接入国际化框架**。`lib/l10n/` 已于 v1.8.145 移除——该目录从未被 git 跟踪，文件头虽标注"真源为 `lib/l10n/*.arb`"，但仓库中并不存在任何 `.arb` 或 `l10n.yaml`，`pubspec.yaml` 亦无 `generate: true`；`MaterialApp` 未设置 `localizationsDelegates` / `supportedLocales`，应用层对 `AppLocalizations` 零引用，且非中文条目实为英文原文占位。
> 本文档保留为**将来重新接入 i18n 时的实施指引**（第 3 节起的目录结构、代码示例与流程均按 gen-l10n 正规路径编写）。重新接入前请先按第 2 节确认目标语言范围，并同步修正 `README.md` 与 `docs/build/ci-cd.md` 中的本地化描述。

## 1. 概述

本文档定义了 SysMaster-Pro 项目的国际化规范，确保应用支持多语言环境，提供良好的本地化体验。

## 2. 语言支持现状与接入路径

**当前实际状态**：界面语言为中文简体，文案直接硬编码于源码，运行时无翻译查找表，无语言切换入口。

| 语言代码 | 语言名称 | 当前状态 |
|----------|----------|------|
| zh-CN | 简体中文 | **实际使用中**（硬编码文案） |
| en | English (英语) | 无实现（`lib/l10n/` 已于 v1.8.145 移除） |
| zh-TW | 繁体中文 | 无实现（同上） |
| es / ar / fr / pt-BR / de / ja / ko / ru | 西班牙语 / 阿拉伯语 / 法语 / 葡萄牙语 / 德语 / 日语 / 韩语 / 俄语 | 无实现（同上） |

**若将来重新接入（正规路径，勿再手写生成产物）**：

1. `pubspec.yaml` 的 `flutter:` 段加 `generate: true`；
2. 新建 `l10n.yaml`，声明 `arb-dir: lib/l10n`、`template-arb-file: app_en.arb`、`output-dir: lib/l10n`、`output-localization-file: app_localizations.dart`；
3. 补真源 `lib/l10n/app_en.arb`（template）与 `app_zh.arb`；
4. `MaterialApp` 补 `localizationsDelegates: AppLocalizations.localizationsDelegates` 与 `supportedLocales: AppLocalizations.supportedLocales`；
5. 硬编码文案逐步替换为 `AppLocalizations.of(context)!`——**注意该调用在未注册 delegate 时会抛错**，必须先完成第 4 步，且建议在替换面较大时改用 `AppLocalizations.of(context)?.xxx ?? 默认文案` 形式；
6. 产物 `lib/l10n/*.dart` 由 gen-l10n 生成，**不入库**（`.gitignore` 排除），CI 在 `analyze` 之前执行 `flutter gen-l10n`；
7. 同步更新 `README.md`、`docs/build/ci-cd.md`、本文档第 2 节中的语言表述。

## 3. 目录结构

```
lib/
│││││││││││││││││││││││││││││││├── l10n/
││││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││├── app_localizations.dart    # 本地化服务类
││││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││├── app_localizations_en.dart # 英语翻译
││││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││├── app_localizations_zh.dart # 中文翻译
││││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││ │││││││││││││││││││││││││││││││└── ...
│││││││││││││││││││││││││││││││└── ...
```

## 4. 翻译文件规范

### 4.1 文件命名

- 使用语言代码作为文件名后缀
- 格式：`app_localizations_{locale}.dart`
- 示例：`app_localizations_en.dart`、`app_localizations_zh.dart`

### 4.2 翻译类结构
```dart
// app_localizations_en.dart
class AppLocalizationsEn implements AppLocalizations {
  @override
  String get appTitle => 'SysMaster-Pro';
  
  @override
  String get dashboard => 'Dashboard';
  
  @override
  String get performanceMonitor => 'Performance Monitor';
}
```

### 4.3 接口定义

```dart
// app_localizations.dart
abstract class AppLocalizations {
  String get appTitle;
  String get dashboard;
  String get performanceMonitor;
  
  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }
}
```

## 5. 字符串提取规则
### 5.1 禁止硬编码
所有用户可见的字符串必须使用本地化服务
```dart
// 正确
Text(AppLocalizations.of(context).dashboard)

// 错误（硬编码）Text('仪表盘)
```

### 5.2 动态字符串处理

对于包含动态内容的字符串，使用参数化：

```dart
// 在接口中定义
String cleanupResult(int freedMB);

// 在翻译文件中实现
@override
String cleanupResult(int freedMB) => 'Cleaned $freedMB MB of memory';

// 中文翻译
@override
String cleanupResult(int freedMB) => '已清理 $freedMB MB 内存';
```

### 5.3 复数处理

对于需要复数形式的字符串：

```dart
// 接口定义
String filesFound(int count);

// 英语翻译
@override
String filesFound(int count) {
  if (count == 1) return '1 file found';
  return '$count files found';
}

// 中文翻译（中文通常不需要复数形式）
@override
String filesFound(int count) => '找到 $count 个文件;
```

## 6. 日期和时间格式化

### 6.1 使用本地化格式化

```dart
// 获取本地化日期格式final dateFormat = DateFormat.yMd(Localizations.localeOf(context).languageCode);
String formattedDate = dateFormat.format(DateTime.now());
```

### 6.2 时间格式

```dart
// 获取本地化时间格式final timeFormat = DateFormat.Hm(Localizations.localeOf(context).languageCode);
String formattedTime = timeFormat.format(DateTime.now());
```

## 7. 数字格式化
### 7.1 数字本地化
```dart
final numberFormat = NumberFormat.decimalPattern(
  Localizations.localeOf(context).languageCode
);
String formattedNumber = numberFormat.format(1234567.89);
// 英语: "1,234,567.89"
// 中文: "1,234,567.89"
```

### 7.2 百分比格式化

```dart
final percentFormat = NumberFormat.percentPattern(
  Localizations.localeOf(context).languageCode
);
String formattedPercent = percentFormat.format(0.75);
// 英语: "75%"
// 中文: "75%"
```

## 8. 货币格式化
```dart
final currencyFormat = NumberFormat.currency(
  locale: Localizations.localeOf(context).languageCode,
  symbol: '\$',
);
String formattedCurrency = currencyFormat.format(199.99);
```

## 9. RTL 支持

### 9.1 布局方向检查
```dart
bool isRtl = Directionality.of(context) == TextDirection.rtl;
```

### 9.2 RTL 适配

```dart
Text(
  AppLocalizations.of(context).title,
  textDirection: TextDirection.rtl,
)
```

## 10. 应用入口配置

### 10.1 MaterialApp 配置

```dart
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SysMaster-Pro',
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('zh'),
        Locale('zh', 'TW'),
      ],
      home: const DashboardScreen(),
    );
  }
}
```

### 10.2 本地化代码
```dart
class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'zh'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    switch (locale.languageCode) {
      case 'zh':
        if (locale.countryCode == 'TW') {
          return AppLocalizationsZhTw();
        }
        return AppLocalizationsZh();
      case 'en':
      default:
        return AppLocalizationsEn();
    }
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}
```

## 11. 翻译工作流程

### 11.1 提取待翻译字符串

1. 开发人员在代码中使用`AppLocalizations.of(context).xxx`
2. 在 `app_localizations.dart` 接口中添加新字段
3. 在各语言翻译文件中实现
### 11.2 翻译验证

- 确保所有字符串都有对应的翻译- 验证翻译的准确性- 检查特殊字符和格式

### 11.3 测试

- 在不同语言环境下测试应用- 验证布局在 RTL 语言下是否正确
## 12. 最佳实践
### 12.1 字符串统一管理

将所有字符串集中在本地化文件中管理，便于维护和更新。
### 12.2 避免翻译重复

对于相同含义的字符串，使用统一的键名：

```dart
// 避免重复定义
String get ok;
String get confirm;
```

### 12.3 保持翻译简洁
翻译应简洁明了，符合目标语言习惯。
### 12.4 注释说明

对于复杂的字符串，添加注释说明使用场景：

```dart
/// 内存清理结果提示，显示释放的内存大小
String cleanupResult(int freedMB);
```

### 12.5 定期检查
定期检查是否有遗漏的翻译：

```dart
// 检查未翻译的字符串
// 可以使用工具扫描代码中的硬编码字符串
```

## 13. 工具支持

### 13.1 翻译管理工具

推荐使用以下工具管理翻译- Localize
- Lokalise
- Crowdin

### 13.2 自动提取工具

使用 `flutter gen-l10n` 自动生成本地化文件。
## 14. 版本历史

| 版本号 | 更新日期 | 更新内容 | 作者 |
|--------|----------|----------|------|
| 1.0.0 | 2026-05-21 | 初始版本，定义国际化规范 | Sut |
