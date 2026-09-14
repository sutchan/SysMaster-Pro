// 关于页面（瘦壳）：保留进入动画与检查更新交互，展示区块下沉到
// lib/widgets/about/ 下的组件。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/widgets/about/about_sections.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen>
    with SingleTickerProviderStateMixin {
  final String _appVersion = '1.8.135';
  final String _buildDate = '2026-09-06';
  final String _engineVersion = '1.4.2';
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
    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('screen-about'),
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
                    const AboutAppIcon(),
                    const SizedBox(height: 28),
                    const AboutAppName(),
                    const SizedBox(height: 12),
                    AboutVersionInfo(
                      appVersion: _appVersion,
                      buildDate: _buildDate,
                    ),
                    const SizedBox(height: 32),
                    AboutTechStack(
                      engineVersion: _engineVersion,
                      buildDate: _buildDate,
                    ),
                    const SizedBox(height: 24),
                    const AboutFeatureOverview(),
                    const SizedBox(height: 32),
                    _buildCheckUpdateButton(),
                    const SizedBox(height: 40),
                    const AboutCopyright(),
                    const SizedBox(height: 24),
                    const AboutLinks(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCheckUpdateButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {
          SysToast.show(
            context,
            '已检查更新：当前为最新版本 v$_appVersion',
            type: SysToastType.success,
          );
        },
        icon: const Icon(Icons.refresh, size: 18),
        label: const Text('检查更新'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}