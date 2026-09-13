// 侧边导航·品牌区与页脚（part 拆分，同库私有成员可直接访问）。
part of 'side_navigation.dart';

extension _SideNavigationChrome on _SideNavigationState {
  Widget _buildBrand(bool isDark) {
    return Padding(
      padding: EdgeInsets.only(
        left: _isCollapsed ? 14 : 12,
        top: 8,
        bottom: 4,
        right: 8,
      ),
      child: Row(
        children: [
          const SysBrandMark(),
          if (!_isCollapsed) ...[
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'SysMaster-Pro',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppTheme.darkTextColor
                          : AppTheme.primaryColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '系统优化与性能管理',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: isDark
                          ? AppTheme.darkSecondaryTextColor
                          : AppTheme.lightSecondaryTextColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// 底部页脚：设置 / 关于（专家版）全局入口。
  Widget _buildFooter(bool isDark, bool isExpert) {
    final borderColor = isDark
        ? AppTheme.darkBorderColor
        : AppTheme.lightBorderColor;
    final iconColor = isDark
        ? AppTheme.darkSecondaryTextColor
        : AppTheme.lightSecondaryTextColor;
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: borderColor)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: Icon(Icons.settings_outlined, size: 20, color: iconColor),
            tooltip: '应用设置',
            onPressed: () => _navigateByRoute('/settings'),
          ),
          if (isExpert)
            IconButton(
              icon: Icon(Icons.info_outline, size: 20, color: iconColor),
              tooltip: '关于',
              onPressed: () => _navigateByRoute('/about'),
            ),
        ],
      ),
    );
  }
}
