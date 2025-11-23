/// 文件名: serviceManagerScreen.dart
///
/// 版本号: 1.0.4
/// 更新日期: 2025-06-17
/// 描述: 服务管理界面，显示系统服务列表，支持启动、停止和配置服务

import 'package:flutter/material.dart';
import '../utils/serviceManagerUtil.dart';
import '../modules/logManager.dart' as log;

/// 服务管理屏幕类
///
/// 提供系统服务的查看、启动、停止和配置功能
/// 支持按状态和启动类型过滤服务
/// 提供服务搜索功能
class ServiceManagerScreen extends StatefulWidget {
  /// 构造函数
  const ServiceManagerScreen({super.key});

  @override
  State<ServiceManagerScreen> createState() => _ServiceManagerScreenState();
}

/// 服务管理屏幕状态类
class _ServiceManagerScreenState extends State<ServiceManagerScreen> {
  /// 服务列表
  List<ServiceInfo> _services = [];

  /// 过滤后的服务列表
  List<ServiceInfo> _filteredServices = [];

  /// 是否正在加载
  bool _isLoading = true;

  /// 是否正在刷新
  bool _isRefreshing = false;

  /// 搜索查询
  String _searchQuery = '';

  /// 选中的状态过滤器
  String _selectedStatus = 'all';

  /// 选中的启动类型过滤器
  String _selectedStartup = 'all';

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  /// 加载服务列表
  Future<void> _loadServices() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final services = await ServiceManagerUtil.getServices();
      setState(() {
        _services = services;
        _filteredServices = services;
        _isLoading = false;
      });

      log.LogManager.logInfo(
          'Loaded ${services.length} services', 'ServiceManagerScreen');
    } catch (e) {
      log.LogManager.logError(
          'Failed to load services: $e', 'ServiceManagerScreen');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载服务列表错误: $e')),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// 刷新服务列表
  Future<void> _refreshServices() async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
    });

    await _loadServices();

    setState(() {
      _isRefreshing = false;
    });
  }

  /// 过滤服务列表
  void _filterServices() {
    setState(() {
      _filteredServices = _services.where((service) {
        // 状态过滤
        bool statusMatch = _selectedStatus == 'all' ||
            (_selectedStatus == 'running' && service.status == 'Running') ||
            (_selectedStatus == 'stopped' && service.status == 'Stopped');

        // 启动类型过滤
        bool startupMatch = _selectedStartup == 'all' ||
            (_selectedStartup == 'auto' &&
                service.startupType == 'Automatic') ||
            (_selectedStartup == 'manual' && service.startupType == 'Manual') ||
            (_selectedStartup == 'disabled' &&
                service.startupType == 'Disabled');

        // 搜索过滤
        bool searchMatch = _searchQuery.isEmpty ||
            service.displayName
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            service.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            service.description
                .toLowerCase()
                .contains(_searchQuery.toLowerCase());

        return statusMatch && startupMatch && searchMatch;
      }).toList();
    });
  }

  /// 处理搜索查询变化
  void _onSearchQueryChanged(String query) {
    _searchQuery = query;
    _filterServices();
  }

  /// 处理状态过滤器变化
  void _onStatusFilterChanged(String status) {
    _selectedStatus = status;
    _filterServices();
  }

  /// 处理启动类型过滤器变化
  void _onStartupFilterChanged(String startupType) {
    _selectedStartup = startupType;
    _filterServices();
  }

  /// 更改服务启动类型
  Future<void> _changeServiceStartupType(
      ServiceInfo service, String newType) async {
    try {
      // 先更新UI
      setState(() {
        final index =
            _filteredServices.indexWhere((s) => s.name == service.name);
        if (index != -1) {
          _filteredServices[index] = ServiceInfo(
            name: service.name,
            displayName: service.displayName,
            description: service.description,
            status: service.status,
            startupType: newType,
            pid: service.pid,
          );
        }
      });

      // 调用API更改服务启动类型
      await ServiceManagerUtil.changeServiceStartupType(service.name, newType);

      log.LogManager.logInfo(
          'Changed startup type of service ${service.name} to $newType',
          'ServiceManagerScreen');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('已将服务 ${service.displayName} 的启动类型更改为 $newType')),
        );
      }
    } catch (e) {
      // 恢复UI状态
      _filterServices();

      log.LogManager.logError(
          'Failed to change startup type for service ${service.name}: $e',
          'ServiceManagerScreen');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('修改启动类型错误: $e')),
        );
      }
    }
  }

  /// 切换服务状态
  Future<void> _toggleService(ServiceInfo service) async {
    try {
      String action = service.status == 'Running' ? 'stop' : 'start';
      String newStatus = service.status == 'Running' ? 'Stopped' : 'Running';

      // 先更新UI
      setState(() {
        final index =
            _filteredServices.indexWhere((s) => s.name == service.name);
        if (index != -1) {
          _filteredServices[index] = ServiceInfo(
            name: service.name,
            displayName: service.displayName,
            description: service.description,
            status: newStatus,
            startupType: service.startupType,
            pid: action == 'stop' ? 0 : service.pid,
          );
        }
      });

      // 调用系统API执行操作
      if (action == 'start') {
        await ServiceManagerUtil.startService(service.name);
      } else {
        await ServiceManagerUtil.stopService(service.name);
      }

      log.LogManager.logInfo(
          '$action service ${service.name}', 'ServiceManagerScreen');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  '已${action == 'start' ? '启动' : '停止'}服务 ${service.displayName}')),
        );
      }
    } catch (e) {
      // 恢复UI状态
      _filterServices();

      log.LogManager.logError(
          'Failed to ${service.status == 'Running' ? 'stop' : 'start'} service ${service.name}: $e',
          'ServiceManagerScreen');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('${service.status == 'Running' ? '停止' : '启动'}服务错误: $e')),
        );
      }
    }
  }

  /// 获取服务状态的颜色
  Color _getStatusColor(String status) {
    if (status == 'Running') return Colors.green;
    if (status == 'Stopped') return Colors.red;
    return Colors.grey;
  }

  /// 获取启动类型的颜色
  Color _getStartupColor(String type) {
    if (type == 'Automatic') return Colors.blue;
    if (type == 'Manual') return Colors.orange;
    if (type == 'Disabled') return Colors.red;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text('服务管理'),
          actions: [
            IconButton(
              icon: Icon(Icons.refresh),
              onPressed: _isRefreshing ? null : _refreshServices,
              tooltip: '更新服务列表',
            ),
          ],
        ),
        drawer: Drawer(),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF1a2a3a),
                Color(0xFF111b27),
              ],
            ),
          ),
          child: Column(
            children: [
              // 搜索栏
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SearchBar(
                  onChanged: (value) => _onSearchQueryChanged(value),
                  hintText: '搜索服务名称或描述…',
                ),
              ),

              // 过滤器
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  children: [
                    // 状态过滤器
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: EdgeInsets.all(8.0),
                          child: DropdownButtonFormField<String>(
                            initialValue: ['all', 'running', 'stopped']
                                    .contains(_selectedStatus)
                                ? _selectedStatus
                                : 'all',
                            onChanged: (value) =>
                                _onStatusFilterChanged(value ?? ''),
                            decoration: InputDecoration(
                              labelText: '服务状态',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12.0, vertical: 8.0),
                            ),
                            items: [
                              DropdownMenuItem(value: 'all', child: Text('全部')),
                              DropdownMenuItem(
                                  value: 'running', child: Text('运行中')),
                              DropdownMenuItem(
                                  value: 'stopped', child: Text('已停止')),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.0),
                    // 启动类型过滤器
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: EdgeInsets.all(8.0),
                          child: DropdownButtonFormField<String>(
                            initialValue: ['all', 'auto', 'manual', 'disabled']
                                    .contains(_selectedStartup)
                                ? _selectedStartup
                                : 'all',
                            onChanged: (value) =>
                                _onStartupFilterChanged(value ?? ''),
                            decoration: InputDecoration(
                              labelText: '启动类型',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12.0, vertical: 8.0),
                            ),
                            items: [
                              DropdownMenuItem(value: 'all', child: Text('全部')),
                              DropdownMenuItem(
                                  value: 'auto', child: Text('自动')),
                              DropdownMenuItem(
                                  value: 'manual', child: Text('手动')),
                              DropdownMenuItem(
                                  value: 'disabled', child: Text('禁用')),
                            ],
                          ),
                        ),
                      ),
                    )
                  ],
                ),
              ),

              // 服务列表
              Expanded(
                child: _isLoading
                    ? Center(child: CircularProgressIndicator())
                    : _filteredServices.isEmpty
                        ? Center(child: Text('没有找到匹配的服务'))
                        : ListView.builder(
                            itemCount: _filteredServices.length,
                            itemBuilder: (context, index) {
                              final service = _filteredServices[index];
                              return Card(
                                margin: EdgeInsets.symmetric(
                                    horizontal: 16.0, vertical: 8.0),
                                child: ExpansionTile(
                                  title: Text(
                                    service.displayName,
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Row(
                                    children: [
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 8.0, vertical: 2.0),
                                        decoration: BoxDecoration(
                                          color:
                                              _getStatusColor(service.status),
                                          borderRadius:
                                              BorderRadius.circular(4.0),
                                        ),
                                        child: Text(
                                          service.status,
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12.0),
                                        ),
                                      ),
                                      SizedBox(width: 8.0),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 8.0, vertical: 2.0),
                                        decoration: BoxDecoration(
                                          color: _getStartupColor(
                                              service.startupType),
                                          borderRadius:
                                              BorderRadius.circular(4.0),
                                        ),
                                        child: Text(
                                          service.startupType,
                                          style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12.0),
                                        ),
                                      ),
                                    ],
                                  ),
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.all(16.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text('服务名称: ${service.name}'),
                                          if (service.pid != 0)
                                            Text('进程ID: ${service.pid}'),
                                          SizedBox(height: 8.0),
                                          Text('描述: ${service.description}'),
                                          SizedBox(height: 16.0),

                                          // 操作按钮
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              // 启动/停止按钮
                                              ElevatedButton(
                                                onPressed: () =>
                                                    _toggleService(service),
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      service.status ==
                                                              'Running'
                                                          ? Colors.red
                                                          : Colors.green,
                                                ),
                                                child: Text(
                                                    service.status == 'Running'
                                                        ? '停止服务'
                                                        : '启动服务'),
                                              ),

                                              // 启动类型下拉菜单
                                              DropdownButton<String>(
                                                value: [
                                                  'Automatic',
                                                  'Manual',
                                                  'Disabled'
                                                ].contains(service.startupType)
                                                    ? service.startupType
                                                    : 'Manual',
                                                onChanged: (value) =>
                                                    _changeServiceStartupType(
                                                        service, value!),
                                                items: [
                                                  DropdownMenuItem(
                                                      value: 'Automatic',
                                                      child: Text('自动')),
                                                  DropdownMenuItem(
                                                      value: 'Manual',
                                                      child: Text('手动')),
                                                  DropdownMenuItem(
                                                      value: 'Disabled',
                                                      child: Text('禁用')),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ));
  }
}
