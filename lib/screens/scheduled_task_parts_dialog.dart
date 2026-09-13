// 计划任务页·新建任务对话框。
part of 'scheduled_task_parts.dart';

// 新任务对话框：名称 / 周期 / 时间 / 命令。
class NewScheduledTaskDialog extends StatefulWidget {
  final Future<bool> Function({
    required String name,
    required String schedule,
    required String time,
    required String command,
  })
  onCreate;

  const NewScheduledTaskDialog({super.key, required this.onCreate});

  @override
  State<NewScheduledTaskDialog> createState() => _NewScheduledTaskDialogState();
}

// 执行时间格式 HH:mm（24 小时制）。提到顶层常量避免在 validator 中反复编译正则。
final RegExp _execTimePattern = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

class _NewScheduledTaskDialogState extends State<NewScheduledTaskDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _timeCtrl = TextEditingController(text: '02:00');
  final _cmdCtrl = TextEditingController();
  String _schedule = 'DAILY';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _timeCtrl.dispose();
    _cmdCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await widget.onCreate(
      name: _nameCtrl.text.trim(),
      schedule: _schedule,
      time: _timeCtrl.text.trim(),
      command: _cmdCtrl.text.trim().isEmpty
          ? 'echo SysMaster task'
          : _cmdCtrl.text.trim(),
    );
    if (mounted) Navigator.of(context).pop(ok);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.newTaskTitle),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: InputDecoration(labelText: l10n.newTaskName),
              validator: (v) => v!.trim().isEmpty ? l10n.requiredField : null,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _schedule,
              decoration: InputDecoration(labelText: l10n.taskSchedule),
              items: [
                DropdownMenuItem(
                  value: 'DAILY',
                  child: Text(l10n.scheduleDaily),
                ),
                DropdownMenuItem(
                  value: 'WEEKLY',
                  child: Text(l10n.scheduleWeekly),
                ),
                DropdownMenuItem(
                  value: 'MONTHLY',
                  child: Text(l10n.scheduleMonthly),
                ),
                DropdownMenuItem(
                  value: 'ONLOGON',
                  child: Text(l10n.scheduleOnLogon),
                ),
              ],
              onChanged: (v) => setState(() => _schedule = v!),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _timeCtrl,
              decoration: InputDecoration(labelText: l10n.execTime),
              validator: (v) =>
                  _execTimePattern.hasMatch(v!.trim())
                  ? null
                  : l10n.timeFormatError,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _cmdCtrl,
              decoration: InputDecoration(labelText: l10n.commandOptional),
            ),
          ],
        ),
      ),
      actions: [
        SysButton(
          label: l10n.cancel,
          variant: SysButtonVariant.outline,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        SysButton(
          label: l10n.createTask,
          variant: SysButtonVariant.primary,
          onPressed: _submit,
        ),
      ],
    );
  }
}
