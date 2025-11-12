import 'package:flutter/material.dart';

/// 左侧导航栏组件
class SideNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final bool isExpanded;
  final ValueChanged<bool>? onExpandedChanged;
  final double width;
  final double expandedWidth;
  final Color? backgroundColor;
  final Color? selectedItemColor;
  final Color? unselectedItemColor;
  final bool showDivider;
  final bool showHeader;
  final bool showFooter;

  const SideNavigation({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    this.isExpanded = true,
    this.onExpandedChanged,
    this.width = 72.0,
    this.expandedWidth = 240.0,
    this.backgroundColor,
    this.selectedItemColor,
    this.unselectedItemColor,
    this.showDivider = true,
    this.showHeader = true,
    this.showFooter = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final navWidth = isExpanded ? expandedWidth : width;

    return Container(
      width: navWidth,
      height: double.infinity,
      decoration: BoxDecoration(
        color: backgroundColor ??
            (isDarkMode ? const Color(0xFF2A2A2A) : Colors.white),
        border: showDivider
            ? Border(
                right: BorderSide(
                color: isDarkMode
                    ? const Color(0xFF3A3A3A)
                    : const Color(0xFFE0E0E0),
                width: 1.0,
              ))
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8.0,
            spreadRadius: 2.0,
            offset: const Offset(2.0, 0.0),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            if (showHeader) _buildHeader(context),
            Expanded(
              child: _buildNavigationItems(context),
            ),
            if (showFooter) _buildFooter(context),
          ],
        ),
      ),
    );
  }

  // 构建导航栏头部
  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding:
          isExpanded ? const EdgeInsets.all(16.0) : const EdgeInsets.all(8.0),
      child: isExpanded
          ? Row(
              children: [
                Icon(Icons.shield, size: 32.0, color: theme.primaryColor),
                const SizedBox(width: 12.0),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SysMaster Pro',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '系统优化大师',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            )
          : Icon(Icons.shield, size: 24.0, color: theme.primaryColor),
    );
  }

  // 构建导航项目列表
  Widget _buildNavigationItems(BuildContext context) {
    final theme = Theme.of(context);
    final items = _getNavigationItems();

    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final isSelected = selectedIndex == index;

        return _NavigationItem(
          icon: item.icon,
          title: item.title,
          isSelected: isSelected,
          isExpanded: isExpanded,
          onTap: () => onItemSelected(index),
          selectedColor: selectedItemColor ?? theme.primaryColor,
          unselectedColor: unselectedItemColor ??
              (theme.brightness == Brightness.dark
                  ? Colors.grey.shade400
                  : Colors.grey.shade600),
          badge: item.badge,
        );
      },
    );
  }

  // 构建导航栏底部
  Widget _buildFooter(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          if (showDivider)
            Divider(
              color: isDarkMode
                  ? const Color(0xFF3A3A3A)
                  : const Color(0xFFE0E0E0),
              height: 1.0,
            ),
          IconButton(
            icon: Icon(isExpanded ? Icons.chevron_left : Icons.chevron_right),
            tooltip: isExpanded ? '收起侧边栏' : '展开侧边栏',
            onPressed: onExpandedChanged != null
                ? () => onExpandedChanged!(!isExpanded)
                : null,
            color: theme.iconTheme.color,
            iconSize: 20.0,
            padding: const EdgeInsets.all(12.0),
          ),
        ],
      ),
    );
  }

  // 获取导航项目列表
  List<_NavigationItemData> _getNavigationItems() {
    return [
      _NavigationItemData(
        icon: Icons.dashboard,
        title: '仪表盘',
        badge: null,
      ),
      _NavigationItemData(
        icon: Icons.monitor,
        title: '性能监控',
        badge: null,
      ),
      _NavigationItemData(
        icon: Icons.auto_awesome,
        title: '系统优化',
        badge: null,
      ),

      _NavigationItemData(
        icon: Icons.storage,
        title: '磁盘管理',
        badge: null,
      ),
      _NavigationItemData(
        icon: Icons.settings,
        title: '系统设置',
        badge: null,
      ),
      _NavigationItemData(
        icon: Icons.info_outline,
        title: '关于',
        badge: 'Pro',
      ),
      // 娣诲姞鏇村瀵艰埅椤逛互鍖归厤main.dart涓殑椤甸潰鏁伴噺
      _NavigationItemData(
        icon: Icons.memory,
        title: '进程管理',
        badge: null,
      ),
      _NavigationItemData(
        icon: Icons.sd_storage,
        title: '内存优化',
        badge: null,
      ),
      _NavigationItemData(
        icon: Icons.network_check,
        title: '网络监控',
        badge: null,
      ),
      _NavigationItemData(
        icon: Icons.history,
        title: '日志查看',
        badge: null,
      ),
      _NavigationItemData(
        icon: Icons.cleaning_services,
        title: '清理历史',
        badge: null,
      ),
    ];
  }
}

/// 瀵艰埅椤圭洰数据妯″瀷
class _NavigationItemData {
  final IconData icon;
  final String title;
  final String? badge;

  _NavigationItemData({
    required this.icon,
    required this.title,
    this.badge,
  });
}

/// 鍗曚釜瀵艰埅椤圭洰缁勪欢
class _NavigationItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isSelected;
  final bool isExpanded;
  final VoidCallback onTap;
  final Color selectedColor;
  final Color unselectedColor;
  final String? badge;

  const _NavigationItem({
    required this.icon,
    required this.title,
    required this.isSelected,
    required this.isExpanded,
    required this.onTap,
    required this.selectedColor,
    required this.unselectedColor,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconColor = isSelected ? selectedColor : unselectedColor;
    final backgroundColor = isSelected
        ? selectedColor.withOpacity(0.1) // 保持原方法，因为withValues可能不是标准方法
        : Colors.transparent;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0),
      splashColor: selectedColor.withOpacity(0.2),
      highlightColor:
          selectedColor.withOpacity(0.1),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: isExpanded
            ? const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0)
            : const EdgeInsets.all(12.0),
        margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: isExpanded
            ? Row(
                children: [
                  Icon(icon, size: 24.0, color: iconColor),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: isSelected ? selectedColor : null,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (badge != null) _buildBadge(context),
                ],
              )
            : Stack(
                children: [
                  Icon(icon, size: 24.0, color: iconColor),
                  if (badge != null)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Transform.scale(
                        scale: 0.7,
                        child: _buildBadge(context),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  // 构建徽章
  Widget _buildBadge(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
      decoration: BoxDecoration(
        color: theme.primaryColor,
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Text(
        badge!,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10.0,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// 响应式侧边导航布局
class ResponsiveSideNavigationLayout extends StatefulWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;
  final bool showSideNavOnMobile;
  final Widget child;

  const ResponsiveSideNavigationLayout({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    this.showSideNavOnMobile = false,
    required this.child,
  });

  @override
  State<ResponsiveSideNavigationLayout> createState() =>
      _ResponsiveSideNavigationLayoutState();
}

class _ResponsiveSideNavigationLayoutState
    extends State<ResponsiveSideNavigationLayout> {
  bool _isSideNavExpanded = true;
  bool _isMobileSideNavVisible = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1024;
        final showSideNav = isDesktop ||
            (widget.showSideNavOnMobile && _isMobileSideNavVisible);

        if (isDesktop) {
          // 桌面端布局：侧边导航 + 主内容
          return Row(
            children: [
              SideNavigation(
                selectedIndex: widget.selectedIndex,
                onItemSelected: widget.onItemSelected,
                isExpanded: _isSideNavExpanded,
                onExpandedChanged: (expanded) {
                  setState(() {
                    _isSideNavExpanded = expanded;
                  });
                },
              ),
              Expanded(
                child: _buildMainContent(context),
              ),
            ],
          );
        } else {
          // 移动端布局：可切换显示的侧边导航栏
          return Stack(
            children: [
              _buildMainContent(context, showMobileToggle: true),
              if (showSideNav)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    color: Colors.white,
                    width: 280.0,
                    child: SideNavigation(
                      selectedIndex: widget.selectedIndex,
                      onItemSelected: (index) {
                        widget.onItemSelected(index);
                        setState(() {
                          _isMobileSideNavVisible = false;
                        });
                      },
                      isExpanded: true,
                      onExpandedChanged: null,
                    ),
                  ),
                ),
            ],
          );
        }
      },
    );
  }

  // 构建主体内容区域
  Widget _buildMainContent(BuildContext context,
      {bool showMobileToggle = false}) {
    return Scaffold(
      floatingActionButton: showMobileToggle
          ? FloatingActionButton(
              onPressed: () {
                setState(() {
                  _isMobileSideNavVisible = !_isMobileSideNavVisible;
                });
              },
              backgroundColor: Theme.of(context).primaryColor,
              mini: true,
              child: Icon(
                _isMobileSideNavVisible ? Icons.close : Icons.menu,
              ),
            )
          : null,
      body: widget.child,
    );
  }
}
