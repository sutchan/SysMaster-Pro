// 文件名: dashboard_page.dart
// 版本: 1.0.10
// 更新日期: 2025-12-17
// 作者: Sut
// 描述: SysMaster-Pro 仪表板页面
import 'package:flutter/material.dart';

// 简化的仪表板页面
class DashboardPage extends StatelessWidget {
  const DashboardPage({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'SysMaster-Pro 仪表板',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );
  }
}
