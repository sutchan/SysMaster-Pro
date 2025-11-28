// 锟侥硷拷锟斤拷: side_navigation.dart
// 锟芥本: 1.0.6
// 锟斤拷锟斤拷锟斤拷锟斤拷: 2024-01-15
// 锟斤拷锟斤拷: Sut
// 锟斤拷锟斤拷: 锟斤拷叩锟斤拷锟斤拷锟斤拷锟斤拷锟斤拷锟结供应锟矫筹拷锟斤拷锟斤拷锟揭拷锟斤拷锟斤拷锟斤拷锟?
import 'package:flutter/material.dart';

/// Side navigation bar component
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
            color: Colors.black.withValues(alpha: 0.1 * 255.0),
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

  // Build navigation bar header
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
                      '系统锟脚伙拷锟斤拷师',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            )
          : Icon(Icons.shield, size: 24.0, color: theme.primaryColor),
    );
  }

  // Build navigation item list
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

  // Build navigation bar footer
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
              tooltip: isExpanded ? 'Collapse sidebar' : 'Expand sidebar',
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

  // Get navigation item list
  List<_NavigationItemData> _getNavigationItems() {
    return [
      _NavigationItemData(
        icon: Icons.dashboard,
        title: 'Dashboard',
        badge: null,
      ),
      _NavigationItemData(
        icon: Icons.monitor,
        title: 'Performance Monitor',
        badge: null,
      ),
      _NavigationItemData(
        icon: Icons.auto_awesome,
        title: 'System Optimization',
        badge: null,
      ),
      _NavigationItemData(
        icon: Icons.storage,
        title: 'Disk Management',
        badge: null,
      ),
      _NavigationItemData(
        icon: Icons.settings,
        title: 'Settings',
        badge: null,
      ),
      _NavigationItemData(
        icon: Icons.info_outline,
        title: 'About',
        badge: 'Pro',
      ),
      // Add more navigation items to match the page count in main.dart
      _NavigationItemData(
        icon: Icons.memory,
        title: 'Process Manager',
        badge: null,
      ),
      _NavigationItemData(
        icon: Icons.sd_storage,
        title: 'Memory Optimizer',
        badge: null,
      ),
      _NavigationItemData(
        icon: Icons.network_check,
        title: 'Network Monitor',
        badge: null,
      ),
      _NavigationItemData(
        icon: Icons.history,
        title: 'Log Viewer',
        badge: null,
      ),
      _NavigationItemData(
        icon: Icons.cleaning_services,
        title: 'Cleanup History',
        badge: null,
      ),
    ];
  }
}

/// Navigation item data model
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

/// Single navigation item component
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
        ? selectedColor.withValues(alpha: 0.1 * 255.0)
        : Colors.transparent;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0),
      splashColor: selectedColor.withValues(alpha: 0.2 * 255.0),
      highlightColor: selectedColor.withValues(alpha: 0.1 * 255.0),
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

  // Build badge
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

/// Responsive side navigation layout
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
          // Desktop layout: side navigation + main content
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
          // Mobile layout: toggleable side navigation bar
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

  // Build main content area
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
