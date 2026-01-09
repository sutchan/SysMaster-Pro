// 绯荤粺娓呯悊妯″潡鎶借薄绫?// 鏂囦欢鐗堟湰: 1.0.14
// 鏇存柊鏃ユ湡: 2025-12-26
// 浣滆€? Sut
// 鍔熻兘: 瀹氫箟绯荤粺娓呯悊妯″潡鐨勬娊璞℃帴鍙ｏ紝鐢ㄤ簬涓嶅悓骞冲彴鐨勫疄鐜?import 'dart:async';
import '../models/system_cleanup.dart';

/// 绯荤粺娓呯悊妯″潡鎶借薄绫伙紝瀹氫箟浜嗙郴缁熸竻鐞嗙殑鏍稿績鎺ュ彛
abstract class SystemCleanup {
  /// 鎵弿鍨冨溇鏂囦欢
  /// [junkTypes] - 瑕佹壂鎻忕殑鍨冨溇鏂囦欢绫诲瀷鍒楄〃
  /// 杩斿洖鍊? 鎵弿鍒扮殑鍨冨溇鏂囦欢鍒楄〃
  Future<List<JunkFile>> scanJunkFiles(List<JunkType> junkTypes);
  
  /// 娓呯悊鍨冨溇鏂囦欢
  /// [junkFiles] - 瑕佹竻鐞嗙殑鍨冨溇鏂囦欢鍒楄〃
  /// 杩斿洖鍊? 娓呯悊缁撴灉
  Future<CleanupResult> cleanupJunkFiles(List<JunkFile> junkFiles);
  
  /// 鑾峰彇娓呯悊鍘嗗彶璁板綍
  /// 杩斿洖鍊? 娓呯悊鍘嗗彶璁板綍鍒楄〃
  Future<List<CleanupHistory>> getCleanupHistory();
  
  /// 淇濆瓨娓呯悊鍘嗗彶璁板綍
  /// [history] - 瑕佷繚瀛樼殑娓呯悊鍘嗗彶璁板綍
  Future<void> saveCleanupHistory(CleanupHistory history);
  
  /// 璁剧疆娓呯悊杩涘害鍥炶皟
  /// [callback] - 杩涘害鍥炶皟鍑芥暟锛屽弬鏁颁负杩涘害鍊硷紙0.0-1.0锛?  void setProgressCallback(void Function(double) callback);
  
  /// 閲婃斁璧勬簮
  void dispose();
}
