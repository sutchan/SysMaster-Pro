// 进程展示共享工具函数（跨多个进程组件复用）。
import 'package:sysmaster_pro/models/process_info.dart';
import 'package:sysmaster_pro/widgets/sysmaster_widgets.dart';

// 格式化进程内存大小（字节 -> MB，保留整数）
String formatProcessMemory(int bytes) {
  final mb = bytes / (1024 * 1024);
  return '${mb.toStringAsFixed(0)} MB';
}

// 获取进程状态徽章变体
SysBadgeVariant processStatusBadge(ProcessStatus s) {
  switch (s) {
    case ProcessStatus.running:
      return SysBadgeVariant.success;
    case ProcessStatus.suspended:
      return SysBadgeVariant.info;
    case ProcessStatus.notResponding:
      return SysBadgeVariant.warning;
    case ProcessStatus.terminated:
      return SysBadgeVariant.destructive;
  }
}

// 获取进程状态文案
String processStatusText(ProcessStatus s) {
  switch (s) {
    case ProcessStatus.running:
      return '运行中';
    case ProcessStatus.suspended:
      return '已暂停';
    case ProcessStatus.notResponding:
      return '未响应';
    case ProcessStatus.terminated:
      return '已终止';
  }
}