// lib/widgets/dialogs/confirm_dialog.dart v4.0 (shadcn/ui)
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';

/// 二次确认对话框（与原型 confirm 函数 / OpenSpec SEC-001/005 对齐）。
///
/// 规则：
/// - 破坏性操作（结束进程、禁用启动项、深度清理）必须二次确认。
/// - **焦点默认落在「取消」**（Cancel 设 autofocus），Enter/Space 不会触达危险按钮。
/// - 角色 `dialog` + `aria-modal`；Esc 关闭（返回 false）。
///
/// 用法：
/// ```dart
/// final ok = await showSysConfirm(
///   context: context,
///   title: '结束进程',
///   message: '确定结束 ${p.name} (PID ${p.pid})？',
///   destructive: true,
/// );
/// if (ok) { /* terminateProcess */ }
/// ```
Future<bool> showSysConfirm({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = '确认',
  String cancelLabel = '取消',
  bool destructive = false,
  Widget? icon,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false, // 必须显式选择
    builder: (ctx) => SysConfirmDialog(
      title: title,
      message: message,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
      destructive: destructive,
      icon: icon,
    ),
  );
  return result ?? false;
}

class SysConfirmDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;
  final Widget? icon;

  const SysConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.destructive,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final confirmColor = destructive ? cs.error : cs.primary;
    final confirmFg = destructive ? cs.onError : cs.onPrimary;

    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SysMasterTokens.radiusLg),
      ),
      title: Row(
        children: [
          if (icon != null) ...[icon!, const SizedBox(width: 8)],
          Expanded(child: Text(title)),
        ],
      ),
      content: Text(message),
      actions: [
        // 取消在前且 autofocus → 默认焦点，避免误触危险操作
        TextButton(
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: confirmColor,
            foregroundColor: confirmFg,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SysMasterTokens.radiusSm),
            ),
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    );
  }
}
