// 网络页「活动网络端口与 TCP/UDP 连接」Tab（T-21 真实化）
// path: lib/screens/network_connections_tab.dart v1.8.159
//
// 从 network_screen.dart 拆出为独立 library（**不是** part 文件）。
//
// ## 为什么用独立 library 而不是 part of
//
// Dart 的part 文件有两条硬约束（本项目已踩坑，见 MEMORY）：
// ① `part of` 指令必须是 part 文件中**唯一**的 directive，不能再写 import；
// ② part 文件只能看到宿主 library **自身的 import** 与顶层声明，
//    看不到宿主经 `export` 引入的类型。
// 两者叠加会让「拆纯 widget 部件」无法自洽，故纯部件一律做独立 library。
import 'package:flutter/material.dart';

import '../models/system_models.dart';
import '../theme/app_theme.dart';
import '../widgets/fluent_widgets.dart';

/// 真实网络连接表（T-21）。
///
/// ## 空列表的语义（关键）
///
/// [listOk] 为 false 时 [connections] 为空或为上一次的结果。界面**必须**
/// 显示采集状态、**不得**把空列表渲染成「本机无网络连接」——
/// 真实 Windows 上通常有 100+ 条连接（本机实跑 105 条），0 只可能是没采到。
class NetworkConnectionsTab extends StatelessWidget {
  final List<NetworkConnection> connections;

  /// 采集是否成功。
  final bool listOk;

  /// 最近一次采集结论（中文），由上层展示在提示条中。
  final String listMessage;

  const NetworkConnectionsTab({
    super.key,
    required this.connections,
    required this.listOk,
    required this.listMessage,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!listOk) _buildFailureBanner(isDark),
        Expanded(
          child: connections.isEmpty
              // 区分「采集失败」与「确实没有连接」：两者都渲染「暂无连接」
              // 会把采集失败说成用户本机很干净。
              ? Center(
                  child: Text(
                    !listOk ? '连接列表尚未采集成功，请查看上方提示' : '未找到匹配的连接',
                    style: TextStyle(
                        color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                  ),
                )
              : ListView.separated(
                  itemCount: connections.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                  itemBuilder: (context, index) => _row(context, connections[index], isDark),
                ),
        ),
      ],
    );
  }

  /// 采集失败警示条（与进程页同构）。
  Widget _buildFailureBanner(bool isDark) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.warningAmber.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.warningAmber.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, size: 16, color: AppTheme.warningAmber),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              listMessage,
              style: const TextStyle(fontSize: 12, color: AppTheme.warningAmber),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, NetworkConnection conn, bool isDark) {
    // 进程名解析不到（进程已退出或受权限保护）时如实写「进程未解析」，
    // 不用「未知」以外任何猜测，也不留空白让人以为是渲染 bug。
    final String owner = conn.processName.isEmpty ? '进程未解析' : conn.processName;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isDark ? AppTheme.darkBorder : AppTheme.lightBorder),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: StatusBadge(
              text: conn.protocol,
              color: conn.protocol == 'TCP' ? AppTheme.primaryLight : AppTheme.accentCyan,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              conn.localAddress,
              style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const Icon(Icons.arrow_forward, size: 14, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              conn.remoteAddress,
              style: const TextStyle(fontSize: 12, fontFamily: 'monospace'),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(
            width: 110,
            child: StatusBadge(
              text: conn.state,
              // 状态名在采集层已归一化为 ESTABLISHED / LISTENING
              //（Windows 原始值为 Established / Listen），此处才能正确命中。
              color: conn.state == 'ESTABLISHED'
                  ? AppTheme.successGreen
                  : (conn.state == 'LISTENING' ? AppTheme.infoBlue : AppTheme.warningAmber),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '$owner (${conn.pid})',
              style: TextStyle(fontSize: 12, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}