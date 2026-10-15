# UI 组件设计规范
**文档版本**: 1.8.166
**更新日期**: 2026-10-15
**作者**: Sut
**对应应用版本**: 1.8.166

> **🟢 Rust 重构（2026-10-15 启动）**：项目正全面转用 **Rust + Tauri 2 + React/TS** 一次性重写（R-13）。本文描述 **v1.8.x（Flutter/Dart）主线**，在重构完成（v2.0，[tasks.md §0](../tasks.md) M-24）前仍有效；行为契约（openspec spec + 验证清单）不变，v2.0 切换后本规范按 Rust 工序收口（cargo clippy/fmt/test + tsc + vitest）。

## Rust/Tauri 对照（v2.0）

| 本文（v1.8.x Flutter/Dart） | v2.0（Rust/Tauri + React/TS） |
|---|---|
| `lib/widgets/`（fluent_widgets/glass_card/metric_card/…） | `src/components/`（React 组件，对齐 tasks.md §0.1） |
| Widget 拆分（单 widget ≤200 行） | 组件拆分（React 单组件保持小而纯，函数组件 + hooks） |
| `lib/theme/sysmaster_theme.dart` 设计令牌 | 前端主题令牌（dark/light/highContrast 三套，M-03） |
| `const` 构造 / `Consumer` 最小作用域 | `React.memo` / 状态最小提升，避免不必要重渲染 |

组件三层（原子→分子→页面）、复用 `Sys*` 组件不写裸组件、令牌不硬编码等**行为契约不变**，仅载体由 Flutter widget 换为 React 组件。

## 1. 概述

本文档定义了 SysMaster-Pro 项目的 UI 组件设计规范，确保组件的一致性、可复用性和可维护性。
## 2. 组件分类

### 2.1 组件层次

| 层次 | 类型 | 说明 | 示例 |
|------|------|------|------|
| 原子组件 | 基础组件 | 最小可复用单元 | Button、Text、Icon |
| 分子组件 | 组合组件 | 由原子组件组成| Card、Dialog |
| 页面组件 | 页面级组件| 完整页面布局 | Dashboard、Settings |

### 2.2 组件目录结构

```
lib/widgets/
├── fluent_widgets.dart    # Fluent 风格通用组件集合（统一导出）
├── glass_card.dart        # 玻璃拟态卡片
├── health_score_dial.dart # 健康评分仪表盘
├── metric_card.dart       # 指标卡片
├── sparkline.dart         # 迷你走势图（MiniSparklinePainter）
└── status_badge.dart      # 状态徽标
```

## 3. 组件命名规范

### 3.1 文件命名

- 使用小驼峰命名法：`glass_card.dart`
- 以语义化后缀结尾（如 `_card` / `_badge` / `_dial`），不再强制 `_widget.dart`

### 3.2 类命名
- 使用大驼峰命名法：`GlassCard`
- 以语义化后缀结尾（如 `Card` / `Badge` / `Dial`），不再强制 `Widget`

### 3.3 组件属性命名
- 使用小驼峰命名法
- 布尔属性以 `is` 或 `has` 开头：`isEnabled`、`hasBorder`

## 4. 组件设计原则

### 4.1 单一职责

每个组件只负责一个功能或展示一个信息单元。
### 4.2 可复用性
组件应设计为通用组件，可在多个场景中复用。
### 4.3 可配置性
通过参数配置组件行为和外观：

```dart
class CardWidget extends StatelessWidget {
  final Widget child;
  final bool hasShadow;
  final double borderRadius;
  final Color? backgroundColor;

  const CardWidget({
    super.key,
    required this.child,
    this.hasShadow = true,
    this.borderRadius = 12,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: hasShadow 
            ? [BoxShadow(color: Colors.black12, blurRadius: 4)]
            : null,
        color: backgroundColor ?? Theme.of(context).cardColor,
      ),
      child: child,
    );
  }
}
```

### 4.4 响应式设计
组件应适配不同屏幕尺寸。
```dart
LayoutBuilder(
  builder: (context, constraints) {
    if (constraints.maxWidth > 600) {
      return _buildDesktopLayout();
    } else {
      return _buildMobileLayout();
    }
  },
)
```

### 4.5 主题支持

使用 `Theme.of(context)` 获取主题颜色。
```dart
Text(
  '标题',
  style: Theme.of(context).textTheme.titleLarge,
)
```

## 5. 组件实现规范

### 5.1 组件结构

```dart
/// 卡片组件
/// 用于展示信息卡片，支持自定义阴影、圆角和背景。class CardWidget extends StatelessWidget {
  // 属性定义  final Widget child;
  
  // 构造函数  const CardWidget({super.key, required this.child});
  
  // 构建方法
  @override
  Widget build(BuildContext context) {
    return Container(child: child);
  }
}
```

### 5.2 组件测试

每个组件应有对应的测试文件：

```
test/widgets/
├── card_widget_test.dart
├── chart_widget_test.dart
└── ...
```

### 5.3 组件文档

组件应包含 Dartdoc 注释。
```dart
/// 自定义应用栏组件
/// 
/// [title] - 标题文本
/// [showBackButton] - 是否显示返回按钮
/// [actions] - 右侧操作按钮列表
class CustomAppBar extends StatelessWidget {
  final String title;
  final bool showBackButton;
  final List<Widget>? actions;
  // ...
}
```

## 6. 布局规范

### 6.1 主布局结构

```dart
class MainLayout extends StatelessWidget {
  final Widget body;
  final int selectedIndex;
  final Function(int) onNavigationChange;

  const MainLayout({
    super.key,
    required this.body,
    required this.selectedIndex,
    required this.onNavigationChange,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          SideNavigation(
            selectedIndex: selectedIndex,
            onTap: onNavigationChange,
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
```

### 6.2 响应式布局

使用 `LayoutBuilder` 和 `MediaQuery` 实现响应式设计：

```dart
double screenWidth = MediaQuery.of(context).size.width;
double screenHeight = MediaQuery.of(context).size.height;
```

## 7. 样式规范

### 7.1 颜色规范

| 颜色类型 | 用途| 获取方式 |
|----------|------|----------|
| Primary | 主色调| `Theme.of(context).primaryColor` |
| Secondary | 辅助色| `Theme.of(context).colorScheme.secondary` |
| Background | 背景色| `Theme.of(context).scaffoldBackgroundColor` |
| Card | 卡片色| `Theme.of(context).cardColor` |
| Text | 文本色| `Theme.of(context).textTheme.bodyLarge?.color` |

### 7.2 间距规范

| 间距大小 | 用途 | 示例|
|----------|------|-----|
| xs | 微小间距 | 4px |
| sm | 小间距| 8px |
| md | 中等间距 | 16px |
| lg | 大间距| 24px |
| xl | 特大间距 | 32px |

```dart
const EdgeInsets.all(16);  // 中等间距
const EdgeInsets.symmetric(horizontal: 16, vertical: 8);  // 水平中等，垂直小
```

### 7.3 字体规范

| 字体大小 | 用途 | 示例|
|----------|------|-----|
| displayLarge | 大标题| 57px |
| displayMedium | 中标题| 45px |
| headlineLarge | 标题 | 32px |
| titleLarge | 小标题| 22px |
| bodyLarge | 正文 | 16px |
| bodyMedium | 中等文本 | 14px |
| bodySmall | 小文本| 12px |

## 8. 交互规范

### 8.1 按钮状态
```dart
ElevatedButton(
  onPressed: isEnabled ? _onPressed : null,
  style: ElevatedButton.styleFrom(
    backgroundColor: isEnabled 
        ? Theme.of(context).primaryColor 
        : Colors.grey,
  ),
  child: const Text('按钮'),
)
```

### 8.2 加载状态
```dart
if (isLoading) {
  return const CircularProgressIndicator();
}
return const Text('内容');
```

### 8.3 错误状态
```dart
if (hasError) {
  return ErrorWidget(error);
}
return const Text('内容');
```

## 9. 图表组件规范

### 9.1 图表类型

| 类型 | 用途 | 示例|
|------|------|-----|
| 折线图| 趋势展示 | fl_chart |
| 柱状图| 对比展示 | fl_chart |
| 环形图| 占比展示 | fl_chart |
| 仪表盘| 数值展示| syncfusion_flutter_gauge |

### 9.2 图表配置

```dart
LineChart(
  LineChartData(
    gridData: FlGridData(show: true),
    titlesData: FlTitlesData(show: true),
    borderData: FlBorderData(show: true),
    lineBarsData: [
      LineChartBarData(
        spots: const [
          FlSpot(0, 5),
          FlSpot(1, 10),
          FlSpot(2, 7),
        ],
        isCurved: true,
      ),
    ],
  ),
)
```

## 10. 动画规范

### 10.1 动画类型

| 类型 | 用途 | 示例 |
|------|------|------|
| FadeTransition | 淡入淡出 | 页面切换 |
| SlideTransition | 滑动 | 侧边栏展开 |
| ScaleTransition | 缩放 | 卡片展开 |
| AnimatedContainer | 容器动画 | 尺寸变化 |

### 10.2 动画时长

| 场景 | 时长 |
|------|------|
| 快速过渡| 150ms |
| 标准过渡 | 200-300ms |
| 复杂动画 | 500ms |

```dart
AnimatedContainer(
  duration: const Duration(milliseconds: 300),
  width: isExpanded ? 200 : 100,
)
```

## 11. 无障碍规范
### 11.1 语义化标签
```dart
Semantics(
  label: '设置按钮',
  button: true,
  child: IconButton(
    icon: const Icon(Icons.settings),
    onPressed: _openSettings,
  ),
)
```

### 11.2 焦点管理

```dart
FocusScope(
  child: Focus(
    child: TextFormField(),
    onFocusChange: (hasFocus) {
      // 处理焦点变化
    },
  ),
)
```

## 12. 最佳实践
### 12.1 组件拆分

将复杂组件拆分为小的可复用组件：

```dart
// 复杂组件
class DashboardCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CardWidget(
      child: Column(
        children: [
          const ChartTitle(),  // 提取为独立组件          const PerformanceChart(),  // 提取为独立组件          const ChartLegend(),  // 提取为独立组件        ],
      ),
    );
  }
}
```

### 12.2 避免嵌套过深

控制 Widget 嵌套层数，保持代码可读性。
### 12.3 使用 const 构造函数
```dart
// 正确
const CardWidget(child: Text('内容'));

// 错误（不必要的重建）
CardWidget(child: Text('内容'));
```

### 12.4 组件测试

```dart
void main() {
  testWidgets('CardWidget should display child', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CardWidget(child: const Text('Test')),
        ),
      ),
    );
    expect(find.text('Test'), findsOneWidget);
  });
}
```

## 13. 版本历史

| 版本号 | 更新日期 | 更新内容 | 作者 |
|--------|----------|----------|------|
| 1.0.0 | 2026-05-21 | 初始版本，定义 UI 组件设计规范 | Sut |
