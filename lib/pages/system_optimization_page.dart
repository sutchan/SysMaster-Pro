// : system_optimization_page.dart
// : 1.0.8
// : 2025-12-01
// : Sut
// : 系统优化页面，用于提供系统优化功能

import 'package:flutter/material.dart';

/// 系统优化页面，用于提供系统优化功能
class SystemOptimizationPage extends StatelessWidget {
  const SystemOptimizationPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('系统优化'),
        backgroundColor: const Color(0xFF1E1E2E),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        color: const Color(0xFF1A1A2E),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 优化评分卡片
              _buildOptimizationScoreCard(),
              const SizedBox(height: 24),
              // 优化选项列表
              const Text(
                '优化选项',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildOptimizationOptions(),
              const SizedBox(height: 24),
              // 优化按钮
              Center(
                child: SizedBox(
                  width: 200,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      _showOptimizationDialog(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C63FF),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      '开始优化',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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

  /// 构建优化评分卡片
  Widget _buildOptimizationScoreCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2A2A3E), width: 1),
      ),
      child: Column(
        children: [
          const Text(
            '系统优化评分',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          // 评分圆环
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 120,
                height: 120,
                child: CircularProgressIndicator(
                  value: 0.75,
                  strokeWidth: 12,
                  backgroundColor: const Color(0xFF2A2A3E),
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
                ),
              ),
              const Text(
                '75',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            '您的系统还有优化空间',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  /// 构建优化选项列表
  Widget _buildOptimizationOptions() {
    final optimizationOptions = [
      {
        'title': '启动项优化',
        'description': '禁用不必要的启动项，加快系统启动速度',
        'icon': Icons.timer,
        'enabled': true,
      },
      {
        'title': '服务优化',
        'description': '调整系统服务，释放系统资源',
        'icon': Icons.settings,
        'enabled': true,
      },
      {
        'title': '网络优化',
        'description': '优化网络设置，提升网络性能',
        'icon': Icons.network_check,
        'enabled': true,
      },
      {
        'title': '磁盘优化',
        'description': '清理磁盘碎片，提升磁盘读写速度',
        'icon': Icons.storage,
        'enabled': true,
      },
      {
        'title': '系统设置优化',
        'description': '调整系统设置，提升系统性能',
        'icon': Icons.settings_applications,
        'enabled': true,
      },
    ];

    return Column(
      children: optimizationOptions.map((option) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E2E),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFF2A2A3E), width: 1),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A3E),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  option['icon'] as IconData,
                  color: const Color(0xFF6C63FF),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option['title'] as String,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      option['description'] as String,
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: option['enabled'] as bool,
                onChanged: (value) {
                  // 这里可以添加状态管理逻辑
                },
                activeColor: const Color(0xFF6C63FF),
                inactiveTrackColor: const Color(0xFF2A2A3E),
                inactiveThumbColor: const Color(0xFFA0A0B0),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  /// 显示优化对话框
  void _showOptimizationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: const Text(
          '开始优化',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          '系统将开始执行优化操作，这可能需要几分钟时间。优化过程中请勿关闭应用。',
          style: TextStyle(color: Colors.white54),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showOptimizationProgressDialog(context);
            },
            child: const Text('开始', style: TextStyle(color: const Color(0xFF6C63FF))),
          ),
        ],
      ),
    );
  }

  /// 显示优化进度对话框
  void _showOptimizationProgressDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: const Text(
          '优化中...',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            const Text(
              '正在优化系统，请稍候...',
              style: TextStyle(color: Colors.white54),
            ),
            const SizedBox(height: 8),
            const LinearProgressIndicator(
              backgroundColor: Color(0xFF2A2A3E),
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
            ),
          ],
        ),
      ),
    );

    // 模拟优化过程
    Future.delayed(const Duration(seconds: 3), () {
      Navigator.pop(context);
      _showOptimizationResultDialog(context);
    });
  }

  /// 显示优化结果对话框
  void _showOptimizationResultDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: const Text(
          '优化完成',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          '系统优化已完成，您的系统性能已得到提升。',
          style: TextStyle(color: Colors.white54),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('确定', style: TextStyle(color: const Color(0xFF6C63FF))),
          ),
        ],
      ),
    );
  }
}

