import 'package:flutter/material.dart';

/// 闁煎浜滈悾鐐▕婢跺本鐣辩紒鐘亾闁告妲坮ovider閻庡湱鍋熼獮鍥晬瀹€鈧弫銈嗙鎼存繂顦查柡鍐煐濞存稒绂掗敐鍛毉闁哄倻顒秗ovider闁?
/// 闁告帗绋戠紓鎼峳ovider闁汇劌瀚ú鏍嫬閸愩劌姣愰柡浣瑰鐞氼偊宕?typedef Create<T> = T Function(BuildContext context);

/// 闁糕晞娅ｉ、鍛存儍閸戞笁angeNotifier閻庡湱鍋熼獮?class ChangeNotifier {
  final List<VoidCallback> _listeners = [];
  bool _disposed = false;

  /// 婵烇綀顕ф慨鐐烘儎閹存繃鍎旈柛?  void addListener(VoidCallback listener) {
    if (_disposed) {
      throw FlutterError('Cannot add listener to disposed ChangeNotifier');
    }
    _listeners.add(listener);
  }

  /// 缂佸顭峰▍搴ㄦ儎閹存繃鍎旈柛?  void removeListener(VoidCallback listener) {
    _listeners.remove(listener);
  }

  /// 闂侇偅姘ㄩ悡锟犲箥閳ь剟寮垫径灞剧＇闁告凹鍓欏▍?  void notifyListeners() {
    if (_disposed) {
      throw FlutterError('Cannot notify listeners of disposed ChangeNotifier');
    }
    // 濠㈣泛绉撮崺妤呮儎閹存繃鍎旈柛锝冨妼閸亞鎮伴妸銈勭鞍闂傚啯褰冨﹢顏堝炊閻愬墎娈跺☉鎿冨幒閹便劑寮?    final listeners = List<VoidCallback>.from(_listeners);
    for (final listener in listeners) {
      listener();
    }
  }

  /// 闂佹彃锕ラ弬浣烘導閸曨剛鐖?  void dispose() {
    _disposed = true;
    _listeners.clear();
  }

  /// 鏄惁鐎瑰憡鐓￠崳鎾绩?  bool get disposed => _disposed;
}

/// 缂佺姭鍋撻柛妤佹礈濞堟厲nheritedWidget閻庡湱鍋熼獮?class InheritedProvider<T> extends InheritedWidget {
  final T value;

  const InheritedProvider({
    super.key,
    required this.value,
    required super.child,
  });

  @override
  bool updateShouldNotify(covariant InheritedProvider<T> oldWidget) {
    return value != oldWidget.value;
  }
}

/// Provider闁告牕鎳撻ˉ濠囧闯?class Provider<T extends ChangeNotifier> extends StatefulWidget {
  final Create<T> create;
  final Widget child;

  const Provider({super.key, required this.create, required this.child});

  @override
  State<Provider<T>> createState() => _ProviderState<T>();
}

class _ProviderState<T extends ChangeNotifier> extends State<Provider<T>> {
  late T _value;

  @override
  void initState() {
    super.initState();
    _value = widget.create(context);
  }

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InheritedProvider<T>(
      value: _value,
      child: widget.child,
    );
  }
}

/// Provider.of闁汇劌瀚悾婵嬪础閺囩偟鏉介柣?extension ProviderExtension on BuildContext {
  T get<T extends ChangeNotifier>() {
    final InheritedProvider<T>? provider = dependOnInheritedWidgetOfExactType<InheritedProvider<T>>();
    if (provider == null) {
      throw FlutterError('Error: No $T found in context');
    }
    return provider.value;
  }
}

/// Consumer缂備礁瀚▎銏ゆ儍閸曨厾鏆嗛柛妤佹礀閻ゅ嫰鎮?class Consumer<T extends ChangeNotifier> extends StatelessWidget {
  final Widget Function(BuildContext context, T value, Widget? child) builder;
  final Widget? child;

  const Consumer({super.key, required this.builder, this.child});

  @override
  Widget build(BuildContext context) {
    return builder(context, context.get<T>(), child);
  }
}
\n\n

