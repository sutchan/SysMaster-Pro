import 'dart:async';

/// Web骞冲彴閻ㄥ嫯鐭惧鍕絹娓氭稖鈧懎鍙挎担鎾崇杽閻?/// 娑撶皢ath_provider閹绘劒绶甸崗鐓庮啇閻ㄥ嚈PI閹恒儱褰?
class Directory {
  final String path;
  Directory(this.path);
  Future<bool> exists() async => true; // Web骞冲彴濞戞挸锕ラ埀顒傜帛濡插憡娼婚弬鎸庣true
  Future<Directory> create({bool recursive = true}) async => this;
}

class File {
  final String path;
  File(this.path);
  Future<bool> exists() async => false; // Web骞冲彴濞戞挸锕ラ埀顒傜帛濡插憡娼婚弬鎸庣false
}

// 婵☆垪鍓濈€氭獤ath_provider闁汇劌鍤圥I
Future<Directory> getApplicationSupportDirectory() async {
  // Web骞冲彴鏉╂柨娲栨稉鈧稉顏囨珓閹风喕鐭惧?  return Directory('/web/config');
}

Future<Directory> getApplicationDocumentsDirectory() async {
  // Web骞冲彴鏉╂柨娲栨稉鈧稉顏囨珓閹风喕鐭惧?  return Directory('/web/documents');
}

Future<Directory> getTemporaryDirectory() async {
  // Web骞冲彴鏉╂柨娲栨稉鈧稉顏囨珓閹风喕鐭惧?  return Directory('/web/temp');
}

Future<String> getApplicationSupportPath() async {
  return '/web/config';
}\n\n

