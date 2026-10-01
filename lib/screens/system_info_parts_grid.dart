// 系统信息页·两列键值信息网格（从 system_info_parts.dart 抽离，独立 library）。
// 被 system_info_parts.dart 聚合导出，供概览/设备卡片复用。
import 'package:flutter/material.dart';
import 'package:sysmaster_pro/theme/sysmaster_theme.dart';

class SystemInfoGrid extends StatelessWidget {
  final List<(String, String)> items;
  const SystemInfoGrid(this.items, {super.key});

  @override
  Widget build(BuildContext context) {
    final extra = Theme.of(context).extension<ExtraTokens>()!;
    return Column(
      children: items
          .map(
            (e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 84,
                    child: Text(
                      e.$1,
                      style: TextStyle(
                        fontSize: 13,
                        color: extra.mutedForeground,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      e.$2,
                      style: const TextStyle(fontSize: 13),
                      softWrap: true,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
