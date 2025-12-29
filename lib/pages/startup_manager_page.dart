// 文件名: startup_manager_page.dart
// 版本: 1.0.11
// 更新日期: 2025-12-29
// 作者: Sut
// 描述: SysMaster-Pro 启动管理页面
import 'package:flutter/material.dart';
import '../modules/system_optimizer.dart';
import '../models/system_optimization.dart';

class StartupManagerPage extends StatefulWidget {
  const StartupManagerPage({Key? key}) : super(key: key);

  @override
  State<StartupManagerPage> createState() => _StartupManagerPageState();
}

class _StartupManagerPageState extends State<StartupManagerPage> {
  final SystemOptimizer _optimizer = SystemOptimizer();
  Future<List<StartupApp>> _startupItems = Future.value([]);
  final Map<String, bool> _startupItemStates = {};

  @override
  void initState() {
    super.initState();
    _loadStartupItems();
  }

  void _loadStartupItems() {
    setState(() {
      _startupItems = _optimizer.getStartupItems();
    });
  }

  Future<void> _toggleStartupItem(String itemId, bool enabled) async {
    final success = enabled
        ? await _optimizer.enableStartupItem(itemId)
        : await _optimizer.disableStartupItem(itemId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(success ? (enabled ? '启动项已启用' : '启动项已禁用') : '操作失败')),
      );
      if (success) _loadStartupItems();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('启动管理'),
        actions: [
          TextButton(
            onPressed: _loadStartupItems,
            child: const Text('刷新'),
          ),
        ],
      ),
      body: FutureBuilder<List<StartupApp>>(
        future: _startupItems,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('加载失败: ${snapshot.error}'));
          }
          final items = snapshot.data!;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('启动项 (${items.length}个)',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? const Center(child: Text('未找到启动项'))
                    : ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                child: Text(item.name[0].toUpperCase()),
                              ),
                              title: Text(item.name),
                              subtitle: Text(item.executable),
                              trailing: Switch(
                                value: _startupItemStates[item.id] ??
                                    item.isEnabled,
                                onChanged: (value) {
                                  setState(() {
                                    _startupItemStates[item.id] = value;
                                  });
                                  _toggleStartupItem(item.id, value);
                                },
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
