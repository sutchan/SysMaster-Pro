import 'package:flutter/material.dart';

/// 创建函数类型定义
typedef Create<T> = T Function(BuildContext context);

/// 扩展BuildContext以方便获取Provider
 extension ProviderExtension on BuildContext {
  /// 获取指定类型的Provider值
  T get<T>() {
    final provider = dependOnInheritedWidgetOfExactType<InheritedProvider<T>>();
    if (provider == null) {
      throw FlutterError('Error: No $T found in context');
    }
    return provider.value;
  }
}

/// 继承自InheritedWidget的Provider实现
class InheritedProvider<T extends ChangeNotifier> extends InheritedWidget {
  final T value;
  bool _disposed = false;
  
  /// 检查Provider是否已被释放
  bool get disposed => _disposed;
  
  /// 构造函数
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

/// Provider组件，用于创建和管理ChangeNotifier
class Provider<T extends ChangeNotifier> extends StatefulWidget {
  final Create<T> create;
  final Widget child;
  
  /// 构造函数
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

/// Consumer组件，用于监听Provider的变化并重建UI
class Consumer<T extends ChangeNotifier> extends StatelessWidget {
  final Widget Function(BuildContext context, T value, Widget? child) builder;
  final Widget? child;
  
  /// 构造函数
  const Consumer({super.key, required this.builder, this.child});
  
  @override
  Widget build(BuildContext context) {
    return builder(context, context.get<T>(), child);
  }
}
