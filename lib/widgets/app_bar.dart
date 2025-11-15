import 'package:flutter/material.dart';

/// Custom application bar component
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
    // Default app bar height, can be adjusted based on whether it is the home page
    return Size.fromHeight(isHome ? 80.0 : kToolbarHeight);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    // Build AppBar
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
      // Home page app bar bottom content
      bottom: isHome ? _buildHomeAppBarBottom(context) : null,
    );
  }

  // Build home app bar bottom content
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

  // Get navigation bar background color
  Color _getBackgroundColor(bool isDarkMode) {
    return isDarkMode
        ? const Color(0xFF1E1E1E)
        : Colors.white;
  }

  // Get navigation bar foreground color
  Color _getForegroundColor(bool isDarkMode) {
    return isDarkMode
        ? Colors.white
        : Colors.black87;
  }

  // Build app bar shape
  ShapeBorder _buildAppBarShape() {
    return const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        bottomLeft: Radius.circular(16.0),
        bottomRight: Radius.circular(16.0),
      ),
    );
  }
}

/// App bar action button component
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
      // Set splash color and highlight color
      splashColor: theme.primaryColor.withAlpha((255 * 0.3).round()),
      highlightColor: theme.primaryColor.withAlpha((255 * 0.1).round()),
    );
  }
}

/// Responsive app bar component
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
  Size get preferredSize => Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Determine if it is desktop mode based on screen width
        final isDesktop = constraints.maxWidth >= 600;

        return CustomAppBar(
          title: title,
          actions: isDesktop ? desktopActions : mobileActions,
          automaticallyImplyLeading: automaticallyImplyLeading,
          leading: leading,
          // Center title on mobile
          centerTitle: !isDesktop,
        );
      },
    );
  }
}

/// Searchable app bar component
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
        hintText: 'Search...',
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
        tooltip: 'Close search',
        onPressed: _toggleSearch,
      ));
    } else {
      actions.add(AppBarActionButton(
        icon: Icons.search,
        tooltip: 'Search',
        onPressed: _toggleSearch,
      ));

      if (widget.actions != null) {
        actions.addAll(widget.actions!);
      }
    }

    return actions;
  }
}