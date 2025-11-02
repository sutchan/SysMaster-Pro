import 'package:flutter/material.dart';

/// 自定义的简单Provider实现，用于临时替代官方provider包

/// 创建provider的回调函数类型
typedef Create<T> = T Function(BuildContext context);

/// 基础的ChangeNotifier实现
class ChangeNotifier {
  final List<VoidCallback> _listeners = [];
  bool _disposed = false;

  /// 添加监听器
  void addListener(VoidCallback listener) {
    if (_disposed) {
      throw FlutterError('Cannot add listener to disposed ChangeNotifier');
    }
    _listeners.add(listener);
  }

  /// 移除监听器
  void removeListener(VoidCallback listener) {
    _listeners.remove(listener);
  }

  /// 通知所有监听器
  void notifyListeners() {
    if (_disposed) {
      throw FlutterError('Cannot notify listeners of disposed ChangeNotifier');
    }
    // 复制监听器列表以防在回调中修改
    final listeners = List<VoidCallback>.from(_listeners);
    for (final listener in listeners) {
      listener();
    }
  }

  /// 释放资源
  void dispose() {
    _disposed = true;
    _listeners.clear();
  }

  /// 是否已释放
  bool get disposed => _disposed;
}

/// 简单的InheritedWidget实现
class InheritedProvider<T> extends InheritedWidget {
  final T value;

  const InheritedProvider({
    Key? key,
    required this.value,
    required Widget child,
  }) : super(key: key, child: child);

  @override
  bool updateShouldNotify(covariant InheritedProvider<T> oldWidget) {
    return value != oldWidget.value;
  }
}

/// Provider包装器
class Provider<T extends ChangeNotifier> extends StatefulWidget {
  final Create<T> create;
  final Widget child;

  const Provider({Key? key, required this.create, required this.child}) : super(key: key);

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

/// Provider.of的简单实现
extension ProviderExtension on BuildContext {
  T get<T extends ChangeNotifier>() {
    final InheritedProvider<T>? provider = dependOnInheritedWidgetOfExactType<InheritedProvider<T>>();
    if (provider == null) {
      throw FlutterError('Error: No $T found in context');
    }
    return provider.value;
  }
}

/// Consumer组件的简单实现
class Consumer<T extends ChangeNotifier> extends StatelessWidget {
  final Widget Function(BuildContext context, T value, Widget? child) builder;
  final Widget? child;

  const Consumer({Key? key, required this.builder, this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return builder(context, context.get<T>(), child);
  }
}
