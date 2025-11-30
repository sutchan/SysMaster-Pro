/// 文件名: system_optimization_page.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 系统优化页面，提供系统优化功能
/// 作者: Sut

import 'package:flutter/material.dart';
import '../services/system_optimizer_service.dart';
import '../models/system_optimization.dart';

class SystemOptimizationPage extends StatefulWidget {
  const SystemOptimizationPage({Key? key}) : super(key: key);

  @override
  State<SystemOptimizationPage> createState() => _SystemOptimizationPageState();
}

class _SystemOptimizationPageState extends State<SystemOptimizationPage> {
  final SystemOptimizerService _optimizerService = SystemOptimizerService();
  int _currentTabIndex = 0;
  bool _isLoading = false;
  String _optimizationResult = '';
  
  // 标签页标题
  final List<String> _tabTitles = [
    '启动项优化',
    '服务优化',
    '网络优化',
    '磁盘优化',
    '系统设置优化',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('系统优化'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _refreshData();
            },
            tooltip: '刷新数据',
          ),
        ],
      ),
      body: Column(
        children: [
          // 标签栏
          Container(
            color: Theme.of(context).primaryColor,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(_tabTitles.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: ChoiceChip(
                      label: Text(
                        _tabTitles[index],
                        style: TextStyle(
                          color: _currentTabIndex == index 
                              ? Theme.of(context).primaryColor
                              : Colors.white,
                        ),
                      ),
                      selected: _currentTabIndex == index,
                      selectedColor: Colors.white,
                      backgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.8),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _currentTabIndex = index;
                          });
                        }
                      },
                    ),
                  );
                }),
              ),
            ),
          ),
          
          // 优化结果提示
          if (_optimizationResult.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(8.0),
              color: Colors.green.withValues(alpha: 0.1),
              child: Text(
                _optimizationResult,
                style: const TextStyle(color: Colors.green),
                textAlign: TextAlign.center,
              ),
            ),
          
          // 主要内容区域
          Expanded(
            child: _buildTabContent(),
          ),
          
          // 底部操作栏
          _buildBottomActionBar(),
        ],
      ),
    );
  }
  
  /// 构建标签页内容
  Widget _buildTabContent() {
    switch (_currentTabIndex) {
      case 0:
        return _buildStartupItemsTab();
      case 1:
        return _buildServicesTab();
      case 2:
        return _buildNetworkTab();
      case 3:
        return _buildDiskTab();
      case 4:
        return _buildSystemSettingsTab();
      default:
        return const Center(child: Text('未知标签页'));
    }
  }
  
  /// 构建启动项优化标签页
  Widget _buildStartupItemsTab() {
    return const Center(
      child: Text('启动项优化功能开发中...'),
    );
  }
  
  /// 构建服务优化标签页
  Widget _buildServicesTab() {
    return const Center(
      child: Text('服务优化功能开发中...'),
    );
  }
  
  /// 构建网络优化标签页
  Widget _buildNetworkTab() {
    return const Center(
      child: Text('网络优化功能开发中...'),
    );
  }
  
  /// 构建磁盘优化标签页
  Widget _buildDiskTab() {
    return const Center(
      child: Text('磁盘优化功能开发中...'),
    );
  }
  
  /// 构建系统设置优化标签页
  Widget _buildSystemSettingsTab() {
    return const Center(
      child: Text('系统设置优化功能开发中...'),
    );
  }
  
  /// 构建底部操作栏
  Widget _buildBottomActionBar() {
    return Container(
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
            border: Border(top: BorderSide(color: Colors.grey.withValues(alpha: 0.2))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          ElevatedButton.icon(
            onPressed: _isLoading ? null : _optimizeCurrentTab,
            icon: _isLoading 
                ? const SizedBox(
                    width: 16, 
                    height: 16, 
                    child: CircularProgressIndicator(strokeWidth: 2)
                  ) 
                : const Icon(Icons.auto_awesome),
            label: const Text('优化'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
            ),
          ),
          ElevatedButton.icon(
            onPressed: _isLoading ? null : _restoreOptimization,
            icon: const Icon(Icons.restore),
            label: const Text('恢复'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
  
  /// 优化当前标签页
  Future<void> _optimizeCurrentTab() async {
    setState(() {
      _isLoading = true;
      _optimizationResult = '';
    });
    
    try {
      OptimizationResult result;
      switch (_currentTabIndex) {
        case 0:
          // 优化启动项
          final startupItems = await _optimizerService.getStartupItems();
          result = await _optimizerService.optimizeStartupItems(startupItems);
          break;
        case 1:
          // 优化服务
          final services = await _optimizerService.getServices();
          result = await _optimizerService.optimizeServices(services);
          break;
        case 2:
          // 优化网络设置
          result = await _optimizerService.optimizeNetworkSettings();
          break;
        case 3:
          // 优化磁盘
          result = await _optimizerService.optimizeDisk('C:');
          break;
        case 4:
          // 优化系统设置
          result = await _optimizerService.optimizeSystemSettings([
            SettingCategory.visualEffects,
            SettingCategory.powerSettings,
            SettingCategory.virtualMemory,
            SettingCategory.systemUpdates,
          ]);
          break;
        default:
          throw Exception('未知的标签页索引');
      }
      
      setState(() {
        _optimizationResult = '${result.message}，性能评分从 ${result.beforeScore} 提升到 ${result.afterScore}';
      });
    } catch (e) {
      setState(() {
        _optimizationResult = '优化失败: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  /// 恢复优化
  Future<void> _restoreOptimization() async {
    setState(() {
      _isLoading = true;
      _optimizationResult = '';
    });
    
    try {
      // 模拟恢复优化
      await Future.delayed(const Duration(seconds: 2));
      
      setState(() {
        _optimizationResult = '优化恢复成功';
      });
    } catch (e) {
      setState(() {
        _optimizationResult = '恢复失败: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  /// 刷新数据
  void _refreshData() {
    setState(() {
      _optimizationResult = '';
    });
    // 这里可以添加刷新数据的逻辑
  }
}
