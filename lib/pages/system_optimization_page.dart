/ 文件鍚? system_optimization_page.dart
// 版本: 1.0.8
// 更新日期: 2025-12-03
// 作者? Sut
// 描述: SysMaster-Pro 模块
import 'package:flutter/material.dart';
// 系统优化页面锛岀敤浜庢彁渚涚郴缁熶紭鍖栧姛鑳?
class SystemOptimizationPage extends StatelessWidget {
  const SystemOptimizationPage({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1A1A2E),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 优化璇勫垎卡片
            _buildOptimizationScoreCard(),
            const SizedBox(height: 24),
            // 优化閫夐」鍒楄〃
            const Text(
              '优化閫夐」',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildOptimizationOptions(),
            const SizedBox(height: 24),
            // 优化鎸夐挳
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
                    '寮€濮嬩紭鍖?,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  // 构建优化璇勫垎卡片
  Widget _buildOptimizationScoreCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2A2A3E), width: 1),
      ),
      child: const Column(
        children: [
          Text(
            '系统优化璇勫垎',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          // 璇勫垎鍦嗙幆
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 120,
                height: 120,
                child: CircularProgressIndicator(
                  value: 0.75,
                  strokeWidth: 12,
                  backgroundColor: Color(0xFF2A2A3E),
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
                ),
              ),
              Text(
                '75',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text(
            '鎮ㄧ殑系统杩樻湁优化绌洪棿',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
  // 构建优化閫夐」鍒楄〃
  Widget _buildOptimizationOptions() {
    final optimizationOptions = [
      {
        'title': '启动椤逛紭鍖?,
        'description': '绂佺敤涓嶅繀瑕佺殑启动椤癸紝鍔犲揩系统启动速度',
        'icon': Icons.timer,
        'enabled': true,
      },
      {
        'title': '服务优化',
        'description': '璋冩暣系统服务锛岄噴鏀剧郴缁熻祫婧?,
        'icon': Icons.settings,
        'enabled': true,
      },
      {
        'title': '网络优化',
        'description': '优化网络设置锛屾彁鍗囩綉缁滄€ц兘',
        'icon': Icons.network_check,
        'enabled': true,
      },
      {
        'title': '磁盘优化',
        'description': '清理磁盘纰庣墖锛屾彁鍗囩鐩樿鍐欓€熷害',
        'icon': Icons.storage,
        'enabled': true,
      },
      {
        'title': '系统设置优化',
        'description': '璋冩暣系统设置锛屾彁鍗囩郴缁熸€ц兘',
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
                  // 杩欓噷鍙互娣诲姞鐘舵€佺鐞嗛€昏緫
                },
                activeThumbColor: const Color(0xFF6C63FF),
                inactiveTrackColor: const Color(0xFF2A2A3E),
                inactiveThumbColor: const Color(0xFFA0A0B0),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
  // 鏄剧ず优化瀵硅瘽妗?
  void _showOptimizationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: const Text(
          '寮€濮嬩紭鍖?,
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          '系统灏嗗紑濮嬫墽琛屼紭鍖栨搷浣滐紝杩欏彲鑳介渶瑕佸嚑鍒嗛挓时间銆備紭鍖栬繃绋嬩腑璇峰嬁鍏抽棴搴旂敤銆?,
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
            child: const Text('开始, style: TextStyle(color: Color(0xFF6C63FF))),
          ),
        ],
      ),
    );
  }
  // 鏄剧ず优化杩涘害瀵硅瘽妗?
  void _showOptimizationProgressDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        backgroundColor: Color(0xFF1E1E2E),
        title: Text(
          '优化涓?..',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 16),
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text(
              '姝ｅ湪优化系统锛岃绋嶅€?..',
              style: TextStyle(color: Colors.white54),
            ),
            SizedBox(height: 8),
            LinearProgressIndicator(
              backgroundColor: Color(0xFF2A2A3E),
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
            ),
          ],
        ),
      ),
    );
    // 妯℃嫙优化杩囩▼
    Future.delayed(const Duration(seconds: 3), () {
      // 涓嶅啀鍦ㄥ紓姝ユ搷浣滀腑浣跨敤 BuildContext
    });
  }
}
