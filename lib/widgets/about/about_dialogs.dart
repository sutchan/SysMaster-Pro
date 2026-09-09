// 关于页的隐私/服务条款/反馈对话框（纯展示，通过 context 调用）。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

/// 隐私政策对话框。
void showPrivacyPolicyDialog(BuildContext context) {
  showCustomAboutDialog(context, 'Privacy Policy', [
    _dialogSection('SysMaster-Pro values your privacy', fontWeight: FontWeight.bold),
    const SizedBox(height: 20),
    _dialogSection('1. Data We Collect'),
    const SizedBox(height: 12),
    _dialogBullet('System usage data (e.g., username)'),
    _dialogBullet('Performance monitoring data (local storage only)'),
    const SizedBox(height: 20),
    _dialogSection('2. Data Protection'),
    const SizedBox(height: 12),
    _dialogBullet('All data processed locally only'),
    _dialogBullet('No personal information uploaded'),
    _dialogBullet('No sensitive data collected'),
  ]);
}

/// 服务条款对话框。
void showTermsOfServiceDialog(BuildContext context) {
  showCustomAboutDialog(context, 'Terms of Service', [
    _dialogSection('Terms of Service', fontWeight: FontWeight.bold),
    const SizedBox(height: 20),
    _dialogSection('1. License'),
    const SizedBox(height: 12),
    _dialogBullet('This app is for personal non-commercial use only'),
    _dialogBullet('Reverse engineering or modification prohibited'),
    const SizedBox(height: 20),
    _dialogSection('2. Disclaimer'),
    const SizedBox(height: 12),
    _dialogBullet('This app is provided "as is"'),
    _dialogBullet('Use at your own risk'),
  ]);
}

/// 反馈对话框。
void showFeedbackDialog(BuildContext context) {
  showCustomAboutDialog(context, 'Feedback', [
    const Text(
      'Thank you for your feedback. Contact us:',
      style: TextStyle(fontSize: 15),
    ),
    const SizedBox(height: 20),
    _feedbackListTile(context, Icons.email, 'Email', 'support@sysmaster-pro.com'),
    _feedbackListTile(context, Icons.language, 'Website', 'www.sysmaster-pro.com'),
    _feedbackListTile(context, Icons.code, 'GitHub', 'github.com/sysmaster-pro'),
  ]);
}

/// 通用关于对话框壳。
void showCustomAboutDialog(BuildContext context, String title, List<Widget> children) {
  showDialog<void>(
    context: context,
    builder: (context) {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      return AlertDialog(
        title: Text(title),
        backgroundColor: isDark ? Colors.grey[800] : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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

Widget _dialogSection(
  String text, {
  FontWeight fontWeight = FontWeight.normal,
}) {
  return Text(text, style: TextStyle(fontWeight: fontWeight, fontSize: 15));
}

Widget _dialogBullet(String text) {
  return Padding(
    padding: const EdgeInsets.only(left: 8, bottom: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('  ', style: TextStyle(fontSize: 15)),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
      ],
    ),
  );
}

Widget _feedbackListTile(BuildContext context, IconData icon, String title, String subtitle) {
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
      SysToast.show(
        context,
        '$title feature coming soon...',
        type: SysToastType.info,
      );
    },
  );
}