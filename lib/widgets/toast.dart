// lib/widgets/toast.dart v1.8.50 (shadcn/ui)
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';

/// Toast 类型，对应原型 .toast success/warning/error 三色 + info
enum SysToastType { success, warning, error, info }

/// shadcn/ui 风格轻提示：右下角浮层、滑入、2.2s 自动消失、最多同屏 3 条由调用方控制。
///
/// 用法：
/// ```dart
/// SysToast.show(context, '清理完成，释放 2.3 GB', type: SysToastType.success);
/// ```
class SysToast {
  static void show(
    BuildContext context,
    String message, {
    SysToastType type = SysToastType.info,
    Duration duration = const Duration(seconds: 2),
  }) {
    final overlay = Overlay.of(context);
    final cs = Theme.of(context).colorScheme;
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    final color = switch (type) {
      SysToastType.success => extra.success,
      SysToastType.warning => extra.warning,
      SysToastType.error => cs.error,
      SysToastType.info => extra.info,
    };

    final entry = OverlayEntry(
      builder: (_) => _SysToastCard(message: message, color: color, type: type),
    );
    overlay.insert(entry);
    Future<void>.delayed(duration, () => entry.remove());
  }
}

class _SysToastCard extends StatefulWidget {
  final String message;
  final Color color;
  final SysToastType type;

  const _SysToastCard({
    required this.message,
    required this.color,
    required this.type,
  });

  @override
  State<_SysToastCard> createState() => _SysToastCardState();
}

class _SysToastCardState extends State<_SysToastCard> {
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Positioned(
      bottom: 24,
      right: 24,
      child: Semantics(
        liveRegion: true,
        container: true,
        identifier: 'sys_toast_card',
        child: AnimatedOpacity(
          opacity: _shown ? 1 : 0,
          duration: const Duration(milliseconds: 300),
          child: AnimatedSlide(
            offset: _shown ? Offset.zero : const Offset(0.2, 0),
            duration: const Duration(milliseconds: 300),
            child: Semantics(
              identifier: 'sys_toast',
              child: Container(
                constraints: const BoxConstraints(maxWidth: 320),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: cs.surface,
                  border: Border.all(
                    color: widget.color.withValues(alpha: 0.4),
                  ),
                  borderRadius: BorderRadius.circular(SysMasterTokens.radius),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Semantics(
                      identifier: 'sys_toast_indicator',
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: widget.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        widget.message,
                        style: TextStyle(color: cs.onSurface, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
