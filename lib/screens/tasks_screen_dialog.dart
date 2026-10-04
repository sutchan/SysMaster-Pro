// lib/screens/tasks_screen_dialog.dart v1.8.142
// tasks_screen 子部件：新建自动化维护计划对话框（从 tasks_screen_parts.dart 抽离）。
import 'package:flutter/material.dart';
import '../models/system_models.dart';
import '../theme/app_theme.dart';

/// 新建自动化维护计划对话框：任务名称 / 触发周期 / 维护目标。
///
/// 三个字段均为必填，校验通过后由 [onCreate] 回调交由宿主插入任务列表。
class NewMaintenanceTaskDialog extends StatefulWidget {
  final ValueChanged<MaintenanceTask> onCreate;

  const NewMaintenanceTaskDialog({super.key, required this.onCreate});

  @override
  State<NewMaintenanceTaskDialog> createState() => _NewMaintenanceTaskDialogState();
}

class _NewMaintenanceTaskDialogState extends State<NewMaintenanceTaskDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl =
      TextEditingController(text: '每日定时网络与 DNS 状态巡检');
  late final TextEditingController _scheduleCtrl =
      TextEditingController(text: '每日 04:00 (静默运行)');
  late final TextEditingController _targetCtrl =
      TextEditingController(text: '网络适配器状态、DNS 解析响应与丢包检测');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _scheduleCtrl.dispose();
    _targetCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final task = MaintenanceTask(
      id: 't_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameCtrl.text.trim(),
      schedule: _scheduleCtrl.text.trim(),
      lastRun: '未运行 (新创建)',
      target: _targetCtrl.text.trim(),
      isEnabled: true,
    );
    Navigator.pop(context);
    widget.onCreate(task);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.add_task, color: AppTheme.primaryLight),
          SizedBox(width: 8),
          Text('新建自动化维护计划'),
        ],
      ),
      content: SizedBox(
        width: 440,
        child: Form(key: _formKey, child: _buildForm()),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryBlue),
          child: const Text('创建任务'),
        ),
      ],
    );
  }

  Widget _buildForm() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextFormField(
          controller: _nameCtrl,
          decoration: _decoration('任务名称'),
          style: const TextStyle(fontSize: 13),
          validator: _required,
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _scheduleCtrl,
          decoration: _decoration('触发周期 / 时间'),
          style: const TextStyle(fontSize: 13),
          validator: _required,
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _targetCtrl,
          decoration: _decoration('维护目标与范围'),
          style: const TextStyle(fontSize: 13),
          validator: _required,
        ),
      ],
    );
  }

  static InputDecoration _decoration(String label) =>
      InputDecoration(labelText: label, border: const OutlineInputBorder());

  static String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? '必填' : null;
}
