// 文件名:main_layout.dart
// 版本: 1.0.0
// 更新日期: 2025-12-05
// 作者: Sut
// 描述: SysMaster-Pro 涓诲簲鐢竷灞组件锛屽寘鍚閮鑸爮銆佷晶杈瑰鑸爮鍜屼富鍐呭鍖
import 'package:flutter/material.dart';
import 'side_navigation.dart';
import '../utils/theme_utils.dart';
// 涓诲簲鐢竷灞组件
class MainLayout extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;
  final Widget child;
  const MainLayout({
    Key key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.child,
  }) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      // 绂佺敤榛樿鐨凙ppBar锛屼娇鐢嚜瀹氫箟鐨勯閮鑸爮
      appBar: null,
      body: Column(
        children: [
          // 椤堕儴瀵艰埅鏍忥, 楂樺害60px
          _buildTopNav(context),
          // 涓讳綋鍐呭鍖猴, 包含渚竟瀵艰埅鍜屼富鍐呭
          Expanded(
            child: Row(
              children: [
                // 渚竟瀵艰埅鏍忥, 瀹藉害240px
                SideNavigation(
                  selectedIndex: selectedIndex,
                  onItemSelected: onItemSelected,
                  showSideNavOnMobile: true,
                  child: Container(),
                ),
                // 涓诲唴瀹瑰尯锛岃嚜閫傚簲瀹藉害
                Expanded(
                  child: Container(
                    // 涓诲唴瀹瑰尯鑳屾櫙鑹
                    color: isDark
                         AppTheme.darkBackgroundColor
                        : AppTheme.lightBackgroundColor,
                    // 娣诲姞鍐呰竟璺6px
                    padding: const EdgeInsets.all(16),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
          // 搴曢儴鐘舵佹爮锛岄珮搴0px
          _buildBottomStatusBar(context),
        ],
      ),
    );
  }
  // 构建椤堕儴瀵艰埅鏍
  Widget _buildTopNav(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      // 椤堕儴瀵艰埅鏍忛珮搴0px
      height: 60,
      // 鑳屾櫙鑹
      color: isDark  AppTheme.darkBackgroundColor : Colors.white,
      // 娣诲姞搴曢儴杈规
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color:
                isDark  AppTheme.darkBorderColor : AppTheme.lightBorderColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 宸晶锛氬簲鐢悕绉
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'SysMaster-Pro',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color:
                    isDark  AppTheme.darkTextColor : AppTheme.lightTextColor,
              ),
            ),
          ),
          // 鍙充晶锛氳缃寜閽
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                // 杩欓噷鍙互娣诲姞鍏朵粬椤堕儴瀵艰埅鎸夐挳
                IconButton(
                  icon: Icon(
                    Icons.settings,
                    color: isDark
                         AppTheme.darkSecondaryTextColor
                        : AppTheme.lightSecondaryTextColor,
                  ),
                  onPressed: () {
                    // 鍒囨崲鍒拌缃板闈
                    onItemSelected(10);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  // 构建搴曢儴鐘舵佹爮
  Widget _buildBottomStatusBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      // 搴曢儴鐘舵佹爮楂樺害30px
      height: 30,
      // 鑳屾櫙鑹
      color: isDark  AppTheme.darkBackgroundColor : Colors.white,
      // 娣诲姞椤堕儴杈规
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color:
                isDark  AppTheme.darkBorderColor : AppTheme.lightBorderColor,
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 宸晶锛氱増鏈俊鎭
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              '版本: 1.0.0',
              style: TextStyle(
                fontSize: 12,
                color: isDark
                     AppTheme.darkSecondaryTextColor
                    : AppTheme.lightSecondaryTextColor,
              ),
            ),
          ),
          // 鍙充晶锛氱状态佹寚绀哄櫒
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                // 鐘舵佹寚绀哄櫒
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppTheme.successColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '杩愯涓,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                         AppTheme.darkSecondaryTextColor
                        : AppTheme.lightSecondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
