// 文件�?about_page.dart
// 版本: 1.0.8
// 更新日期: 2025-12-01
// 作�? Sut
// 描述: SysMaster-Pro 模块
import 'package:flutter/material.dart';
// 鍏充簬页�?
class AboutPage extends StatelessWidget {
  const AboutPage({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('鍏充�?),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 应用鍥炬�?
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
              // 应用鍚嶇鍜岀増鏈
              const Text(
                'SysMaster-Pro',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                '版本: 1.0.8',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 20),
              // 应用描述
              Text(
                'SysMaster-Pro 鏄竴娆句笓涓氱殑 Windows 系统优化宸叿锛屾彁渚涘叏闈殑系统绠悊鍜屼紭鍖栧姛鑳姐,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 20),
              // 作者呬俊鎭
              Text(
                '作�? Sut',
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
                '�?2025 SysMaster-Pro. 淇濈暀鎵鏈夋潈�?,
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
