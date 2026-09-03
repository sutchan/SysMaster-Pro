// 设置屏（瘦壳）：编辑状态与 update/reset 逻辑下沉到 SettingsEditorController，
// 侧栏与分类面板渲染分别在 settings_sidebar.dart / settings_content.dart。
// 本文件仅保留 State 组装与保存/重置动作。
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sysmaster_pro/providers/settings_provider.dart';
import 'package:sysmaster_pro/screens/settings/settings_content.dart';
import 'package:sysmaster_pro/screens/settings/settings_editor_controller.dart';
import 'package:sysmaster_pro/screens/settings/settings_sidebar.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late SettingsProvider _settingsProvider;
  late SettingsEditorController _editor;
  String _activeCategory = 'navigation';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _settingsProvider = Provider.of<SettingsProvider>(context);
    _editor = SettingsEditorController(_settingsProvider.settings);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('screen-settings'),
      appBar: AppBar(title: const Text('Settings'), elevation: 0),
      body: Row(
        children: [
          SizedBox(
            width: 240,
            child: Semantics(
              identifier: 'settings_sidebar',
              child: SettingsSidebar(
                activeCategory: _activeCategory,
                onSelect: (id) => setState(() => _activeCategory = id),
              ),
            ),
          ),
          Expanded(
            child: Semantics(
              identifier: 'settings_content',
              child: Container(
                padding: const EdgeInsets.all(24),
                child: SettingsContent(
                  controller: _editor,
                  category: _activeCategory,
                  onEdit: () => setState(() {}),
                  onSave: _commitSave,
                  onReset: _confirmReset,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _commitSave(String message) {
    _settingsProvider.updateSettings(_editor.settings);
    SysToast.show(context, message, type: SysToastType.success);
  }

  void _confirmReset(String title, String content, VoidCallback apply) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(apply);
              Navigator.of(ctx).pop();
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }
}