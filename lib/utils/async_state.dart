//
import 'package:sysmaster_pro/utils/value_equality.dart';

// 通用异步状态封装。
// 代码审查标准 §5：用密封类（sealed）替代散落的布尔标志
// （如 `_isLoading` / `_hasError` / `_hasData` 可同时为真、语义混乱）。
//
// 用法：
//   AsyncState<List<Foo>> state = const AsyncState.loading();
//   if (state.isLoading) { ... }
//   final data = state.data; // 仅在 data 态非空
//   final msg = state.errorMessage; // 仅在 error 态非空
sealed class AsyncState<T> with ValueEquality {
  const AsyncState();

  const factory AsyncState.initial() = _Initial<T>;
  const factory AsyncState.loading() = _Loading<T>;
  const factory AsyncState.data(T data) = _Data<T>;
  const factory AsyncState.error(String message) = _Error<T>;

  /// 是否处于加载中（等价于原 `_isLoading`）。
  bool get isLoading => this is _Loading<T>;

  /// 是否发生过错误（等价于原 `_hasError`）。
  bool get hasError => this is _Error<T>;

  /// 是否已有数据（等价于原 `_hasData`）。
  bool get hasData => this is _Data<T>;

  /// 错误消息；仅 error 态非空，其余为 null。
  String? get errorMessage =>
      this is _Error<T> ? (this as _Error<T>).message : null;

  /// 数据负载；仅 data 态非空，其余为 null。
  T? get data => this is _Data<T> ? (this as _Data<T>).data : null;
}

final class _Initial<T> extends AsyncState<T> {
  const _Initial();

  @override
  List<Object?> get props => const [];
}

final class _Loading<T> extends AsyncState<T> {
  const _Loading();

  @override
  List<Object?> get props => const [];
}

final class _Data<T> extends AsyncState<T> {
  const _Data(this.data);
  @override
  final T data;

  @override
  List<Object?> get props => [data];
}

final class _Error<T> extends AsyncState<T> {
  const _Error(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
