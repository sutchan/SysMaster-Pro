import 'package:flutter/material.dart';

/// 自定义应用导航栏组件
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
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
    Key? key,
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
  }) : super(key: key);

  @override
  Size get preferredSize {
    // 根据屏幕尺寸返回不同高度的导航栏
    return Size.fromHeight(isHome ? 80.0 : kToolbarHeight);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    
    // 获取响应式标题样式
    final titleStyle = _getResponsiveTitleStyle(theme, isDarkMode);
    
    // 创建AppBar主体
    return AppBar(
      title: isHome ? _buildHomeTitle(theme, titleStyle) : _buildRegularTitle(titleStyle),
      actions: actions,
      automaticallyImplyLeading: automaticallyImplyLeading,
      leading: leading,
      centerTitle: centerTitle,
      elevation: elevation,
      backgroundColor: backgroundColor ?? _getBackgroundColor(isDarkMode),
      foregroundColor: foregroundColor ?? _getForegroundColor(isDarkMode),
      titleSpacing: titleSpacing,
      shape: _buildAppBarShape(),
      shadowColor: Colors.black.withOpacity(0.2),
      // 添加导航栏底部装饰
      bottom: isHome ? _buildHomeAppBarBottom(context) : null,
    );
  }

  // 构建首页导航栏标题
  Widget _buildHomeTitle(ThemeData theme, TextStyle titleStyle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: titleStyle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4.0),
        Text(
          '系统优化大师',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.brightness == Brightness.dark
                ? Colors.white60
                : Colors.black54,
            fontWeight: FontWeight.normal,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  // 构建常规导航栏标题
  Widget _buildRegularTitle(TextStyle titleStyle) {
    return Text(
      title,
      style: titleStyle,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  // 构建首页导航栏底部装饰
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

  // 获取响应式标题样式
  TextStyle _getResponsiveTitleStyle(ThemeData theme, bool isDarkMode) {
    return TextStyle(
      fontSize: isHome ? 20.0 : 18.0,
      fontWeight: FontWeight.bold,
      color: isDarkMode ? Colors.white : Colors.black87,
      letterSpacing: 0.5,
    );
  }

  // 获取导航栏背景色
  Color _getBackgroundColor(bool isDarkMode) {
    return isDarkMode 
        ? const Color(0xFF1E1E1E)
        : Colors.white;
  }

  // 获取导航栏前景色
  Color _getForegroundColor(bool isDarkMode) {
    return isDarkMode 
        ? Colors.white
        : Colors.black87;
  }

  // 构建导航栏形状
  ShapeBorder _buildAppBarShape() {
    return const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        bottomLeft: Radius.circular(16.0),
        bottomRight: Radius.circular(16.0),
      ),
    );
  }
}

/// 导航栏操作按钮组件
class AppBarActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool isActive;
  final Color? activeColor;

  const AppBarActionButton({
    Key? key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.isActive = false,
    this.activeColor,
  }) : super(key: key);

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
      // 添加点击动画效果
      splashColor: theme.primaryColor.withOpacity(0.3),
      highlightColor: theme.primaryColor.withOpacity(0.1),
    );
  }
}

/// 响应式导航栏组件
class ResponsiveAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? desktopActions;
  final List<Widget>? mobileActions;
  final bool automaticallyImplyLeading;
  final Widget? leading;

  const ResponsiveAppBar({
    Key? key,
    required this.title,
    this.desktopActions,
    this.mobileActions,
    this.automaticallyImplyLeading = true,
    this.leading,
  }) : super(key: key);

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 根据屏幕宽度决定使用桌面或移动导航栏
        final isDesktop = constraints.maxWidth >= 600;
        
        return CustomAppBar(
          title: title,
          actions: isDesktop ? desktopActions : mobileActions,
          automaticallyImplyLeading: automaticallyImplyLeading,
          leading: leading,
          // 在移动设备上居中标题
          centerTitle: !isDesktop,
        );
      },
    );
  }
}

/// 带搜索功能的导航栏组件
class SearchableAppBar extends StatefulWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;
  final Widget? leading;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<bool>? onSearchModeChanged;

  const SearchableAppBar({
    Key? key,
    required this.title,
    this.actions,
    this.automaticallyImplyLeading = true,
    this.leading,
    this.onSearchChanged,
    this.onSearchModeChanged,
  }) : super(key: key);

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);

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
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        widget.onSearchChanged?.call('');
      }
      widget.onSearchModeChanged?.call(_isSearching);
    });
  }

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
