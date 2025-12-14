/ 文件鍚? startup_manager_page.dart
// 版本: 1.0.8
// 更新日期: 2025-12-04
// 作者? Sut
// 描述: SysMaster-Pro 模块
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/startup_manager_provider.dart';
import '../models/startup_app.dart';
// 启动绠＄悊页面锛岀敤浜庣鐞嗙郴缁熷惎鍔ㄩ」
class StartupManagerPage extends StatefulWidget {
  const StartupManagerPage({Key? key}) : super(key: key);
  @override
  State<StartupManagerPage> createState() => _StartupManagerPageState();
}
class _StartupManagerPageState extends State<StartupManagerPage> {
  @override
  void initState() {
    super.initState();
    // 加载启动椤规暟鎹?
    Provider.of<StartupManagerProvider>(context, listen: false)
        .loadStartupApps();
  }
  @override
  Widget build(BuildContext context) {
    final startupProvider = Provider.of<StartupManagerProvider>(context);
    final startupApps = startupProvider.startupApps;
    final isLoading = startupProvider.isLoading;
    return Scaffold(
      appBar: AppBar(
        title: const Text('启动绠＄悊'),
        backgroundColor: const Color(0xFF1E1E2E),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        color: const Color(0xFF1A1A2E),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : startupApps.isEmpty
                ? const Center(
                    child: Text(
                      '鏈娴嬪埌启动椤?,
                      style: TextStyle(color: Colors.white54, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    itemCount: startupApps.length,
                    itemBuilder: (context, index) {
                      final app = startupApps[index];
                      return _buildStartupAppItem(app);
                    },
                  ),
      ),
    );
  }
  // 构建启动椤瑰垪琛ㄩ」
  Widget _buildStartupAppItem(StartupApp app) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF2A2A3E), width: 1),
      ),
      child: Row(
        children: [
          // 搴旂敤鍥炬爣鍗犱綅绗?
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A3E),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.apps, color: Colors.white54),
          ),
          const SizedBox(width: 16),
          // 搴旂敤信息
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  app.name.isNotEmpty
                      ? app.name
                      : app.executable.split('\\').last,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  app.executable,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (app.arguments != null && app.arguments!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '参数: ${app.arguments}',
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // 鎿嶄綔鎸夐挳
          Column(
            children: [
              // 鍚敤/绂佺敤寮€鍏?
              Switch(
                value: app.isEnabled,
                onChanged: (value) {
                  Provider.of<StartupManagerProvider>(context, listen: false)
                      .toggleStartupApp(app.id, value);
                },
                activeThumbColor: const Color(0xFF6C63FF),
                inactiveTrackColor: const Color(0xFF2A2A3E),
                inactiveThumbColor: const Color(0xFFA0A0B0),
              ),
              const SizedBox(height: 8),
              // 删除鎸夐挳
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: () {
                  _showDeleteConfirmationDialog(app);
                },
                tooltip: '删除启动椤?,
              ),
            ],
          ),
        ],
      ),
    );
  }
  // 鏄剧ず删除纭瀵硅瘽妗?
  void _showDeleteConfirmationDialog(StartupApp app) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2E),
        title: const Text(
          '纭删除',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          '确认瑕佸垹闄ゅ惎鍔ㄩ」 "${app.name.isNotEmpty ? app.name : app.executable.split('\\').last}" 鍚楋紵',
          style: const TextStyle(color: Colors.white54),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () {
              Provider.of<StartupManagerProvider>(context, listen: false)
                  .removeStartupApp(app.id);
              Navigator.pop(context);
            },
            child: const Text('删除', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}
