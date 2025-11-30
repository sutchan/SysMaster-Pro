// 鏂囦欢鍚? custom_app_bar.dart
// 鐗堟湰: 1.0.6
// 鏇存柊鏃ユ湡: 2024-01-15
// 浣滆€? Sut
// 鎻忚堪: 鑷畾涔夊簲鐢ㄦ爮缁勪欢锛岀敤浜庢彁渚涚粺涓€鐨勫簲鐢ㄦ爮鏍峰紡鍜屽姛鑳?import 'package:flutter/material.dart';

/// 鑷畾涔夊簲鐢ㄦ爮
///
/// 鎻愪緵涓€涓粺涓€椋庢牸鐨勫簲鐢ㄦ爮缁勪欢锛屼负搴旂敤鎻愪緵缁熶竴鐨勫ご閮ㄦ牱寮忓拰瀵艰埅鍔熻兘
/// 瀹炵幇浜?[PreferredSizeWidget] 鎺ュ彛锛屽彲浠ョ洿鎺ヤ綔涓?[Scaffold] 鐨?`appBar` 灞炴€т娇鐢?class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// 搴旂敤鏍囬鏂囨湰
  final String title;

  /// 鏋勯€犲嚱鏁?  ///
  /// [title] 鏄簲鐢ㄦ爮鏄剧ず鐨勬爣棰樻枃鏈?  const CustomAppBar({
    Key? key,
    required this.title,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      centerTitle: true,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

