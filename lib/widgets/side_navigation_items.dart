// 侧边导航·分组标题与导航项渲染（part 拆分，同库私有成员可直接访问）。
part of 'side_navigation.dart';

extension _SideNavigationItems on _SideNavigationState {
  /// 分组标题（大写、弱化色），对应原型侧栏分组文案。
  Widget _buildGroupHeader(BuildContext context, String group, bool isFirst) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final label = AppSettings.navigationGroupLabels[group] ?? group;
    return Semantics(
      identifier: 'nav_group_$group',
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, isFirst ? 8 : 14, 16, 6),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.06,
            color: isDark
                ? AppTheme.darkSecondaryTextColor
                : AppTheme.lightSecondaryTextColor,
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, int index, NavigationItem item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = widget.selectedIndex == index;
    final icon = _getIconForRoute(item.icon);
    final primary = AppTheme.primaryColor;
    final textColor = isDark ? AppTheme.darkTextColor : AppTheme.primaryColor;
    final idleColor = isDark
        ? AppTheme.darkSecondaryTextColor
        : AppTheme.lightSecondaryTextColor;

    final highlightBg = isSelected
        ? (isDark
              ? AppTheme.primaryColor.withValues(alpha: 0.16)
              : AppTheme.primaryColor.withValues(alpha: 0.10))
        : Colors.transparent;

    return GestureDetector(
      onTap: () => widget.onItemSelected(index),
      child: Semantics(
        identifier: 'nav_item_$index',
        child: Container(
          height: 44,
          margin: EdgeInsets.symmetric(
            horizontal: _isCollapsed ? 8 : 10,
            vertical: 1,
          ),
          decoration: BoxDecoration(
            color: highlightBg,
            borderRadius: BorderRadius.circular(8),
          ),
          padding: EdgeInsets.symmetric(horizontal: _isCollapsed ? 0 : 10),
          child: Row(
            children: [
              if (isSelected) ...[
                Container(
                  width: 3,
                  height: 18,
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                SizedBox(width: _isCollapsed ? 2 : 8),
              ],
              Icon(icon, size: 20, color: isSelected ? primary : idleColor),
              if (!_isCollapsed) const SizedBox(width: 12),
              if (!_isCollapsed)
                Expanded(
                  child: Text(
                    item.title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                      color: isSelected ? textColor : idleColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
