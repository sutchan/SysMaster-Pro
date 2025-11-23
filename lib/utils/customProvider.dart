/// 文件名: customProvider.dart
/// 
/// 版本: 1.0.3
/// 更新日期: 2025-11-22
/// 描述: 自定义Provider实现，用于状态管理

import 'package:flutter/material.dart';

/// 创建函数类型定义
/// 
/// 定义了一个函数类型，用于在Provider中创建ChangeNotifier实例
typedef Create<T> = T Function(BuildContext context);

/// 扩展BuildContext以方便获取Provider
/// 
/// 提供了便捷的get方法来获取指定类型的Provider值
extension ProviderExtension on BuildContext {
  /// 获取指定类型的Provider值
  /// 
  /// 从widget树中查找并返回指定类型的Provider值
  /// 如果找不到对应类型的Provider，将抛出FlutterError
  /// 
  /// 返回值：指定类型的Provider值
  T get<T extends ChangeNotifier>() {
    final provider = dependOnInheritedWidgetOfExactType<InheritedProvider<T>>();
    if (provider == null) {
      throw FlutterError('Error: No $T found in context');
    }
    return provider.value;
  }
}

/// 继承自InheritedWidget的Provider实现
/// 
/// 这是一个基础Provider类，用于在widget树中传递ChangeNotifier实例
class InheritedProvider<T extends ChangeNotifier> extends InheritedWidget {
  /// Provider持有的ChangeNotifier实例
  final T value;
  
  /// 构造函数
  /// 
  /// 参数：
  /// - key: Widget的key
  /// - value: 要传递的ChangeNotifier实例
  /// - child: 子Widget
  const InheritedProvider({
    super.key,
    required this.value,
    required super.child,
  });
  
  /// 决定是否需要通知依赖此InheritedWidget的Widget
  /// 
  /// 当value发生变化时，返回true以通知依赖的Widget重建
  /// 
  /// 参数：
  /// - oldWidget: 旧的InheritedProvider实例
  /// 
  /// 返回值：如果value发生变化返回true，否则返回false
  @override
  bool updateShouldNotify(covariant InheritedProvider<T> oldWidget) {
    return value != oldWidget.value;
  }
}

/// Provider组件，用于创建和管理ChangeNotifier
/// 
/// 这是一个状态管理组件，负责创建、管理和销毁ChangeNotifier实例
class Provider<T extends ChangeNotifier> extends StatefulWidget {
  /// 创建ChangeNotifier实例的函数
  final Create<T> create;
  
  /// 子Widget
  final Widget child;
  
  /// 构造函数
  /// 
  /// 参数：
  /// - key: Widget的key
  /// - create: 创建ChangeNotifier实例的函数
  /// - child: 子Widget
  const Provider({super.key, required this.create, required this.child});
  
  @override
  State<Provider<T>> createState() => _ProviderState<T>();
}

/// Provider的状态类
/// 
/// 管理ChangeNotifier实例的生命周期
class _ProviderState<T extends ChangeNotifier> extends State<Provider<T>> {
  /// 持有的ChangeNotifier实例
  late T _value;
  
  /// 初始化状态
  /// 
  /// 创建ChangeNotifier实例
  @override
  void initState() {
    super.initState();
    _value = widget.create(context);
  }
  
  /// 销毁状态
  /// 
  /// 释放ChangeNotifier资源
  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }
  
  /// 构建Widget
  /// 
  /// 创建InheritedProvider来传递ChangeNotifier实例
  @override
  Widget build(BuildContext context) {
    return InheritedProvider<T>(
      value: _value,
      child: widget.child,
    );
  }
}

/// Consumer组件，用于监听Provider的变化并重建UI
/// 
/// 当Provider中的ChangeNotifier发生变化时，Consumer会自动重建UI
class Consumer<T extends ChangeNotifier> extends StatelessWidget {
  /// 构建UI的函数
  /// 
  /// 参数：
  /// - context: BuildContext
  /// - value: Provider中的ChangeNotifier实例
  /// - consumerChild: 子Widget，可选
  final Widget Function(
    BuildContext context, 
    T value, 
    Widget? consumerChild
  ) builder;
  
  /// 子Widget，可选
  /// 
  /// 如果提供，这个Widget将被传递给builder函数，但不会在每次重建时重新创建
  final Widget? consumerChild;
  
  /// 构造函数
  /// 
  /// 参数：
  /// - key: Widget的key
  /// - builder: 构建UI的函数
  /// - consumerChild: 子Widget，可选
  const Consumer({super.key, required this.builder, this.consumerChild});
  
  /// 构建Widget
  /// 
  /// 获取Provider中的ChangeNotifier实例并调用builder函数构建UI
  @override
  Widget build(BuildContext context) {
    return builder(context, context.get<T>(), consumerChild);
  }
}
