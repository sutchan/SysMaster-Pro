import 'package:flutter/material.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

class DashboardQuickActions extends StatelessWidget {
  const DashboardQuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        SizedBox(
          width: 180,
          child: SysButton(
            fullWidth: true,
            label: '一键优化',
            leadingIcon: const Icon(Icons.flash_on),
            onPressed: () =>
                SysToast.show(context, '已触发：一键优化', type: SysToastType.success),
          ),
        ),
        SizedBox(
          width: 180,
          child: SysButton(
            fullWidth: true,
            label: '内存清理',
            variant: SysButtonVariant.secondary,
            leadingIcon: const Icon(Icons.cleaning_services),
            onPressed: () =>
                SysToast.show(context, '已触发：内存清理', type: SysToastType.info),
          ),
        ),
        SizedBox(
          width: 180,
          child: SysButton(
            fullWidth: true,
            label: '磁盘清理',
            variant: SysButtonVariant.secondary,
            leadingIcon: const Icon(Icons.delete_sweep),
            onPressed: () =>
                SysToast.show(context, '已触发：磁盘清理', type: SysToastType.info),
          ),
        ),
        SizedBox(
          width: 180,
          child: SysButton(
            fullWidth: true,
            label: '系统扫描',
            variant: SysButtonVariant.outline,
            leadingIcon: const Icon(Icons.search),
            onPressed: () =>
                SysToast.show(context, '已触发：系统扫描', type: SysToastType.info),
          ),
        ),
      ],
    );
  }
}
