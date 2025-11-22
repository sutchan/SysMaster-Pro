/// 文件名: serviceManagerScreen.dart
import 'package:flutter/material.dart';


// 閺嗗倹妞傚▔銊╁櫞閹哄』ystem_optimizer_provider閻ㄥ嫬顕遍崗銉礉閸ョ姳璐熺€瑰啩绗孲erviceInfo閸愯尙鐛?// import '../providers/system_optimizer_provider.dart';
import '../modules/log_manager.dart' as log;
import '../utils/service_manager_util.dart' show ServiceManagerUtil, ServiceInfo;
// 鏉╂瑤绨虹紒鍕鏂囦欢娑撳秴鐡ㄩ崷顭掔礉閺嗗倹妞傚▔銊╁櫞閹?  // import '../utils/glassmorphism_card.dart';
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

  /// 閸旂姾娴囩化鑽ょ埠閺堝秴濮熼崚妤勩€?  Future<void> _loadServices() async {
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
          SnackBar(content: Text('加载服务列表错误: $e')),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// 鏇存柊閺堝秴濮熼崚妤勩€?  Future<void> _refreshServices() async {
    if (_isRefreshing) return;
    
    setState(() {
      _isRefreshing = true;
    });
    
    await _loadServices();
    
    setState(() {
      _isRefreshing = false;
    });
  }

  /// 鏉╁洦鎶ら張宥呭閸掓銆?  void _filterServices() {
    setState(() {
      _filteredServices = _services.where((service) {
        // 閹稿濮搁幀浣界箖濠?        bool statusMatch = _selectedStatus == 'all' ||
                          (_selectedStatus == 'running' && service.status == 'Running') ||
                          (_selectedStatus == 'stopped' && service.status == 'Stopped');
        
        // 閹稿鎯庨崝銊ц閸ㄥ绻冨?        bool startupMatch = _selectedStartup == 'all' ||
                          (_selectedStartup == 'auto' && service.startupType == 'Automatic') ||
                          (_selectedStartup == 'manual' && service.startupType == 'Manual') ||
                          (_selectedStartup == 'disabled' && service.startupType == 'Disabled');
        
        // 閹稿鎮崇槐銏＄叀鐠囥垼绻冨?        bool searchMatch = _searchQuery.isEmpty ||
                          service.displayName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                          service.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                          service.description.toLowerCase().contains(_searchQuery.toLowerCase());
        
        return statusMatch && startupMatch && searchMatch;
      }).toList();
    });
  }

  /// 婢跺嫮鎮婇幖婊呭偍閺屻儴顕楅崣妯哄
  void _onSearchQueryChanged(String query) {
    _searchQuery = query;
    _filterServices();
  }

  /// 婢跺嫮鎮婇悩鑸碘偓浣虹摣闁褰夐崠?  void _onStatusFilterChanged(String status) {
    _selectedStatus = status;
    _filterServices();
  }

  /// 婢跺嫮鎮婇崥顖氬З缁鐎风粵娑⑩偓澶婂綁閸?  void _onStartupFilterChanged(String startupType) {
    _selectedStartup = startupType;
    _filterServices();
  }

  /// 閺囧瓨鏁奸張宥呭閻ㄥ嫬鎯庨崝銊ц閸?  Future<void> _changeServiceStartupType(ServiceInfo service, String newType) async {
    try {
      // 閺囧瓨鏌奤I閻樿埖鈧?      setState(() {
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

      // 鐠嬪啰鏁ょ化鑽ょ埠API閺囧瓨鏁奸崥顖氬З缁鐎?      await ServiceManagerUtil.changeServiceStartupType(service.name, newType);
      
      log.LogManager.logInfo('Changed startup type of service ${service.name} to $newType', 'ServiceManagerScreen');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('已将服务 ${service.displayName} 的启动类型更改为 $newType')),
        );
      }
    } catch (e) {
      // 鏉╂ê甯玌I閻樿埖鈧?      _filterServices();
      
      log.LogManager.logError('Failed to change startup type for service ${service.name}: $e', 'ServiceManagerScreen');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('修改启动类型错误: $e')),
        );
      }
    }
  }

  /// 閸氼垰濮╅幋鏍т粻濮濄垺婀囬崝?  Future<void> _toggleService(ServiceInfo service) async {
    try {
      String action = service.status == 'Running' ? 'stop' : 'start';
      String newStatus = service.status == 'Running' ? 'Stopped' : 'Running';
      
      // 閺囧瓨鏌奤I閻樿埖鈧?      setState(() {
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

      // 璋冪敤绯荤粺API鎵ц鎿嶄綔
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
      // 鏉╂ê甯玌I閻樿埖鈧?      _filterServices();
      
      log.LogManager.logError('Failed to ${service.status == 'Running' ? 'stop' : 'start'} service ${service.name}: $e', 'ServiceManagerScreen');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${service.status == 'Running' ? '停止' : '启动'}服务错误: $e')),
        );
      }
    }
  }

  /// 鑾峰彇鏈嶅姟鐘舵€佺殑棰滆壊
  Color _getStatusColor(String status) {
    if (status == 'Running') return Colors.green;
    if (status == 'Stopped') return Colors.red;
    return Colors.grey;
  }

  /// 鑾峰彇鍚姩绫诲瀷鐨勯鑹? Color _getStartupColor(String type) {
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
            // 閹兼粎鍌ㄩ弽?            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SearchBar(
                onChanged: (value) => _onSearchQueryChanged(value),
                hintText: '搜索服务名称或描述…',
              ),
            ),
            
            // 缁涙盯鈧娅?            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: [
                  // 閻樿埖鈧胶鐡柅?                  Expanded(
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
                  // 閸氼垰濮╃猾璇茬€风粵娑⑩偓?                  Expanded(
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
            
            // 閺堝秴濮熼崚妤勩€?            Expanded(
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
                                        
                                        // 閺堝秴濮熼幙宥勭稊閹稿鎸?                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            // 閸氼垰濮?閸嬫粍顒涢幐澶愭尦
                                            ElevatedButton(
                                              onPressed: () => _toggleService(service),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: service.status == 'Running' ? Colors.red : Colors.green,
                                              ),
                                              child: Text(service.status == 'Running' ? '停止服务' : '启动服务'),
                                            ),
                                            
                                            // 閸氼垰濮╃猾璇茬€烽柅澶嬪閸?                                            DropdownButton<String>(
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

