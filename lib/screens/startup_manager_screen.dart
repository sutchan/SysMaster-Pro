import 'package:flutter/material.dart';
import 'package:sysmaster_pro/modules/system_optimizer.dart';
import 'package:sysmaster_pro/models/system_optimization.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

class StartupManagerScreen extends StatefulWidget {
  const StartupManagerScreen({super.key});

  @override
  State<StartupManagerScreen> createState() => _StartupManagerScreenState();
}

class _StartupManagerScreenState extends State<StartupManagerScreen> {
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
      SysToast.show(
        context,
        success ? (enabled ? '启动项已启用' : '启动项已禁用') : '操作失败',
        type: success ? SysToastType.success : SysToastType.error,
      );
      if (success) _loadStartupItems();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('screen-startup'),
      appBar: AppBar(
        title: const Text('启动管理'),
        actions: [
          TextButton(onPressed: _loadStartupItems, child: const Text('刷新')),
        ],
      ),
      body: FutureBuilder<List<StartupApp>>(
        future: _startupItems,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: SysSkeleton());
          }
          if (snapshot.hasError) {
            return Center(
              child: SysCard(child: Text('加载失败: ${snapshot.error}')),
            );
          }
          final items = snapshot.data!;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '启动项 (${items.length}个)',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? const Center(child: SysCard(child: Text('未找到启动项')))
                    : ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            child: SysCard(
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    child: Text(
                                      item.name.isNotEmpty
                                          ? item.name[0].toUpperCase()
                                          : '?',
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          item.path,
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  SysSwitch(
                                    value:
                                        _startupItemStates[item.id] ??
                                        item.enabled,
                                    onChanged: (value) {
                                      setState(() {
                                        _startupItemStates[item.id] = value;
                                      });
                                      _toggleStartupItem(item.id, value);
                                    },
                                  ),
                                ],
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
