import 'package:flutter/material.dart';

class SystemOptimizerScreen extends StatefulWidget {
  const SystemOptimizerScreen({super.key});

  @override
  State<SystemOptimizerScreen> createState() => _SystemOptimizerScreenState();
}

class _SystemOptimizerScreenState extends State<SystemOptimizerScreen> {
  // 系统优化项
  List<OptimizationItem> _optimizationItems = [];
  List<StartupApp> _startupApps = [];
  List<ServiceInfo> _services = [];
  List<JunkFileInfo> _junkFiles = [];

  // 状态
  bool _isScanning = false;
  bool _isOptimizing = false;
  double _progress = 0.0;
  String _statusMessage = '';

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    // 初始化优化项
    _optimizationItems = [
      OptimizationItem(
          '清理系统垃圾', '清理临时文件、缓存和日志文件', true, Icons.delete_sweep_outlined),
      OptimizationItem('修复系统错误', '扫描并修复系统文件完整性问题', true, Icons.build_outlined),
      OptimizationItem('优化启动项', '禁用不必要的启动程序', true, Icons.play_circle_outline),
      OptimizationItem(
          '优化服务项', '调整系统服务配置', true, Icons.settings_suggest_outlined),
      OptimizationItem('优化注册表', '清理无效注册表项', false, Icons.edit_outlined),
      OptimizationItem(
          '优化磁盘空间', '分析并清理大文件和重复文件', true, Icons.disc_full_outlined),
    ];

    // 初始化启动项
    _startupApps = [
      StartupApp('微信', 'WeChat.exe', true, '高', '用户启动'),
      StartupApp('QQ', 'QQ.exe', true, '中', '用户启动'),
      StartupApp('Chrome', 'chrome.exe', true, '中', '用户启动'),
      StartupApp('杀毒软件', 'antivirus.exe', true, '高', '系统服务'),
      StartupApp('云盘同步', 'cloudsync.exe', false, '低', '用户启动'),
      StartupApp('音乐播放器', 'musicplayer.exe', false, '低', '用户启动'),
    ];

    // 初始化服务项
    _services = [
      ServiceInfo('Windows Update', 'wuauserv', 'Running', '自动', true),
      ServiceInfo('Background Intelligent Transfer Service', 'bits', 'Running',
          '自动', true),
      ServiceInfo('Print Spooler', 'spooler', 'Running', '自动', false),
      ServiceInfo('Windows Search', 'wsearch', 'Running', '延迟启动', true),
      ServiceInfo('Windows Defender Firewall', 'mpssvc', 'Running', '自动', true),
      ServiceInfo(
          'Remote Access Connection Manager', 'RasMan', 'Stopped', '手动', false),
    ];

    // 初始化垃圾文件信息
    _junkFiles = [
      JunkFileInfo(
          '临时文件', 'C:\\Windows\\Temp\\*', 1250 * 1024 * 1024), // 1.25GB
      JunkFileInfo('系统日志', 'C:\\Windows\\Logs\\*', 850 * 1024 * 1024), // 850MB
      JunkFileInfo('浏览器缓存', 'C:\\Users\\*\\AppData\\Local\\*',
          2100 * 1024 * 1024), // 2.1GB
      JunkFileInfo(
          'Windows 更新缓存',
          'C:\\Windows\\SoftwareDistribution\\Download\\*',
          3500 * 1024 * 1024), // 3.5GB
      JunkFileInfo('回收站文件', '%Recycle.Bin%', 1800 * 1024 * 1024), // 1.8GB
    ];
  }

  Future<void> _startFullOptimization() async {
    if (_isOptimizing) return;

    // 创建本地context引用
    final buildContext = context;

    setState(() {
      _isOptimizing = true;
      _progress = 0.0;
      _statusMessage = '开始系统优化...';
    });

    // 模拟优化过程
    final totalSteps = 100;
    // 获取选中的优化项，但目前不需要使用

    for (int i = 0; i <= totalSteps; i++) {
      await Future.delayed(const Duration(milliseconds: 80));

      setState(() {
        _progress = i / totalSteps;

        // 更新状态消息
        if (i < 20) {
          _statusMessage = '清理系统垃圾...';
        } else if (i < 40) {
          _statusMessage = '优化启动项...';
        } else if (i < 60) {
          _statusMessage = '修复系统错误...';
        } else if (i < 80) {
          _statusMessage = '优化服务项...';
        } else {
          _statusMessage = '生成优化报告...';
        }
      });
    }

    // 模拟优化完成
    setState(() {
      _isOptimizing = false;
      _statusMessage = '优化完成';
    });

    // 检查context是否仍然有效
    if (buildContext.mounted) {
      ScaffoldMessenger.of(buildContext).showSnackBar(
        const SnackBar(content: Text('系统优化完成！')),
      );
    }
  }

  Future<void> _scanJunkFiles() async {
    if (_isScanning) return;

    // 创建本地context引用
    final buildContext = context;

    setState(() {
      _isScanning = true;
      _progress = 0.0;
      _statusMessage = '开始扫描垃圾文件...';
    });

    // 模拟扫描过程
    final totalSteps = 100;
    for (int i = 0; i <= totalSteps; i++) {
      await Future.delayed(const Duration(milliseconds: 50));

      setState(() {
        _progress = i / totalSteps;

        if (i < 30) {
          _statusMessage = '扫描临时文件...';
        } else if (i < 60) {
          _statusMessage = '扫描系统日志...';
        } else if (i < 80) {
          _statusMessage = '扫描浏览器缓存...';
        } else {
          _statusMessage = '计算可回收空间...';
        }
      });
    }

    // 模拟扫描完成，更新一些数据
    setState(() {
      _junkFiles = [
        JunkFileInfo(
            '临时文件', 'C:\\Windows\\Temp\\*', 1350 * 1024 * 1024), // 1.35GB
        JunkFileInfo(
            '系统日志', 'C:\\Windows\\Logs\\*', 920 * 1024 * 1024), // 920MB
        JunkFileInfo('浏览器缓存', 'C:\\Users\\*\\AppData\\Local\\*',
            2450 * 1024 * 1024), // 2.45GB
        JunkFileInfo(
            'Windows 更新缓存',
            'C:\\Windows\\SoftwareDistribution\\Download\\*',
            3800 * 1024 * 1024), // 3.8GB
        JunkFileInfo('回收站文件', '%Recycle.Bin%', 2100 * 1024 * 1024), // 2.1GB
      ];

      _isScanning = false;
      _statusMessage = '扫描完成';
    });

    // 检查context是否仍然有效
    if (buildContext.mounted) {
      ScaffoldMessenger.of(buildContext).showSnackBar(
        const SnackBar(content: Text('垃圾文件扫描完成！')),
      );
    }
  }

  Future<void> _cleanJunkFiles() async {
    // 创建本地context引用
    final buildContext = context;

    final confirmed = await showDialog<bool>(
          context: buildContext,
          builder: (context) => AlertDialog(
            title: const Text('清理垃圾文件'),
            content: const Text('确定要清理所有选中的垃圾文件吗？此操作不可恢复。'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('取消'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('确定', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ) ??
        false;

    if (confirmed) {
      // 模拟清理过程
      setState(() {
        _isOptimizing = true;
        _progress = 0.0;
        _statusMessage = '开始清理垃圾文件...';
      });

      final totalSteps = 100;
      for (int i = 0; i <= totalSteps; i++) {
        await Future.delayed(const Duration(milliseconds: 50));

        setState(() {
          _progress = i / totalSteps;
        });
      }

      // 模拟清理完成
      setState(() {
        _isOptimizing = false;
        _statusMessage = '清理完成';
        _junkFiles = [];
      });

      // 检查context是否仍然有效
      if (buildContext.mounted) {
        ScaffoldMessenger.of(buildContext).showSnackBar(
          const SnackBar(content: Text('垃圾文件清理完成！')),
        );
      }
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(2)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 快速优化区域
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('快速优化',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),

                    // 优化项选择
                    for (var item in _optimizationItems)
                      CheckboxListTile(
                        title: Text(item.title),
                        subtitle: Text(item.description),
                        value: item.isSelected,
                        onChanged: (value) {
                          setState(() {
                            item.isSelected = value ?? false;
                          });
                        },
                        secondary: Icon(item.icon),
                      ),

                    // 优化按钮
                    const SizedBox(height: 16),
                    Center(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text('一键优化'),
                        onPressed: _startFullOptimization,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).primaryColor,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 32, vertical: 12),
                          textStyle: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 进度和状态
            if (_isScanning || _isOptimizing)
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      LinearProgressIndicator(value: _progress),
                      const SizedBox(height: 16),
                      Text(_statusMessage,
                          style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 24),

            // 垃圾文件清理
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('垃圾文件清理',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.search),
                          label: const Text('扫描'),
                          onPressed: _scanJunkFiles,
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // 垃圾文件列表
                    _junkFiles.isEmpty
                        ? const Center(child: Text('请点击扫描按钮查找垃圾文件'))
                        : Column(
                            children: [
                              for (var fileInfo in _junkFiles)
                                Card(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(fileInfo.type,
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.bold)),
                                            Text(fileInfo.path,
                                                style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey)),
                                          ],
                                        ),
                                        Text(_formatBytes(fileInfo.size)),
                                      ],
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                icon: const Icon(Icons.delete_outline),
                                label: const Text('清理选中的垃圾文件'),
                                onPressed: _cleanJunkFiles,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red,
                                ),
                              ),
                            ],
                          ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 启动项管理
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('启动项管理',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),

                    // 启动项列表
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _startupApps.length,
                      itemBuilder: (context, index) {
                        final app = _startupApps[index];
                        return ListTile(
                          leading: const Icon(Icons.launch_outlined),
                          title: Text(app.name),
                          subtitle: Text('${app.executable} · ${app.source}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(app.priority,
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.grey)),
                              const SizedBox(width: 16),
                              Switch(
                                value: app.isEnabled,
                                onChanged: (value) {
                                  setState(() {
                                    app.isEnabled = value;
                                  });
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 服务管理
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('服务管理',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),

                    // 服务列表
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _services.length,
                      itemBuilder: (context, index) {
                        final service = _services[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(service.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: service.status == 'Running'
                                            ? Colors.green
                                            : Colors.grey,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        service.status,
                                        style: const TextStyle(
                                            color: Colors.white, fontSize: 12),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(service.displayName,
                                    style: const TextStyle(
                                        fontSize: 12, color: Colors.grey)),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('启动类型: ${service.startupType}'),
                                    Switch(
                                      value: service.isAutoStart,
                                      onChanged: (value) {
                                        setState(() {
                                          service.isAutoStart = value;
                                          service.startupType = value
                                              ? (service.startupType == '延迟启动'
                                                  ? '延迟启动'
                                                  : '自动')
                                              : '手动';
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 辅助类
class OptimizationItem {
  final String title;
  final String description;
  bool isSelected;
  final IconData icon;

  OptimizationItem(this.title, this.description, this.isSelected, this.icon);
}

class StartupApp {
  final String name;
  final String executable;
  bool isEnabled;
  final String priority;
  final String source;

  StartupApp(
      this.name, this.executable, this.isEnabled, this.priority, this.source);
}

class ServiceInfo {
  final String name;
  final String displayName;
  final String status;
  String startupType;
  bool isAutoStart;

  ServiceInfo(this.name, this.displayName, this.status, this.startupType,
      this.isAutoStart);
}

class JunkFileInfo {
  final String type;
  final String path;
  final int size; // 字节

  JunkFileInfo(this.type, this.path, this.size);
}
