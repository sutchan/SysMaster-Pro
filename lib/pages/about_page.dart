// 文件名: about_page.dart
// 版本: 1.0.12
// 更新日期: 2025-12-29 10:00
// 作者: Trae AI Assistant
// 描述: SysMaster-Pro 关于页面
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import '../../providers/settings_provider.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({Key? key}) : super(key: key);

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> with SingleTickerProviderStateMixin {
  final String _appVersion = '1.0.0';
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
      appBar: AppBar(
        title: const Text('关于'),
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
                    _buildFeatureCards(isDark),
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
          ],
        ),
      ),
    );
  }

  Widget _buildAppName(bool isDark) {
    return SizedBox(
      width: 200,
      child: DefaultTextStyle(
        style: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: isDark ? Colors.white : Colors.black87,
        ),
        child: AnimatedTextKit(
          animatedTexts: [
            TypewriterAnimatedText('SysMaster-Pro',
                speed: const Duration(milliseconds: 200)),
          ],
          totalRepeatCount: 1,
        ),
      ),
    );
  }

  Widget _buildVersionInfo(bool isDark) {
    return Column(
      children: [
        Container(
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
            '版本 $_appVersion',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.blue[400] : Colors.blue[600],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '构建日期: $_buildDate',
          style: TextStyle(
            fontSize: 13,
            color: isDark ? Colors.grey[400] : Colors.grey[500],
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureCards(bool isDark) {
    final features = [
      {'icon': Icons.speed, 'title': '性能监控', 'desc': '实时监控系统资源', 'color': Colors.blue[500]!},
      {'icon': Icons.memory, 'title': '内存优化', 'desc': '清理内存提升速度', 'color': Colors.green[500]!},
      {'icon': Icons.storage, 'title': '磁盘管理', 'desc': '管理磁盘空间', 'color': Colors.orange[500]!},
      {'icon': Icons.auto_fix_high, 'title': '系统优化', 'desc': '优化系统设置', 'color': Colors.purple[500]!},
      {'icon': Icons.network_check, 'title': '网络监控', 'desc': '监控网络状态', 'color': Colors.teal[500]!},
      {'icon': Icons.security, 'title': '安全防护', 'desc': '保护系统安全', 'color': Colors.red[500]!},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.1,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: features.length,
      itemBuilder: (context, index) {
        final feature = features[index];
        return _buildFeatureCard(feature, isDark);
      },
    );
  }

  Widget _buildFeatureCard(Map<String, dynamic> feature, bool isDark) {
    return InkWell(
      onTap: () {
        // 添加点击效果
        final color = feature['color'] as Color;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${feature['title']} 功能开发中...'),
            backgroundColor: color,
            duration: const Duration(seconds: 1),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Card(
        elevation: isDark ? 2 : 4,
        color: isDark ? Colors.grey[800] : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isDark ? Colors.grey[700]! : Colors.grey[200]!,
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: (feature['color'] as Color).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  feature['icon'] as IconData,
                  size: 32,
                  color: feature['color'] as Color,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                feature['title'] as String,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                feature['desc'] as String,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.grey[400] : Colors.grey[500],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCopyright(bool isDark) {
    return Column(
      children: [
        Text(
          '© 2025 SysMaster-Pro',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.grey[300] : Colors.grey[600],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '基于 Flutter 技术构建',
          style: TextStyle(
            fontSize: 13,
            color: isDark ? Colors.grey[400] : Colors.grey[500],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '提升系统性能，保护系统安全',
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
            _buildLinkButton('隐私政策', isDark, _showPrivacyPolicy),
            const SizedBox(width: 24),
            _buildLinkButton('服务条款', isDark, _showTermsOfService),
            const SizedBox(width: 24),
            _buildLinkButton('反馈', isDark, _showFeedback),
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
    _showCustomDialog('隐私政策', [
      _buildDialogSection('SysMaster-Pro 重视您的隐私保护', fontWeight: FontWeight.bold),
      const SizedBox(height: 20),
      _buildDialogSection('1. 我们收集的信息'),
      const SizedBox(height: 12),
      _buildDialogBullet('应用使用统计数据（匿名）'),
      _buildDialogBullet('性能监控数据（本地存储）'),
      const SizedBox(height: 20),
      _buildDialogSection('2. 数据保护'),
      const SizedBox(height: 12),
      _buildDialogBullet('所有数据仅在本地处理'),
      _buildDialogBullet('不会上传您的个人信息'),
      _buildDialogBullet('不会收集敏感数据'),
    ]);
  }

  void _showTermsOfService() {
    _showCustomDialog('服务条款', [
      _buildDialogSection('使用服务条款', fontWeight: FontWeight.bold),
      const SizedBox(height: 20),
      _buildDialogSection('1. 使用许可'),
      const SizedBox(height: 12),
      _buildDialogBullet('本应用仅限个人非商业使用'),
      _buildDialogBullet('禁止反向工程或修改'),
      const SizedBox(height: 20),
      _buildDialogSection('2. 免责声明'),
      const SizedBox(height: 12),
      _buildDialogBullet('本应用按"现状"提供'),
      _buildDialogBullet('使用风险由用户自行承担'),
    ]);
  }

  void _showFeedback() {
    _showCustomDialog('反馈', [
      const Text('感谢您的反馈！您可以通过以下方式联系我们：',
          style: TextStyle(fontSize: 15)),
      const SizedBox(height: 20),
      _buildFeedbackListTile(
        Icons.email,
        '电子邮件',
        'support@sysmaster-pro.com',
      ),
      _buildFeedbackListTile(
        Icons.language,
        '官方网站',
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
              child: const Text('关闭'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDialogSection(String text, {FontWeight fontWeight = FontWeight.normal}) {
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
          const Text('• ', style: TextStyle(fontSize: 15)),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackListTile(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: Theme.of(context).primaryColor),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      onTap: () {
        // 这里可以添加链接跳转逻辑
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${title} 功能开发中...'),
            duration: const Duration(seconds: 1),
          ),
        );
      },
    );
  }
}
