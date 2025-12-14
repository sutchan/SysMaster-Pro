/ 文件鍚? about_page.dart
// 版本: 1.0.8
// 更新日期: 2025-12-01
// 作者? Sut
// 描述: SysMaster-Pro 模块
import 'package:flutter/material.dart';
// 鍏充簬页面
class AboutPage extends StatelessWidget {
  const AboutPage({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('鍏充簬'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 搴旂敤鍥炬爣
              const CircleAvatar(
                radius: 60,
                backgroundColor: Colors.blue,
                child: Icon(
                  Icons.dashboard,
                  size: 80,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              // 搴旂敤鍚嶇О鍜岀増鏈?
              const Text(
                'SysMaster-Pro',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '版本 1.0.8',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 20),
              // 搴旂敤描述
              Text(
                'SysMaster-Pro 鏄竴娆句笓涓氱殑 Windows 系统优化宸ュ叿锛屾彁渚涘叏闈㈢殑系统绠＄悊鍜屼紭鍖栧姛鑳姐€?,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 20),
              // 作者呬俊鎭?
              Text(
                '作者? Sut',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'GitHub: https://github.com/sutchan',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.blue,
                  decoration: TextDecoration.underline,
                ),
              ),
              const SizedBox(height: 20),
              // 版权信息
              Text(
                '漏 2025 SysMaster-Pro. 淇濈暀鎵€鏈夋潈鍒?',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
