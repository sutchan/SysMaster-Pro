// 鏂囦欢鍚? startup_manager_page.dart
// 鐗堟湰: 1.0.11
// 鏇存柊鏃ユ湡: 2025-12-29
// 浣滆€? Sut
// 鎻忚堪: SysMaster-Pro 鍚姩绠＄悊椤甸潰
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
            content: Text(success ? (enabled ? '鍚姩椤瑰凡鍚敤' : '鍚姩椤瑰凡绂佺敤') : '鎿嶄綔澶辫触')),
      );
      if (success) _loadStartupItems();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('鍚姩绠＄悊'),
        actions: [
          TextButton(
            onPressed: _loadStartupItems,
            child: const Text('鍒锋柊'),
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
            return Center(child: Text('鍔犺浇澶辫触: ${snapshot.error}'));
          }
          final items = snapshot.data!;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('鍚姩椤?(${items.length}涓?',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? const Center(child: Text('鏈壘鍒板惎鍔ㄩ」'))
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
                              subtitle: Text(item.path),
                              trailing: Switch(
                                value: _startupItemStates[item.id] ?? item.enabled,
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

