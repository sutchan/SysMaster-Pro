// lib/modules/task_template_service.dart v1.7.0
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show debugPrint;
import '../models/scheduled_task_models.dart';

// 任务模板服务
class TaskTemplateService {
  static final TaskTemplateService _instance = TaskTemplateService._internal();
  final List<ScheduledTaskCreateRequest> _customTemplates = [];
  final String _storagePath = 'data/task_templates';

  factory TaskTemplateService() {
    return _instance;
  }

  TaskTemplateService._internal();

  Future<void> initialize() async {
    await _loadTemplatesFromStorage();
  }

  Future<void> _loadTemplatesFromStorage() async {
    try {
      final directory = Directory(_storagePath);
      if (!directory.existsSync()) {
        directory.createSync(recursive: true);
      }
      final templatesFile = File('$_storagePath/templates.json');
      if (templatesFile.existsSync()) {
        final content = await templatesFile.readAsString();
        final jsonList = json.decode(content) as List<dynamic>;
        _customTemplates.clear();
        for (final json in jsonList) {
          _customTemplates.add(
              ScheduledTaskCreateRequest.fromMap(json as Map<String, dynamic>));
        }
      }
    } catch (e) {
      // 模板文件缺失或 JSON 损坏时不应中断启动流程，
      // 但必须留下可诊断的记录，避免静默失败。
      debugPrint('加载自定义任务模板失败，将使用空模板列表: $e');
      _customTemplates.clear();
    }
  }

  Future<void> _saveTemplatesToStorage() async {
    final directory = Directory(_storagePath);
    if (!directory.existsSync()) {
      directory.createSync(recursive: true);
    }
    final templatesFile = File('$_storagePath/templates.json');
    final jsonList = _customTemplates.map((t) => t.toMap()).toList();
    await templatesFile.writeAsString(json.encode(jsonList));
  }

  Future<List<ScheduledTaskCreateRequest>> getBuiltinTemplates() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return [
      ScheduledTaskCreateRequest(
        name: '每日系统清理',
        description: '每天凌晨2点自动执行系统清理任务',
        type: TaskType.systemMaintenance,
        triggers: [
          TriggerConfig(
            type: TriggerType.daily,
            parameters: {'hour': 2, 'minute': 0, 'interval': 1},
          )
        ],
        actionParameters: {'task': 'cleanup'},
        priority: 4,
      ),
      ScheduledTaskCreateRequest(
        name: '每周性能优化',
        description: '每周日凌晨1点执行系统性能优化',
        type: TaskType.systemMaintenance,
        triggers: [
          TriggerConfig(
            type: TriggerType.weekly,
            parameters: {'hour': 3, 'minute': 0, 'dayOfWeek': 0},
          )
        ],
        actionParameters: {'task': 'optimize'},
        priority: 3,
      ),
      ScheduledTaskCreateRequest(
        name: '每日健康检查',
        description: '每天早上8点执行系统健康检查',
        type: TaskType.systemMaintenance,
        triggers: [
          TriggerConfig(
            type: TriggerType.daily,
            parameters: {'hour': 8, 'minute': 0, 'interval': 1},
          )
        ],
        actionParameters: {'task': 'health_check'},
        priority: 5,
      ),
    ];
  }

  Future<List<ScheduledTaskCreateRequest>> getCustomTemplates() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return List<ScheduledTaskCreateRequest>.from(_customTemplates);
  }

  /// 创建自定义模板，[name] 为模板的唯一识别键（与 [deleteTemplate] 的匹配字段一致）。
  ///
  /// 传入的 [name] 会覆盖 [template.name] 作为持久化键；若同名模板已存在则拒绝创建，
  /// 避免后续按 name 删除时出现歧义。
  Future<bool> createTemplate(
      String name, ScheduledTaskCreateRequest template) async {
    if (_customTemplates.any((t) => t.name == name)) {
      debugPrint('创建自定义模板失败: 已存在同名模板 $name');
      return false;
    }
    final normalized = template.name == name
        ? template
        : ScheduledTaskCreateRequest(
            name: name,
            description: template.description,
            type: template.type,
            triggers: template.triggers,
            actionParameters: template.actionParameters,
            priority: template.priority,
          );
    _customTemplates.add(normalized);
    try {
      await _saveTemplatesToStorage();
      return true;
    } catch (e) {
      // 持久化失败时回滚内存状态，避免内存与磁盘不一致。
      _customTemplates.remove(normalized);
      debugPrint('创建自定义模板失败: $e');
      return false;
    }
  }

  /// 按模板名删除自定义模板，[templateName] 为 [createTemplate] 写入的唯一识别键。
  Future<bool> deleteTemplate(String templateName) async {
    final index = _customTemplates.indexWhere((t) => t.name == templateName);
    if (index < 0) return false;
    final removed = _customTemplates[index];
    _customTemplates.removeAt(index);
    try {
      await _saveTemplatesToStorage();
      return true;
    } catch (e) {
      // 持久化失败时恢复被移除的模板。
      _customTemplates.insert(index, removed);
      debugPrint('删除自定义模板失败: $e');
      return false;
    }
  }
}
