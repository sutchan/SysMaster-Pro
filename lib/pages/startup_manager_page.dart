// 文件名: startup_manager_page.dart
// 版本: 1.0.7
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 启动管理页面，用于管理系统启动项

import 'package:flutter/material.dart';

/// 启动管理页面
class StartupManagerPage extends StatelessWidget {
  const StartupManagerPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('启动管理'),
      ),
      body: const Center(
        child: Text('启动管理页面'),
      ),
    );
  }
}
