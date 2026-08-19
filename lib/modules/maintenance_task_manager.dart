// lib/modules/maintenance_task_manager.dart v1.7.1
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:path_provider/path_provider.dart';
import '../models/maintenance_task.dart';

/// 维护任务管理器
/// 负责管理系统维护任务，包括任务创建、执行和模板管理
class MaintenanceTaskManager {
  static final MaintenanceTaskManager _instance =
      MaintenanceTaskManager._internal();
  factory MaintenanceTaskManager() => _instance;

  MaintenanceTaskManager._internal() {
    _initialize();
  }

  late String _storagePath;
  final List<MaintenanceTask> _tasks = [];
  final List<MaintenanceTask> _customTemplates = [];

  /// 初始化维护任务管理器
  Future<void> _initialize() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      _storagePath = '${directory.path}/data/tasks';

      // 确保存储目录存在
      final tasksDirectory = Directory(_storagePath);
      if (!tasksDirectory.existsSync()) {
        tasksDirectory.createSync(recursive: true);
      }

      // 加载保存的任务
      await _loadTasksFromStorage();

      // 加载自定义模板
      await _loadTemplatesFromStorage();
    } catch (e) {
      debugPrint('初始化维护任务管理器失败: $e');
    }
  }

  /// 加载任务从存储
  Future<void> _loadTasksFromStorage() async {
    try {
      final tasksFile = File('$_storagePath/tasks.json');
      if (tasksFile.existsSync()) {
        final jsonString = await tasksFile.readAsString();
        final jsonList = json.decode(jsonString) as List<dynamic>;
        _tasks.clear();
        // 简化实现，实际应该根据 JSON 数据创建 MaintenanceTask 对象
        _tasks.addAll(
          jsonList
              .map((json) => MaintenanceTask(
                    id: json['id'] as String,
                    name: json['name'] as String,
                    description: json['description'] as String,
                    type: MaintenanceTaskType.systemOptimization,
                    status: MaintenanceTaskStatus.pending,
                    priority: TaskPriority.medium,
                    createdAt: DateTime.parse(json['createdAt'] as String),
                    parameters: json['parameters'] as Map<String, dynamic>,
                    dependencies:
                        List<String>.from(json['dependencies'] as List),
                    lastModified:
                        DateTime.parse(json['lastModified'] as String),
                  ))
              .toList(),
        );
      }
    } catch (e) {
      debugPrint('加载任务失败: $e');
    }
  }

  /// 加载模板从存储
  Future<void> _loadTemplatesFromStorage() async {
    try {
      final templatesFile = File('$_storagePath/templates.json');
      if (templatesFile.existsSync()) {
        final jsonString = await templatesFile.readAsString();
        final jsonList = json.decode(jsonString) as List<dynamic>;
        _customTemplates.clear();
        // 简化实现，实际应该根据 JSON 数据创建 MaintenanceTask 对象
        _customTemplates.addAll(
          jsonList
              .map((json) => MaintenanceTask(
                    id: json['id'] as String,
                    name: json['name'] as String,
                    description: json['description'] as String,
                    type: MaintenanceTaskType.systemOptimization,
                    status: MaintenanceTaskStatus.pending,
                    priority: TaskPriority.medium,
                    createdAt: DateTime.parse(json['createdAt'] as String),
                    parameters: json['parameters'] as Map<String, dynamic>,
                    dependencies:
                        List<String>.from(json['dependencies'] as List),
                    lastModified:
                        DateTime.parse(json['lastModified'] as String),
                  ))
              .toList(),
        );
      }
    } catch (e) {
      debugPrint('加载模板失败: $e');
    }
  }

  /// 保存模板到存储
  Future<void> _saveTemplatesToStorage() async {
    try {
      final templatesFile = File('$_storagePath/templates.json');
      final jsonList =
          _customTemplates.map((template) => template.toMap()).toList();
      await templatesFile.writeAsString(json.encode(jsonList));
    } catch (e) {
      debugPrint('保存模板失败: $e');
    }
  }

  /// 获取内置模板
  Future<List<MaintenanceTask>> getBuiltinTemplates() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return [
      MaintenanceTask(
        id: 'template_system_optimization',
        name: '系统优化',
        description: '执行全面的系统优化操作',
        type: MaintenanceTaskType.systemOptimization,
        status: MaintenanceTaskStatus.pending,
        createdAt: DateTime.now(),
        lastModified: DateTime.now(),
        priority: TaskPriority.high,
        parameters: {},
        dependencies: [],
      ),
      MaintenanceTask(
        id: 'template_memory_cleanup',
        name: '内存清理',
        description: '清理系统内存，释放资源',
        type: MaintenanceTaskType.memoryCleanup,
        status: MaintenanceTaskStatus.pending,
        createdAt: DateTime.now(),
        lastModified: DateTime.now(),
        priority: TaskPriority.medium,
        parameters: {},
        dependencies: [],
      ),
      MaintenanceTask(
        id: 'template_disk_cleanup',
        name: '磁盘清理',
        description: '清理磁盘临时文件和缓存',
        type: MaintenanceTaskType.diskCleanup,
        status: MaintenanceTaskStatus.pending,
        createdAt: DateTime.now(),
        lastModified: DateTime.now(),
        priority: TaskPriority.medium,
        parameters: {},
        dependencies: [],
      ),
    ];
  }

  /// 获取自定义模板
  Future<List<MaintenanceTask>> getCustomTemplates() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return List<MaintenanceTask>.from(_customTemplates);
  }

  /// 创建模板
  Future<bool> createTemplate(MaintenanceTask template) async {
    try {
      _customTemplates.add(template);
      await _saveTemplatesToStorage();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// 删除模板
  Future<bool> deleteTemplate(String templateId) async {
    try {
      _customTemplates.removeWhere((template) => template.id == templateId);
      await _saveTemplatesToStorage();
      return true;
    } catch (e) {
      return false;
    }
  }
}
