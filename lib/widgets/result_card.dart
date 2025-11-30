// 鏂囦欢鍚? result_card.dart
// 鐗堟湰: 1.0.6
// 鏇存柊鏃ユ湡: 2024-01-15
// 浣滆€? Sut
// 鎻忚堪: 缁存姢缁撴灉鍗＄墖缁勪欢锛岀敤浜庢樉绀虹郴缁熺淮鎶や换鍔＄殑鎵ц缁撴灉

import 'package:flutter/material.dart';

/// 缁存姢缁撴灉鍗＄墖缁勪欢
///
/// 鐢ㄤ簬鏄剧ず绯荤粺缁存姢浠诲姟鐨勬墽琛岀粨鏋滐紝鍖呮嫭浠诲姟绫诲瀷銆佺姸鎬併€佹秷鎭拰鏃堕棿绛変俊鎭?class ResultCard extends StatelessWidget {
  /// 缁存姢缁撴灉鏁版嵁
  final Map<String, dynamic> result;
  
  /// 鐐瑰嚮浜嬩欢鍥炶皟
  final VoidCallback? onTap;

  /// 鏋勯€犲嚱鏁?  ///
  /// [result] 鏄淮鎶ょ粨鏋滄暟鎹紝鍖呭惈浠诲姟绫诲瀷銆佺姸鎬併€佹秷鎭拰鏃堕棿绛変俊鎭?  /// [onTap] 鏄偣鍑讳簨浠跺洖璋冿紝鐢ㄤ簬鏌ョ湅璇︾粏淇℃伅
  const ResultCard({super.key, required this.result, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _getTaskName(result['taskType']),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                _getStatusIndicator(result['success'] ?? false),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              (result['message'] ?? '').toString(),
              style: TextStyle(color: Colors.grey[700]),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDate(result['timestamp']),
                  style: TextStyle(color: Colors.grey[500], fontSize: 12),
                ),
                _buildDetailsButton(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 鑾峰彇鐘舵€佹寚绀哄櫒
  ///
  /// [success] 琛ㄧず浠诲姟鏄惁鎴愬姛鎵ц
  /// 杩斿洖涓€涓渾褰㈡寚绀哄櫒锛屾垚鍔熶负缁胯壊锛屽け璐ヤ负绾㈣壊
  Widget _getStatusIndicator(bool success) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: success ? Colors.green : Colors.red,
      ),
    );
  }

  /// 鑾峰彇浠诲姟鍚嶇О
  ///
  /// [type] 鏄换鍔＄被鍨?  /// 杩斿洖瀵瑰簲鐨勪换鍔″悕绉板瓧绗︿覆
  String _getTaskName(dynamic type) {
    final Map<String, String> taskNames = {
      'memoryCleanup': 'Memory Cleanup',
      'diskCleanup': 'Disk Cleanup',
      'systemOptimization': 'System Optimization',
      'fullMaintenance': 'Full Maintenance',
    };
    return taskNames[type?.toString() ?? ''] ?? 'Unknown Task';
  }

  /// 鏍煎紡鍖栨棩鏈?  ///
  /// [dateValue] 鏄棩鏈熷€硷紝鍙互鏄瓧绗︿覆鎴?DateTime 瀵硅薄
  /// 杩斿洖鏍煎紡鍖栧悗鐨勭浉瀵规椂闂村瓧绗︿覆锛屽 "3 days ago" 鎴?"Just now"
  String _formatDate(dynamic dateValue) {
    DateTime formattedDate;
    if (dateValue is String && dateValue.isNotEmpty) {
      try {
        formattedDate = DateTime.parse(dateValue);
      } catch (_) {
        return 'Unknown Time';
      }
    } else if (dateValue is DateTime) {
      formattedDate = dateValue;
    } else {
      return 'Unknown Time';
    }

    final now = DateTime.now();
    final diff = now.difference(formattedDate);

    if (diff.inDays > 0) {
      return '${diff.inDays} days ago';
    } else if (diff.inHours > 0) {
      return '${diff.inHours} hours ago';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes} minutes ago';
    } else {
      return 'Just now';
    }
  }

  /// 鏋勫缓璇︽儏鎸夐挳
  ///
  /// 濡傛灉 [onTap] 涓嶄负绌猴紝杩斿洖涓€涓?"View Details" 鎸夐挳锛屽惁鍒欒繑鍥炵┖缁勪欢
  Widget _buildDetailsButton() {
    if (onTap == null) {
      return const SizedBox.shrink();
    }
    return TextButton(
      onPressed: onTap,
      child: const Text('鏌ョ湅璇︽儏'),
    );
  }
}

