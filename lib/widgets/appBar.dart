import 'package:flutter/material.dart';

/// 自定义应用栏组件
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;
  final Widget? leading;
  final bool centerTitle;
  final double elevation;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double titleSpacing;
  final bool isHome;

  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.automaticallyImplyLeading = true,
    this.leading,
    this.centerTitle = false,
    this.elevation = 4.0,
    this.backgroundColor,
    this.foregroundColor,
    this.titleSpacing = NavigationToolbar.kMiddleSpacing,
    this.isHome = false,
  });

  @override
  Size get preferredSize {
    // 默认应用栏高度，可根据是否为首页进行调整
    return Size.fromHeight(isHome ? 80.0 : kToolbarHeight);
  }

  @override
  /// 构建组件
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    // 构建 AppBar
    return AppBar(
      title: title,
      actions: actions,
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: leading,
      centerTitle: centerTitle,
      elevation: elevation,
      backgroundColor: backgroundColor ?? _getBackgroundColor(isDarkMode),
      foregroundColor: foregroundColor ?? _getForegroundColor(isDarkMode),
      titleSpacing: titleSpacing,
      shape: _buildAppBarShape(),
      shadowColor: Colors.black.withAlpha((255 * 0.2).round()),
      // 首页应用栏底部内容
      bottom: isHome ? _buildHomeAppBarBottom(context) : null,
    );
  }

  /// 构建首页应用栏底部内容
  PreferredSizeWidget _buildHomeAppBarBottom(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(4.0),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).primaryColor,
              Theme.of(context).primaryColorLight,
              Theme.of(context).colorScheme.secondary,
            ],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
      ),
    );
  }

  /// 获取导航栏背景色
  Color _getBackgroundColor(bool isDarkMode) {
    return isDarkMode
        ? const Color(0xFF1E1E1E)
        : Colors.white;
  }

  /// 获取导航栏前景色
  Color _getForegroundColor(bool isDarkMode) {
    return isDarkMode
        ? Colors.white
        : Colors.black87;
  }

  /// 构建应用栏形状
  ShapeBorder _buildAppBarShape() {
    return const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        bottomLeft: Radius.circular(16.0),
        bottomRight: Radius.circular(16.0),
      ),
    );
  }
}

/// 应用栏操作按钮组件
class AppBarActionButton extends StatelessWidget {
  final IconData icon;
  final String? tooltip;
  final VoidCallback? onPressed;
  final bool isActive;
  final Color? activeColor;

  const AppBarActionButton({
    super.key,
    required this.icon,
    this.tooltip,
    this.onPressed,
    this.isActive = false,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconColor = isActive
        ? (activeColor ?? theme.primaryColor)
        : theme.iconTheme.color;

    return IconButton(
      icon: Icon(icon),
      tooltip: tooltip,
      onPressed: onPressed,
      color: iconColor,
      iconSize: 24.0,
      padding: const EdgeInsets.all(8.0),
      splashRadius: 24.0,
      // 设置点击波纹颜色和高亮颜色
      splashColor: theme.primaryColor.withAlpha((255 * 0.3).round()),
      highlightColor: theme.primaryColor.withAlpha((255 * 0.1).round()),
    );
  }
}

/// 响应式应用栏组件
class ResponsiveAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title;
  final List<Widget>? desktopActions;
  final List<Widget>? mobileActions;
  final bool automaticallyImplyLeading;
  final Widget? leading;

  const ResponsiveAppBar({
    super.key,
    required this.title,
    this.desktopActions,
    this.mobileActions,
    this.automaticallyImplyLeading = true,
    this.leading,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 根据屏幕宽度判断是否为桌面模式
        final isDesktop = constraints.maxWidth >= 600;

        return CustomAppBar(
          title: title,
          actions: isDesktop ? desktopActions : mobileActions,
          automaticallyImplyLeading: automaticallyImplyLeading,
          leading: leading,
          // 在移动端居中标题
          centerTitle: !isDesktop,
        );
      },
    );
  }
}

/// 可搜索应用栏组件
class SearchableAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;
  final Widget? leading;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<bool>? onSearchModeChanged;

  const SearchableAppBar({
    super.key,
    required this.title,
    this.actions,
    this.automaticallyImplyLeading = true,
    this.leading,
    this.onSearchChanged,
    this.onSearchModeChanged,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  State<SearchableAppBar> createState() => _SearchableAppBarState();
}

class _SearchableAppBarState extends State<SearchableAppBar> {
  late bool _isSearching;
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _isSearching = false;
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    /// 切换搜索模式
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        widget.onSearchChanged?.call('');
      }
      widget.onSearchModeChanged?.call(_isSearching);
    });
  }

  /// 搜索文本变更回调
  void _onSearchTextChanged(String text) {
    widget.onSearchChanged?.call(text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      title: _isSearching ? _buildSearchField(theme) : Text(widget.title),
      actions: _buildActions(),
      automaticallyImplyLeading: widget.automaticallyImplyLeading,
      leading: widget.leading,
    );
  }

  /// 构建搜索输入框
  Widget _buildSearchField(ThemeData theme) {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: '搜索...',
        hintStyle: TextStyle(
          color: theme.brightness == Brightness.dark
              ? Colors.white60
              : Colors.black38,
        ),
        border: InputBorder.none,
        prefixIcon: Icon(
          Icons.search,
          color: theme.brightness == Brightness.dark
              ? Colors.white60
              : Colors.black38,
        ),
      ),
      style: TextStyle(
        color: theme.brightness == Brightness.dark
            ? Colors.white
            : Colors.black87,
      ),
      autofocus: true,
      onChanged: _onSearchTextChanged,
      textInputAction: TextInputAction.search,
    );
  }

  /// 构建应用栏右侧操作按钮
  List<Widget> _buildActions() {
    final List<Widget> actions = [];

    if (_isSearching) {
      actions.add(AppBarActionButton(
        icon: Icons.close,
        tooltip: '关闭搜索',
        onPressed: _toggleSearch,
      ));
    } else {
      actions.add(AppBarActionButton(
        icon: Icons.search,
        tooltip: '搜索',
        onPressed: _toggleSearch,
      ));

      if (widget.actions != null) {
        actions.addAll(widget.actions!);
      }
    }

    return actions;
  }
}