// 鏂囦欢 memory_optimizer_screen.dart
// 鐗堟湰: 1.0.12
// 鏇存柊鏃ユ湡: 2026-01-01 12:30
// 浣滆€? Sut
// 鎻忚堪: 鍐呭瓨浼樺寲灞忓箷缁勪欢锛岀敤浜庢樉绀哄唴瀛樹娇鐢ㄧ姸鎬佸拰鎻愪緵浼樺寲鍔熻兘

import 'package:flutter/material.dart';
import '../modules/memory_cleaner.dart';

/// 鍐呭瓨浼樺寲灞忓箷
class MemoryOptimizerScreen extends StatefulWidget {
  const MemoryOptimizerScreen({Key? key}) : super(key: key);

  @override
  MemoryOptimizerScreenState createState() => MemoryOptimizerScreenState();
}

class MemoryOptimizerScreenState extends State<MemoryOptimizerScreen> {
  /// 鍐呭瓨娓呯悊鏈嶅姟瀹炰緥
  final MemoryCleanupService _memoryCleanupService = MemoryCleanupService();

  /// 鍐呭瓨鐩戞帶鏈嶅姟瀹炰緥
  final MemoryMonitorService _memoryMonitorService = MemoryMonitorService();

  /// 褰撳墠鍐呭瓨浣跨敤鐘舵€?  MemoryUsage? _currentMemoryUsage;

  /// 鏄惁姝ｅ湪娓呯悊鍐呭瓨
  bool _isCleaning = false;

  /// 娓呯悊缁撴灉
  MemoryCleanupResult? _cleanupResult;

  /// 浼樺寲缁撴灉
  MemoryOptimizationResult? _optimizationResult;

  @override
  void initState() {
    super.initState();
    _loadMemoryUsage();
    // 寮€濮嬬洃鍚唴瀛樹娇鐢ㄧ姸鎬佸彉鍖?    _memoryMonitorService.startMonitoring(interval: 5000);
    _memoryMonitorService.memoryUsageStream.listen((usage) {
      setState(() {
        _currentMemoryUsage = usage;
      });
    });
  }

  @override
  void dispose() {
    _memoryMonitorService.stopMonitoring();
    _memoryMonitorService.dispose();
    super.dispose();
  }

  /// 鍔犺浇鍐呭瓨浣跨敤鐘舵€?  Future<void> _loadMemoryUsage() async {
    try {
      final usage = await _memoryMonitorService.getMemoryUsage();
      setState(() {
        _currentMemoryUsage = usage;
      });
    } catch (e) {
      print('鍔犺浇鍐呭瓨浣跨敤鐘舵€佸け璐? $e');
    }
  }

  /// 鎵ц鍐呭瓨娓呯悊
  Future<void> _cleanupMemory(CleanupLevel level) async {
    setState(() {
      _isCleaning = true;
      _cleanupResult = null;
    });

    try {
      final result = await _memoryCleanupService.cleanupMemory(level);
      setState(() {
        _cleanupResult = result;
      });
    } catch (e) {
      print('娓呯悊鍐呭瓨澶辫触: $e');
    } finally {
      setState(() {
        _isCleaning = false;
      });
    }
  }

  /// 浼樺寲鍐呭瓨鍒嗛厤
  Future<void> _optimizeMemoryAllocation() async {
    try {
      final result = await _memoryCleanupService.optimizeMemoryAllocation();
      setState(() {
        _optimizationResult = result;
      });
    } catch (e) {
      print('浼樺寲鍐呭瓨鍒嗛厤澶辫触: $e');
      setState(() {
        _optimizationResult = MemoryOptimizationResult(
          success: false,
          optimizationType: 'memory',
          message: '浼樺寲鍐呭瓨鍒嗛厤澶辫触: $e',
          changesMade: [],
          startTime: DateTime.now(),
          endTime: DateTime.now(),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1E1E1E),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 鏍囬
            const Text(
              '鍐呭瓨浼樺寲',
              style: TextStyle(
                fontSize: 20.0,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16.0),

            // 鍐呭瓨浣跨敤鐘舵€佸崱鐗?            _buildDetailCard(
              title: '鍐呭瓨浣跨敤鐘舵€?,
              child: _currentMemoryUsage != null
                  ? Column(
                      children: [
                        // 鍐呭瓨浣跨敤杩涘害鏉?                        _buildMemoryProgressBar(),
                        const SizedBox(height: 16.0),
                        // 鍐呭瓨浣跨敤璇︽儏
                        _buildMemoryDetails(),
                      ],
                    )
                  : const Center(
                      child: CircularProgressIndicator(),
                    ),
            ),
            const SizedBox(height: 16.0),

            // 鍐呭瓨娓呯悊鍗＄墖
            _buildDetailCard(
              title: '鍐呭瓨娓呯悊',
              child: Column(
                children: [
                  // 娓呯悊绾у埆閫夋嫨
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildCleanupButton(
                        level: CleanupLevel.light,
                        title: '蹇€熸竻鐞?,
                        icon: Icons.cleaning_services,
                        color: Colors.blue,
                      ),
                      const SizedBox(width: 16.0),
                      _buildCleanupButton(
                        level: CleanupLevel.medium,
                        title: '鏍囧噯娓呯悊',
                        icon: Icons.cleaning_services,
                        color: Colors.green,
                      ),
                      const SizedBox(width: 16.0),
                      _buildCleanupButton(
                        level: CleanupLevel.deep,
                        title: '娣卞害娓呯悊',
                        icon: Icons.cleaning_services,
                        color: Colors.orange,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16.0),
                  // 娓呯悊缁撴灉
                  if (_cleanupResult != null) _buildCleanupResult(),
                ],
              ),
            ),
            const SizedBox(height: 16.0),

            // 鍐呭瓨浼樺寲鍗＄墖
            _buildDetailCard(
              title: '鍐呭瓨浼樺寲',
              child: Column(
                children: [
                  // 鍐呭瓨浼樺寲鎸夐挳
                  ElevatedButton.icon(
                    onPressed: _optimizeMemoryAllocation,
                    icon: const Icon(Icons.memory),
                    label: const Text('浼樺寲鍐呭瓨鍒嗛厤'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 16),
                      textStyle: const TextStyle(fontSize: 16),
                      backgroundColor: const Color(0xFF4A90E2),
                      foregroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16.0),
                  // 浼樺寲缁撴灉
                  if (_optimizationResult != null) _buildOptimizationResult(),
                ],
              ),
            ),
            const SizedBox(height: 16.0),

            // 浼樺寲寤鸿鍗＄墖
            _buildDetailCard(
              title: '浼樺寲寤鸿',
              child: _buildOptimizationSuggestions(),
            ),
          ],
        ),
      ),
    );
  }

  /// 鏋勫缓鍐呭瓨浣跨敤杩涘害鏉?  Widget _buildMemoryProgressBar() {
    final usagePercent = _currentMemoryUsage!.memoryUsagePercent;
    final isHighUsage = usagePercent > 80;
    final isMediumUsage = usagePercent > 50 && usagePercent <= 80;

    return Column(
      children: [
        Text(
          '鐗╃悊鍐呭瓨浣跨敤鐜? ${usagePercent.toStringAsFixed(1)}%',
          style: const TextStyle(
            fontSize: 18.0,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 12.0),
        LinearProgressIndicator(
          value: usagePercent / 100,
          backgroundColor: const Color(0xFF333333),
          valueColor: AlwaysStoppedAnimation<Color>(
            isHighUsage
                ? Colors.red
                : isMediumUsage
                    ? Colors.orange
                    : Colors.green,
          ),
          minHeight: 12.0,
          borderRadius: BorderRadius.circular(6.0),
        ),
        const SizedBox(height: 8.0),
        Text(
          '铏氭嫙鍐呭瓨浣跨敤鐜? ${_currentMemoryUsage!.swapUsagePercent.toStringAsFixed(1)}%',
          style: const TextStyle(
            fontSize: 14.0,
            color: Color(0xFFB0B0B0),
          ),
        ),
      ],
    );
  }

  /// 鏍煎紡鍖栧唴瀛樺ぇ灏?  String _formatSize(int bytes) {
    if (bytes == 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    int i = (bytes.toString().length - 1) ~/ 3;
    double size = bytes / (1 << (i * 10));
    return '${size.toStringAsFixed(1)} ${suffixes[i]}';
  }

  /// 鏋勫缓鍐呭瓨浣跨敤璇︽儏
  Widget _buildMemoryDetails() {
    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 2,
      crossAxisSpacing: 16.0,
      mainAxisSpacing: 16.0,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildInfoCard(
          title: '鎬荤墿鐞嗗唴瀛?,
          value: _formatSize(_currentMemoryUsage!.totalMemory),
          icon: Icons.memory,
          color: Colors.blue,
        ),
        _buildInfoCard(
          title: '鍙敤鐗╃悊鍐呭瓨',
          value: _formatSize(_currentMemoryUsage!.availableMemory),
          icon: Icons.storage,
          color: Colors.green,
        ),
        _buildInfoCard(
          title: '宸茬敤鐗╃悊鍐呭瓨',
          value: _formatSize(_currentMemoryUsage!.usedMemory),
          icon: Icons.memory,
          color: Colors.orange,
        ),
        _buildInfoCard(
          title: '鎬昏櫄鎷熷唴瀛?,
          value: _formatSize(_currentMemoryUsage!.swapTotal),
          icon: Icons.sd_storage,
          color: Colors.purple,
        ),
      ],
    );
  }

  /// 鏋勫缓淇℃伅鍗＄墖
  Widget _buildInfoCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: const Color(0xFF444444)),
      ),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 8.0),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14.0,
                  color: Color(0xFFB0B0B0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          Text(
            value,
            style: TextStyle(
              fontSize: 20.0,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// 鏋勫缓娓呯悊鎸夐挳
  Widget _buildCleanupButton({
    required CleanupLevel level,
    required String title,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: ElevatedButton.icon(
        onPressed: _isCleaning ? null : () => _cleanupMemory(level),
        icon: Icon(icon, color: Colors.white),
        label: Text(title, style: const TextStyle(color: Colors.white)),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 12),
          textStyle: const TextStyle(fontSize: 14),
        ),
      ),
    );
  }

  /// 鏋勫缓娓呯悊缁撴灉
  Widget _buildCleanupResult() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: _cleanupResult!.success
            ? Colors.green.withValues(alpha: 51)
            : Colors.red.withValues(alpha: 51),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: _cleanupResult!.success ? Colors.green : Colors.red,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _cleanupResult!.success ? '娓呯悊鎴愬姛' : '娓呯悊澶辫触',
            style: TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
              color: _cleanupResult!.success ? Colors.green : Colors.red,
            ),
          ),
          const SizedBox(height: 8.0),
          Text(
            '閲婃斁鍐呭瓨: ${_formatSize(_cleanupResult!.freedMemory)}',
            style: const TextStyle(fontSize: 14.0, color: Colors.white),
          ),
          Text(
            '娓呯悊鍓嶅彲鐢? ${_formatSize(_cleanupResult!.beforeCleanupAvailable)}',
            style: const TextStyle(fontSize: 14.0, color: Color(0xFFB0B0B0)),
          ),
          Text(
            '娓呯悊鍚庡彲鐢? ${_formatSize(_cleanupResult!.afterCleanupAvailable)}',
            style: const TextStyle(fontSize: 14.0, color: Color(0xFFB0B0B0)),
          ),
          Text(
            '鑰楁椂: ${_cleanupResult!.endTime.difference(_cleanupResult!.startTime).inSeconds} 绉?,
            style: const TextStyle(fontSize: 14.0, color: Color(0xFFB0B0B0)),
          ),
        ],
      ),
    );
  }

  /// 鏋勫缓浼樺寲缁撴灉
  Widget _buildOptimizationResult() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: _optimizationResult!.success
            ? Colors.green.withValues(alpha: 51)
            : Colors.red.withValues(alpha: 51),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: _optimizationResult!.success ? Colors.green : Colors.red,
          width: 1,
        ),
      ),
      child: Text(
        _optimizationResult!.message,
        style: TextStyle(
          fontSize: 14.0,
          color: _optimizationResult!.success ? Colors.green : Colors.red,
        ),
      ),
    );
  }

  /// 鏋勫缓浼樺寲寤鸿
  Widget _buildOptimizationSuggestions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSuggestionItem(
          title: '瀹氭湡娓呯悊鍐呭瓨',
          description: '寤鸿姣忓懆鎵ц涓€娆℃繁搴︽竻鐞嗭紝淇濇寔绯荤粺娴佺晠',
          icon: Icons.schedule,
        ),
        _buildSuggestionItem(
          title: '鍏抽棴涓嶅繀瑕佺殑绋嬪簭',
          description: '鍏抽棴涓嶄娇鐢ㄧ殑鍚庡彴绋嬪簭锛岄噴鏀惧唴瀛樿祫婧?,
          icon: Icons.close,
        ),
        _buildSuggestionItem(
          title: '浼樺寲鍚姩椤?,
          description: '鍑忓皯涓嶅繀瑕佺殑鍚姩绋嬪簭锛岄檷浣庡紑鏈哄唴瀛樺崰鐢?,
          icon: Icons.settings,
        ),
        _buildSuggestionItem(
          title: '鍗囩骇纭欢',
          description: '濡傛灉鍐呭瓨浣跨敤鐜囩粡甯歌秴杩?0%锛屽缓璁€冭檻鍗囩骇鍐呭瓨',
          icon: Icons.upgrade,
        ),
      ],
    );
  }

  /// 鏋勫缓寤鸿椤?  Widget _buildSuggestionItem({
    required String title,
    required String description,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF4A90E2)),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 13.0,
                    color: Color(0xFFB0B0B0),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 鏋勫缓璇︾粏淇℃伅鍗＄墖
  Widget _buildDetailCard({
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: const Color(0xFF444444)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16.0),
          child,
        ],
      ),
    );
  }
}

