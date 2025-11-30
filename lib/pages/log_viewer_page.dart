// 文件名: log_viewer_page.dart
// 版本: 1.0.7
// 更新日期: 2025-11-30
// 作者: Sut
// 描述: 日志查看页面，用于查看应用日志

import 'package:flutter/material.dart';

/// 日志查看页面
class LogViewerPage extends StatelessWidget {
  const LogViewerPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('日志查看'),
      ),
      body: const Center(
        child: Text('日志查看页面'),
      ),
    );
  }
}
