import 'package:flutter/material.dart';


// 暂时注释掉system_optimizer_provider的导入，因为它与ServiceInfo冲突
// import '../providers/system_optimizer_provider.dart';
import '../modules/log_manager.dart' as log;
import '../utils/service_manager_util.dart' show ServiceManagerUtil, ServiceInfo;
// 这些组件文件不存在，暂时注释掉
  // import '../utils/glassmorphism_card.dart';
  // import '../widgets/glassmorphism_card.dart';
  // import '../widgets/custom_switch.dart';
  // import '../widgets/app_bar.dart';
// import '../widgets/drawer.dart';
// import '../widgets/search_bar.dart';

class ServiceManagerScreen extends StatefulWidget {
  const ServiceManagerScreen({super.key});

  @override
  ServiceManagerScreenState createState() => ServiceManagerScreenState();
}

class ServiceManagerScreenState extends State<ServiceManagerScreen> {
  List<ServiceInfo> _services = [];
  List<ServiceInfo> _filteredServices = [];
  bool _isLoading = true;
  bool _isRefreshing = false;
  String _searchQuery = '';
  String _selectedStatus = 'all'; // all, running, stopped
  String _selectedStartup = 'all'; // all, auto, manual, disabled

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  /// 加载系统服务列表
  Future<void> _loadServices() async {
    try {
      setState(() {
        _isLoading = true;
      });
      
      final services = await ServiceManagerUtil.getServices();
      
      setState(() {
        _services = services;
        _filteredServices = services;
        _isLoading = false;
      });
      
      log.LogManager.logInfo('Loaded ${services.length} services', 'ServiceManagerScreen');
    } catch (e) {
      log.LogManager.logError('Failed to load services: $e', 'ServiceManagerScreen');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('加载服务失败: $e')),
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
        // 按状态过滤
        bool statusMatch = _selectedStatus == 'all' ||
                          (_selectedStatus == 'running' && service.status == 'Running') ||
                          (_selectedStatus == 'stopped' && service.status == 'Stopped');
        
        // 按启动类型过滤
        bool startupMatch = _selectedStartup == 'all' ||
                          (_selectedStartup == 'auto' && service.startupType == 'Automatic') ||
                          (_selectedStartup == 'manual' && service.startupType == 'Manual') ||
                          (_selectedStartup == 'disabled' && service.startupType == 'Disabled');
        
        // 按搜索查询过滤
        bool searchMatch = _searchQuery.isEmpty ||
                          service.displayName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                          service.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                          service.description.toLowerCase().contains(_searchQuery.toLowerCase());
        
        return statusMatch && startupMatch && searchMatch;
      }).toList();
    });
  }

  /// 处理搜索查询变化
  void _onSearchQueryChanged(String query) {
    _searchQuery = query;
    _filterServices();
  }

  /// 处理状态筛选变化
  void _onStatusFilterChanged(String status) {
    _selectedStatus = status;
    _filterServices();
  }

  /// 处理启动类型筛选变化
  void _onStartupFilterChanged(String startupType) {
    _selectedStartup = startupType;
    _filterServices();
  }

  /// 更改服务的启动类型
  Future<void> _changeServiceStartupType(ServiceInfo service, String newType) async {
    try {
      // 更新UI状态
      setState(() {
        final index = _filteredServices.indexWhere((s) => s.name == service.name);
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

      // 调用系统API更改启动类型
      await ServiceManagerUtil.changeServiceStartupType(service.name, newType);
      
      log.LogManager.logInfo('Changed startup type of service ${service.name} to $newType', 'ServiceManagerScreen');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已将服务 ${service.displayName} 的启动类型更改为 $newType')),
        );
      }
    } catch (e) {
      // 还原UI状态
      _filterServices();
      
      log.LogManager.logError('Failed to change startup type for service ${service.name}: $e', 'ServiceManagerScreen');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('更改启动类型失败: $e')),
        );
      }
    }
  }

  /// 启动或停止服务
  Future<void> _toggleService(ServiceInfo service) async {
    try {
      String action = service.status == 'Running' ? 'stop' : 'start';
      String newStatus = service.status == 'Running' ? 'Stopped' : 'Running';
      
      // 更新UI状态
      setState(() {
        final index = _filteredServices.indexWhere((s) => s.name == service.name);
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
      
      log.LogManager.logInfo('$action service ${service.name}', 'ServiceManagerScreen');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已${action == 'start' ? '启动' : '停止'}服务 ${service.displayName}')),
        );
      }
    } catch (e) {
      // 还原UI状态
      _filterServices();
      
      log.LogManager.logError('Failed to ${service.status == 'Running' ? 'stop' : 'start'} service ${service.name}: $e', 'ServiceManagerScreen');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${service.status == 'Running' ? '停止' : '启动'}服务失败: $e')),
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
            tooltip: '刷新服务列表',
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
                hintText: '搜索服务名称或描述...',
              ),
            ),
            
            // 筛选器
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: [
                  // 状态筛选
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: DropdownButtonFormField<String>(
                          value: _selectedStatus,
                          onChanged: (value) => _onStatusFilterChanged(value ?? ''),
                          decoration: InputDecoration(
                            labelText: '服务状态',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                          ),
                          items: [
                            DropdownMenuItem(value: 'all', child: Text('全部')),
                            DropdownMenuItem(value: 'running', child: Text('运行中')),
                            DropdownMenuItem(value: 'stopped', child: Text('已停止')),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.0),
                  // 启动类型筛选
                  Expanded(
                    child: Card(
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: DropdownButtonFormField<String>(
                          value: _selectedStartup,
                          onChanged: (value) => _onStartupFilterChanged(value ?? ''),
                          decoration: InputDecoration(
                            labelText: '启动类型',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                          ),
                          items: [
                            DropdownMenuItem(value: 'all', child: Text('全部')),
                            DropdownMenuItem(value: 'auto', child: Text('自动')),
                            DropdownMenuItem(value: 'manual', child: Text('手动')),
                            DropdownMenuItem(value: 'disabled', child: Text('禁用')),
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
                              margin: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                              child: ExpansionTile(
                                title: Text(
                                  service.displayName,
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                                      decoration: BoxDecoration(
                                        color: _getStatusColor(service.status),
                                        borderRadius: BorderRadius.circular(4.0),
                                      ),
                                      child: Text(
                                        service.status,
                                        style: TextStyle(color: Colors.white, fontSize: 12.0),
                                      ),
                                    ),
                                    SizedBox(width: 8.0),
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                                      decoration: BoxDecoration(
                                        color: _getStartupColor(service.startupType),
                                        borderRadius: BorderRadius.circular(4.0),
                                      ),
                                      child: Text(
                                        service.startupType,
                                        style: TextStyle(color: Colors.white, fontSize: 12.0),
                                      ),
                                    ),
                                  ],
                                ),
                                children: [
                                  Padding(
                                    padding: EdgeInsets.all(16.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('服务名称: ${service.name}'),
                                        if (service.pid != 0) Text('进程ID: ${service.pid}'),
                                        SizedBox(height: 8.0),
                                        Text('描述: ${service.description}'),
                                        SizedBox(height: 16.0),
                                        
                                        // 服务操作按钮
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            // 启动/停止按钮
                                            ElevatedButton(
                                              onPressed: () => _toggleService(service),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: service.status == 'Running' ? Colors.red : Colors.green,
                                              ),
                                              child: Text(service.status == 'Running' ? '停止服务' : '启动服务'),
                                            ),
                                            
                                            // 启动类型选择器
                                            DropdownButton<String>(
                                              value: service.startupType,
                                              onChanged: (value) => _changeServiceStartupType(service, value!),
                                              items: [
                                                DropdownMenuItem(value: 'Automatic', child: Text('自动')),
                                                DropdownMenuItem(value: 'Manual', child: Text('手动')),
                                                DropdownMenuItem(value: 'Disabled', child: Text('禁用')),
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
      )
    );
  }
}