// lib/screens/about_screen.dart v1.6.3
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/sysmaster_widgets.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen>
    with SingleTickerProviderStateMixin {
  final String _appVersion = '1.6.0';
  final String _buildDate = '2025-12-29';
  late AnimationController _controller;
  late Animation<double> _fadeInAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    );
    _fadeInAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final isDark = settingsProvider.settings.themeMode == 'dark';

    return Scaffold(
      key: const Key('screen-about'),
      appBar: AppBar(
        title: const Text('About'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeInAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    _buildAppIcon(isDark),
                    const SizedBox(height: 28),
                    _buildAppName(isDark),
                    const SizedBox(height: 12),
                    _buildVersionInfo(isDark),
                    const SizedBox(height: 40),
                    _buildCopyright(isDark),
                    const SizedBox(height: 24),
                    _buildLinks(isDark),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAppIcon(bool isDark) {
    return Hero(
      tag: 'appIcon',
      child: Semantics(
        identifier: 'about_app_icon',
        child: Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              isDark ? Colors.blue[600]! : Colors.blue[400]!,
              isDark ? Colors.blue[800]! : Colors.blue[600]!,
              isDark ? Colors.purple[700]! : Colors.purple[500]!,
            ],
          ),
          borderRadius: BorderRadius.circular(32),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withValues(alpha: 0.3),
              blurRadius: 25,
              offset: const Offset(0, 15),
            ),
            BoxShadow(
              color: Colors.purple.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Icon(
              Icons.speed,
              size: 72,
              color: Colors.white,
            ),
            Positioned(
              bottom: 10,
              right: 10,
              child: Semantics(
                identifier: 'about_verified_badge',
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                child: const Icon(
                  Icons.check_circle,
                  size: 20,
                  color: Colors.blue,
                ),
              ),
            ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildAppName(bool isDark) {
    return SizedBox(
      width: 200,
      child: Text(
          'SysMaster-Pro',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
    );
  }

  Widget _buildVersionInfo(bool isDark) {
    return Column(
      children: [
        Semantics(
          identifier: 'about_version_info',
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[800] : Colors.grey[100],
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isDark ? Colors.grey[700]! : Colors.grey[200]!,
              width: 1,
            ),
          ),
          child: Text(
            'Version $_appVersion',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.blue[400] : Colors.blue[600],
            ),
          ),
        ),
        ),
        const SizedBox(height: 8),
        Text(
          'Build Date: $_buildDate',
          style: TextStyle(
            fontSize: 13,
            color: isDark ? Colors.grey[400] : Colors.grey[500],
          ),
        ),
      ],
    );
  }

  Widget _buildCopyright(bool isDark) {
    return Column(
      children: [
        Text(
          '\u00A9 2025 SysMaster-Pro',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.grey[300] : Colors.grey[600],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Built with Flutter Technology',
          style: TextStyle(
            fontSize: 13,
            color: isDark ? Colors.grey[400] : Colors.grey[500],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Improve system performance, ensure system security',
          style: TextStyle(
            fontSize: 14,
            fontStyle: FontStyle.italic,
            color: isDark ? Colors.grey[400] : Colors.grey[500],
          ),
        ),
      ],
    );
  }

  Widget _buildLinks(bool isDark) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildLinkButton('Privacy Policy', isDark, _showPrivacyPolicy),
            const SizedBox(width: 24),
            _buildLinkButton('Terms of Service', isDark, _showTermsOfService),
            const SizedBox(width: 24),
            _buildLinkButton('Feedback', isDark, _showFeedback),
          ],
        ),
      ],
    );
  }

  Widget _buildLinkButton(String text, bool isDark, VoidCallback onPressed) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          color: isDark ? Colors.blue[400] : Colors.blue[600],
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  void _showPrivacyPolicy() {
    _showCustomDialog('Privacy Policy', [
      _buildDialogSection('SysMaster-Pro values your privacy',
          fontWeight: FontWeight.bold),
      const SizedBox(height: 20),
      _buildDialogSection('1. Data We Collect'),
      const SizedBox(height: 12),
      _buildDialogBullet('System usage data (e.g., username)'),
      _buildDialogBullet('Performance monitoring data (local storage only)'),
      const SizedBox(height: 20),
      _buildDialogSection('2. Data Protection'),
      const SizedBox(height: 12),
      _buildDialogBullet('All data processed locally only'),
      _buildDialogBullet('No personal information uploaded'),
      _buildDialogBullet('No sensitive data collected'),
    ]);
  }

  void _showTermsOfService() {
    _showCustomDialog('Terms of Service', [
      _buildDialogSection('Terms of Service', fontWeight: FontWeight.bold),
      const SizedBox(height: 20),
      _buildDialogSection('1. License'),
      const SizedBox(height: 12),
      _buildDialogBullet('This app is for personal non-commercial use only'),
      _buildDialogBullet('Reverse engineering or modification prohibited'),
      const SizedBox(height: 20),
      _buildDialogSection('2. Disclaimer'),
      const SizedBox(height: 12),
      _buildDialogBullet('This app is provided "as is"'),
      _buildDialogBullet('Use at your own risk'),
    ]);
  }

  void _showFeedback() {
    _showCustomDialog('Feedback', [
      const Text('Thank you for your feedback. Contact us:', style: TextStyle(fontSize: 15)),
      const SizedBox(height: 20),
      _buildFeedbackListTile(
        Icons.email,
        'Email',
        'support@sysmaster-pro.com',
      ),
      _buildFeedbackListTile(
        Icons.language,
        'Website',
        'www.sysmaster-pro.com',
      ),
      _buildFeedbackListTile(
        Icons.code,
        'GitHub',
        'github.com/sysmaster-pro',
      ),
    ]);
  }

  void _showCustomDialog(String title, List<Widget> children) {
    showDialog(
      context: context,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          title: Text(title),
          backgroundColor: isDark ? Colors.grey[800] : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: children,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDialogSection(String text,
      {FontWeight fontWeight = FontWeight.normal}) {
    return Text(
      text,
      style: TextStyle(fontWeight: fontWeight, fontSize: 15),
    );
  }

  Widget _buildDialogBullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('  ', style: TextStyle(fontSize: 15)),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackListTile(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Semantics(
        identifier: 'feedback_leading_icon',
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Theme.of(context).primaryColor),
        ),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      onTap: () {
        SysToast.show(context, '$title feature coming soon...',
            type: SysToastType.info);
      },
    );
  }
}
