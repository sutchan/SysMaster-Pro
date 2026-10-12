import 'package:flutter/material.dart';
import '../models/system_models.dart';
import '../theme/app_theme.dart';
import '../widgets/fluent_widgets.dart';
import '../widgets/unwired_feature_notice.dart';

class SettingsScreen extends StatelessWidget {
  final AppThemeMode themeMode;
  final UiMode uiMode;
  final int refreshIntervalSec;
  final bool autoStartWithWindows;
  final bool minimizeToTray;
  final bool confirmBeforeClean;
  final Function(AppThemeMode) onThemeChanged;
  final Function(UiMode) onUiModeChanged;
  final Function(int) onRefreshIntervalChanged;
  final Function(bool) onAutoStartChanged;
  final Function(bool) onMinimizeToTrayChanged;
  final Function(bool) onConfirmBeforeCleanChanged;

  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.uiMode,
    required this.refreshIntervalSec,
    required this.autoStartWithWindows,
    required this.minimizeToTray,
    required this.confirmBeforeClean,
    required this.onThemeChanged,
    required this.onUiModeChanged,
    required this.onRefreshIntervalChanged,
    required this.onAutoStartChanged,
    required this.onMinimizeToTrayChanged,
    required this.onConfirmBeforeCleanChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 界面模式设置 (简单版 vs 专家版)
          const Text('界面模式与显示偏好', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.dashboard_customize, size: 20, color: AppTheme.primaryLight),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('界面模式 (UI Mode)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          Text('简单版仅保留核心高频清理与监控，专家版开放所有系统底层管理工具', style: TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                    SegmentedButton<UiMode>(
                      segments: const [
                        ButtonSegment(value: UiMode.simple, label: Text('简单版'), icon: Icon(Icons.speed, size: 14)),
                        ButtonSegment(value: UiMode.expert, label: Text('专家版'), icon: Icon(Icons.precision_manufacturing, size: 14)),
                      ],
                      selected: {uiMode},
                      onSelectionChanged: (set) => onUiModeChanged(set.first),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    const Icon(Icons.palette, size: 20, color: AppTheme.accentIndigo),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('外观主题', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          Text('支持深色 (Fluent Dark)、浅色 (Light) 及高对比度模式', style: TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                    SegmentedButton<AppThemeMode>(
                      segments: const [
                        ButtonSegment(value: AppThemeMode.dark, label: Text('深色')),
                        ButtonSegment(value: AppThemeMode.light, label: Text('浅色')),
                        ButtonSegment(value: AppThemeMode.highContrast, label: Text('高对比')),
                      ],
                      selected: {themeMode},
                      onSelectionChanged: (set) => onThemeChanged(set.first),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 本轮审查修复：**三个开关都是「死开关」**。
          //
          // 原实现把「开机自启 / 最小化到托盘 / 清理前二次确认」渲染成
          // 可用的Switch，副文本还断言真实行为（「开机即时进行后台静默
          // 健康监控」「保持后台守护运行」）。但 grep 全库确认：这三个值
          // 只在 `main.dart` 的 State 字段 ↔ 本页之间来回传递，
          // **没有任何消费点**：
          // - `autoStartWithWindows` 未写任何注册表 Run 键，重启后失效；
          // - `minimizeToTray` 未挂接 `window_manager` 之类的托盘能力，
          //   点关闭按钮走的是默认行为（结束进程）；
          // - `confirmBeforeClean` 未被 `CleanerScreen` 的任何确认弹窗读取。
          // ⇒ 用户拨动开关会得到「设置已生效」的错觉，而实际什么都没发生。
          //
          // 这与已治理的「虚假成功提示」同源：**UI 断言了一个不存在的后果**。
          // 本工具不写注册表、也无托盘能力，故如实标注未接入（不删开关，
          // 保留产品入口与既有视觉契约）。
          const UnwiredFeatureNotice(
            title: '以下三个开关尚未接入真实实现',
            detail: '「开机随 Windows 自动启动」需写入注册表 Run 键、'
                '「最小化到系统托盘」需接入窗口托盘能力、'
                '「清理前二次确认」需被清理流程实际读取。'
                '当前三者仅在本页切换状态，不会改变系统行为，也不会被记住'
                '（关闭应用后回到默认值）。',
          ),
          const SizedBox(height: 20),

          // 性能监控与刷新参数
          const Text('性能监控与常规设置', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.refresh, size: 20, color: AppTheme.accentCyan),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('性能数据采样刷新周期', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          Text('降低刷新频率可进一步降低本工具对 CPU 的微弱占用', style: TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                    DropdownButton<int>(
                      value: refreshIntervalSec,
                      underline: const SizedBox(),
                      items: const [
                        DropdownMenuItem(value: 1, child: Text('1 秒 (实时精细)')),
                        DropdownMenuItem(value: 2, child: Text('2 秒 (推荐默认)')),
                        DropdownMenuItem(value: 5, child: Text('5 秒 (节能模式)')),
                      ],
                      onChanged: (val) {
                        if (val != null) onRefreshIntervalChanged(val);
                      },
                    ),
                  ],
                ),
                const Divider(height: 24),
                SwitchListTile(
                  title: const Text('开机随 Windows 自动后台启动', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  subtitle: const Text('开机即时进行后台静默健康监控', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  value: autoStartWithWindows,
                  activeThumbColor: AppTheme.primaryBlue,
                  onChanged: onAutoStartChanged,
                  contentPadding: EdgeInsets.zero,
                ),
                const Divider(height: 16),
                SwitchListTile(
                  title: const Text('关闭主窗口时最小化到系统托盘', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  subtitle: const Text('保持后台守护运行，不退出进程', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  value: minimizeToTray,
                  activeThumbColor: AppTheme.primaryBlue,
                  onChanged: onMinimizeToTrayChanged,
                  contentPadding: EdgeInsets.zero,
                ),
                const Divider(height: 16),
                SwitchListTile(
                  title: const Text('执行垃圾清理前弹出二次确认', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  subtitle: const Text('防止误删除选中的重要临时文件或下载包', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  value: confirmBeforeClean,
                  activeThumbColor: AppTheme.primaryBlue,
                  onChanged: onConfirmBeforeCleanChanged,
                  contentPadding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
