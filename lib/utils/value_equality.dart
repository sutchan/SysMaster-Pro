// 轻量值相等混入（equatable-lite，零第三方依赖）。
//
// 用途：为不可变数据/状态模型提供基于字段列表（props）的值相等语义，
// 支撑 Provider Selector 细粒度重建、List.contains/remove 成员判定
// 与状态快照对比，避免默认 identity 相等导致的无谓重建与选择失效。
//
// 用法：
//   class Foo with ValueEquality {
//     final int id;
//     final String name;
//     const Foo({required this.id, required this.name});
//
//     @override
//     List<Object?> get props => [id, name];
//   }
//
// 约定：
// - 相等性基于 runtimeType + props，混入类应为不可变值对象；
// - List 按顺序深比较、Set 按无序集合深比较、Map 按键值深比较，
//   嵌套集合与混入了 ValueEquality 的对象均参与内容比较；
// - 哈希与相等保持一致（相等对象哈希必相等）。

/// 值相等混入：子类通过覆写 [props] 声明参与相等性判断的字段。
mixin ValueEquality {
  /// 参与值相等判断的字段，顺序不影响相等性但建议保持声明顺序。
  List<Object?> get props;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ValueEquality || runtimeType != other.runtimeType) {
      return false;
    }
    final a = props;
    final b = other.props;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!_deepEquals(a[i], b[i])) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(props.map(_deepHash));
}

/// 深度相等：递归处理 List / Set / Map，其余回退到 `==`
/// （混入了 ValueEquality 的对象自然按值比较）。
bool _deepEquals(Object? a, Object? b) {
  if (identical(a, b)) return true;
  if (a == null || b == null) return a == b;

  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!_deepEquals(a[i], b[i])) return false;
    }
    return true;
  }

  if (a is Set && b is Set) {
    if (a.length != b.length) return false;
    // 无序成员判定：contains 走元素自身 ==，嵌套 ValueEquality 对象可命中
    return a.every(b.contains);
  }

  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (!b.containsKey(key)) return false;
      if (!_deepEquals(a[key], b[key])) return false;
    }
    return true;
  }

  return a == b;
}

/// 深度哈希：与 [_deepEquals] 对应，保证内容相等的集合哈希一致。
int _deepHash(Object? value) {
  if (value is Set) {
    return Object.hashAllUnordered(value.map(_deepHash));
  }
  if (value is Map) {
    return Object.hashAllUnordered(
      value.entries.map(
        (e) => Object.hash(_deepHash(e.key), _deepHash(e.value)),
      ),
    );
  }
  if (value is List) {
    return Object.hashAll(value.map(_deepHash));
  }
  return value.hashCode;
}
