# UI 缁勪欢璁捐瑙勮寖
**鏂囨。鐗堟湰**: 1.6.6
**鏇存柊鏃ユ湡**: 2026-08-19
**浣滆€?*: Sut
**瀵瑰簲搴旂敤鐗堟湰**: 1.6.6

## 1. 姒傝堪

鏈枃妗ｅ畾涔変簡 SysMaster-Pro 椤圭洰鐨?UI 缁勪欢璁捐瑙勮寖锛岀‘淇濈粍浠剁殑涓€鑷存€с€佸彲澶嶇敤鎬у拰鍙淮鎶ゆ€с€?
## 2. 缁勪欢鍒嗙被

### 2.1 缁勪欢灞傛

| 灞傛 | 绫诲瀷 | 璇存槑 | 绀轰緥 |
|------|------|------|------|
| 鍘熷瓙缁勪欢 | 鍩虹缁勪欢 | 鏈€灏忓彲澶嶇敤鍗曞厓 | Button銆乀ext銆両con |
| 鍒嗗瓙缁勪欢 | 缁勫悎缁勪欢 | 鐢卞師瀛愮粍浠剁粍鍚?| Card銆丏ialog |
| 椤甸潰缁勪欢 | 椤甸潰绾х粍浠?| 瀹屾暣椤甸潰甯冨眬 | Dashboard銆丼ettings |

### 2.2 缁勪欢鐩綍缁撴瀯

```
lib/widgets/
鈹溾攢鈹€ card_widget.dart      # 鍗＄墖缁勪欢
鈹溾攢鈹€ chart_widget.dart     # 鍥捐〃缁勪欢
鈹溾攢鈹€ custom_app_bar.dart   # 鑷畾涔夊簲鐢ㄦ爮
鈹溾攢鈹€ main_layout.dart      # 涓诲竷灞€缁勪欢
鈹溾攢鈹€ side_navigation.dart  # 渚ц竟瀵艰埅缁勪欢
鈹斺攢鈹€ ...
```

## 3. 缁勪欢鍛藉悕瑙勮寖

### 3.1 鏂囦欢鍛藉悕

- 浣跨敤灏忛┘宄板懡鍚嶆硶锛歚card_widget.dart`
- 浠?`_widget.dart` 缁撳熬

### 3.2 绫诲懡鍚?
- 浣跨敤澶ч┘宄板懡鍚嶆硶锛歚CardWidget`
- 浠?`Widget` 缁撳熬

### 3.3 缁勪欢灞炴€у懡鍚?
- 浣跨敤灏忛┘宄板懡鍚嶆硶
- 甯冨皵灞炴€т互 `is` 鎴?`has` 寮€澶达細`isEnabled`銆乣hasBorder`

## 4. 缁勪欢璁捐鍘熷垯

### 4.1 鍗曚竴鑱岃矗

姣忎釜缁勪欢鍙礋璐ｄ竴涓姛鑳芥垨灞曠ず涓€涓俊鎭崟鍏冦€?
### 4.2 鍙鐢ㄦ€?
缁勪欢搴旇璁′负閫氱敤缁勪欢锛屽彲鍦ㄥ涓満鏅腑澶嶇敤銆?
### 4.3 鍙厤缃€?
閫氳繃鍙傛暟閰嶇疆缁勪欢琛屼负鍜屽瑙傦細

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

### 4.4 鍝嶅簲寮忚璁?
缁勪欢搴旈€傞厤涓嶅悓灞忓箷灏哄锛?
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

### 4.5 涓婚鏀寔

浣跨敤 `Theme.of(context)` 鑾峰彇涓婚棰滆壊锛?
```dart
Text(
  '鏍囬',
  style: Theme.of(context).textTheme.titleLarge,
)
```

## 5. 缁勪欢瀹炵幇瑙勮寖

### 5.1 缁勪欢缁撴瀯

```dart
/// 鍗＄墖缁勪欢
/// 鐢ㄤ簬灞曠ず淇℃伅鍗＄墖锛屾敮鎸佽嚜瀹氫箟闃村奖銆佸渾瑙掑拰鑳屾櫙鑹?class CardWidget extends StatelessWidget {
  // 灞炴€у畾涔?  final Widget child;
  
  // 鏋勯€犲嚱鏁?  const CardWidget({super.key, required this.child});
  
  // 鏋勫缓鏂规硶
  @override
  Widget build(BuildContext context) {
    return Container(child: child);
  }
}
```

### 5.2 缁勪欢娴嬭瘯

姣忎釜缁勪欢搴旀湁瀵瑰簲鐨勬祴璇曟枃浠讹細

```
test/widgets/
鈹溾攢鈹€ card_widget_test.dart
鈹溾攢鈹€ chart_widget_test.dart
鈹斺攢鈹€ ...
```

### 5.3 缁勪欢鏂囨。

缁勪欢搴斿寘鍚?Dartdoc 娉ㄩ噴锛?
```dart
/// 鑷畾涔夊簲鐢ㄦ爮缁勪欢
/// 
/// [title] - 鏍囬鏂囨湰
/// [showBackButton] - 鏄惁鏄剧ず杩斿洖鎸夐挳
/// [actions] - 鍙充晶鎿嶄綔鎸夐挳鍒楄〃
class CustomAppBar extends StatelessWidget {
  final String title;
  final bool showBackButton;
  final List<Widget>? actions;
  // ...
}
```

## 6. 甯冨眬瑙勮寖

### 6.1 涓诲竷灞€缁撴瀯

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

### 6.2 鍝嶅簲寮忓竷灞€

浣跨敤 `LayoutBuilder` 鍜?`MediaQuery` 瀹炵幇鍝嶅簲寮忚璁★細

```dart
double screenWidth = MediaQuery.of(context).size.width;
double screenHeight = MediaQuery.of(context).size.height;
```

## 7. 鏍峰紡瑙勮寖

### 7.1 棰滆壊瑙勮寖

| 棰滆壊绫诲瀷 | 鐢ㄩ€?| 鑾峰彇鏂瑰紡 |
|----------|------|----------|
| Primary | 涓昏壊璋?| `Theme.of(context).primaryColor` |
| Secondary | 杈呭姪鑹?| `Theme.of(context).colorScheme.secondary` |
| Background | 鑳屾櫙鑹?| `Theme.of(context).scaffoldBackgroundColor` |
| Card | 鍗＄墖鑹?| `Theme.of(context).cardColor` |
| Text | 鏂囨湰鑹?| `Theme.of(context).textTheme.bodyLarge?.color` |

### 7.2 闂磋窛瑙勮寖

| 闂磋窛澶у皬 | 鐢ㄩ€?| 鍊?|
|----------|------|-----|
| xs | 寰皬闂磋窛 | 4px |
| sm | 灏忛棿璺?| 8px |
| md | 涓瓑闂磋窛 | 16px |
| lg | 澶ч棿璺?| 24px |
| xl | 鐗瑰ぇ闂磋窛 | 32px |

```dart
const EdgeInsets.all(16);  // 涓瓑闂磋窛
const EdgeInsets.symmetric(horizontal: 16, vertical: 8);  // 姘村钩涓瓑锛屽瀭鐩村皬
```

### 7.3 瀛椾綋瑙勮寖

| 瀛椾綋澶у皬 | 鐢ㄩ€?| 鍊?|
|----------|------|-----|
| displayLarge | 澶ф爣棰?| 57px |
| displayMedium | 涓爣棰?| 45px |
| headlineLarge | 鏍囬 | 32px |
| titleLarge | 灏忔爣棰?| 22px |
| bodyLarge | 姝ｆ枃 | 16px |
| bodyMedium | 涓瓑鏂囨湰 | 14px |
| bodySmall | 灏忔枃鏈?| 12px |

## 8. 浜や簰瑙勮寖

### 8.1 鎸夐挳鐘舵€?
```dart
ElevatedButton(
  onPressed: isEnabled ? _onPressed : null,
  style: ElevatedButton.styleFrom(
    backgroundColor: isEnabled 
        ? Theme.of(context).primaryColor 
        : Colors.grey,
  ),
  child: const Text('鎸夐挳'),
)
```

### 8.2 鍔犺浇鐘舵€?
```dart
if (isLoading) {
  return const CircularProgressIndicator();
}
return const Text('鍐呭');
```

### 8.3 閿欒鐘舵€?
```dart
if (hasError) {
  return ErrorWidget(error);
}
return const Text('鍐呭');
```

## 9. 鍥捐〃缁勪欢瑙勮寖

### 9.1 鍥捐〃绫诲瀷

| 绫诲瀷 | 鐢ㄩ€?| 搴?|
|------|------|-----|
| 鎶樼嚎鍥?| 瓒嬪娍灞曠ず | fl_chart |
| 鏌辩姸鍥?| 瀵规瘮灞曠ず | fl_chart |
| 鐜舰鍥?| 鍗犳瘮灞曠ず | fl_chart |
| 浠〃鐩?| 鏁板€煎睍绀?| syncfusion_flutter_gauge |

### 9.2 鍥捐〃閰嶇疆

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

## 10. 鍔ㄧ敾瑙勮寖

### 10.1 鍔ㄧ敾绫诲瀷

| 绫诲瀷 | 鐢ㄩ€?| 绀轰緥 |
|------|------|------|
| FadeTransition | 娣″叆娣″嚭 | 椤甸潰鍒囨崲 |
| SlideTransition | 婊戝姩 | 渚ц竟鏍忓睍寮€ |
| ScaleTransition | 缂╂斁 | 鍗＄墖灞曞紑 |
| AnimatedContainer | 瀹瑰櫒鍔ㄧ敾 | 灏哄鍙樺寲 |

### 10.2 鍔ㄧ敾鏃堕暱

| 鍦烘櫙 | 鏃堕暱 |
|------|------|
| 蹇€熻繃娓?| 150ms |
| 鏍囧噯杩囨浮 | 200-300ms |
| 澶嶆潅鍔ㄧ敾 | 500ms |

```dart
AnimatedContainer(
  duration: const Duration(milliseconds: 300),
  width: isExpanded ? 200 : 100,
)
```

## 11. 鏃犻殰纰嶈鑼?
### 11.1 璇箟鍖栨爣绛?
```dart
Semantics(
  label: '璁剧疆鎸夐挳',
  button: true,
  child: IconButton(
    icon: const Icon(Icons.settings),
    onPressed: _openSettings,
  ),
)
```

### 11.2 鐒︾偣绠＄悊

```dart
FocusScope(
  child: Focus(
    child: TextFormField(),
    onFocusChange: (hasFocus) {
      // 澶勭悊鐒︾偣鍙樺寲
    },
  ),
)
```

## 12. 鏈€浣冲疄璺?
### 12.1 缁勪欢鎷嗗垎

灏嗗鏉傜粍浠舵媶鍒嗕负灏忕殑鍙鐢ㄧ粍浠讹細

```dart
// 澶嶆潅缁勪欢
class DashboardCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CardWidget(
      child: Column(
        children: [
          const ChartTitle(),  // 鎻愬彇涓虹嫭绔嬬粍浠?          const PerformanceChart(),  // 鎻愬彇涓虹嫭绔嬬粍浠?          const ChartLegend(),  // 鎻愬彇涓虹嫭绔嬬粍浠?        ],
      ),
    );
  }
}
```

### 12.2 閬垮厤宓屽杩囨繁

鎺у埗 Widget 宓屽灞傛暟锛屼繚鎸佷唬鐮佸彲璇绘€с€?
### 12.3 浣跨敤 const 鏋勯€犲嚱鏁?
```dart
// 姝ｇ‘
const CardWidget(child: Text('鍐呭'));

// 閿欒锛堜笉蹇呰鐨勯噸寤猴級
CardWidget(child: Text('鍐呭'));
```

### 12.4 缁勪欢娴嬭瘯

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

## 13. 鐗堟湰鍘嗗彶

| 鐗堟湰鍙?| 鏇存柊鏃ユ湡 | 鏇存柊鍐呭 | 浣滆€?|
|--------|----------|----------|------|
| 1.0.0 | 2026-05-21 | 鍒濆鐗堟湰锛屽畾涔?UI 缁勪欢璁捐瑙勮寖 | Sut |
