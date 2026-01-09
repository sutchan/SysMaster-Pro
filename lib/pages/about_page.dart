// 鏂囦欢鍚? about_page.dart
// 鐗堟湰: 1.0.13
// 鏇存柊鏃ユ湡: 2025-12-29 10:30
// 浣滆€? Trae AI Assistant
// 鎻忚堪: SysMaster-Pro 鍏充簬椤甸潰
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
        title: const Text('鍏充簬'),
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
            '鐗堟湰 $_appVersion',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.blue[400] : Colors.blue[600],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '鏋勫缓鏃ユ湡: $_buildDate',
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
          '漏 2025 SysMaster-Pro',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.grey[300] : Colors.grey[600],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '鍩轰簬 Flutter 鎶€鏈瀯寤?,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? Colors.grey[400] : Colors.grey[500],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '鎻愬崌绯荤粺鎬ц兘锛屼繚鎶ょ郴缁熷畨鍏?,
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
            _buildLinkButton('闅愮鏀跨瓥', isDark, _showPrivacyPolicy),
            const SizedBox(width: 24),
            _buildLinkButton('鏈嶅姟鏉℃', isDark, _showTermsOfService),
            const SizedBox(width: 24),
            _buildLinkButton('鍙嶉', isDark, _showFeedback),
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
    _showCustomDialog('闅愮鏀跨瓥', [
      _buildDialogSection('SysMaster-Pro 閲嶈鎮ㄧ殑闅愮淇濇姢', fontWeight: FontWeight.bold),
      const SizedBox(height: 20),
      _buildDialogSection('1. 鎴戜滑鏀堕泦鐨勪俊鎭?),
      const SizedBox(height: 12),
      _buildDialogBullet('搴旂敤浣跨敤缁熻鏁版嵁锛堝尶鍚嶏級'),
      _buildDialogBullet('鎬ц兘鐩戞帶鏁版嵁锛堟湰鍦板瓨鍌級'),
      const SizedBox(height: 20),
      _buildDialogSection('2. 鏁版嵁淇濇姢'),
      const SizedBox(height: 12),
      _buildDialogBullet('鎵€鏈夋暟鎹粎鍦ㄦ湰鍦板鐞?),
      _buildDialogBullet('涓嶄細涓婁紶鎮ㄧ殑涓汉淇℃伅'),
      _buildDialogBullet('涓嶄細鏀堕泦鏁忔劅鏁版嵁'),
    ]);
  }

  void _showTermsOfService() {
    _showCustomDialog('鏈嶅姟鏉℃', [
      _buildDialogSection('浣跨敤鏈嶅姟鏉℃', fontWeight: FontWeight.bold),
      const SizedBox(height: 20),
      _buildDialogSection('1. 浣跨敤璁稿彲'),
      const SizedBox(height: 12),
      _buildDialogBullet('鏈簲鐢ㄤ粎闄愪釜浜洪潪鍟嗕笟浣跨敤'),
      _buildDialogBullet('绂佹鍙嶅悜宸ョ▼鎴栦慨鏀?),
      const SizedBox(height: 20),
      _buildDialogSection('2. 鍏嶈矗澹版槑'),
      const SizedBox(height: 12),
      _buildDialogBullet('鏈簲鐢ㄦ寜"鐜扮姸"鎻愪緵'),
      _buildDialogBullet('浣跨敤椋庨櫓鐢辩敤鎴疯嚜琛屾壙鎷?),
    ]);
  }

  void _showFeedback() {
    _showCustomDialog('鍙嶉', [
      const Text('鎰熻阿鎮ㄧ殑鍙嶉锛佹偍鍙互閫氳繃浠ヤ笅鏂瑰紡鑱旂郴鎴戜滑锛?,
          style: TextStyle(fontSize: 15)),
      const SizedBox(height: 20),
      _buildFeedbackListTile(
        Icons.email,
        '鐢靛瓙閭欢',
        'support@sysmaster-pro.com',
      ),
      _buildFeedbackListTile(
        Icons.language,
        '瀹樻柟缃戠珯',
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
              child: const Text('鍏抽棴'),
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
          const Text('鈥?', style: TextStyle(fontSize: 15)),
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
        // 杩欓噷鍙互娣诲姞閾炬帴璺宠浆閫昏緫
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${title} 鍔熻兘寮€鍙戜腑...'),
            duration: const Duration(seconds: 1),
          ),
        );
      },
    );
  }
}

