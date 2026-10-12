import 'package:flutter/material.dart';
import '../models/system_models.dart';
import '../theme/app_theme.dart';
import '../widgets/fluent_widgets.dart';
import '../services/hardware_service.dart';
import '../services/platform_call_result.dart';

class AboutScreen extends StatefulWidget {
  static const String _appVersion = '1.8.160';

  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  HardwareSpec hardwareSpec = HardwareService.fallback;

  /// T-19：采集三态。`null` 表示仍在加载；非空即携带失败/退化原因，
  /// 必须让「占位数据」在 UI 上可见——否则用户会把演示数据误当本机实测值。
  PlatformCallResult<HardwareSpec>? _hardwareResult;

  @override
  void initState() {
    super.initState();
    _loadHardware();
  }

  Future<void> _loadHardware() async {
    final PlatformCallResult<HardwareSpec> result = await HardwareService.collect();
    if (!mounted) return;
    setState(() {
      _hardwareResult = result;
      // failed 时仍渲染占位值，但配合下方警示条，绝不静默冒充实测。
      hardwareSpec = result.value ?? HardwareService.fallback;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final PlatformCallResult<HardwareSpec>? result = _hardwareResult;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.primaryBlue, AppTheme.accentIndigo],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(Icons.shield, size: 36, color: Colors.white),
              ),
              const SizedBox(height: 14),
              const Text(
                'SysMaster Pro',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: -0.5),
              ),
              const SizedBox(height: 4),
              const Text(
                'Windows 10 / 11 专业级系统优化、存储透视与性能监控套件',
                style: TextStyle(fontSize: 13, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  StatusBadge(text: '版本 v${AboutScreen._appVersion} (Stable)', color: AppTheme.primaryLight),
                  SizedBox(width: 8),
                  StatusBadge(text: 'MIT 开源协议', color: AppTheme.successGreen),
                ],
              ),

              // T-19：采集失败 / 部分退化的显式警示。缺失此条即回到「静默回退
              // 占位数据」反模式——用户无从分辨看到的是实测值还是演示数据。
              if (result != null && result.needsUserWarning) ...[
                const SizedBox(height: 14),
                _buildCollectionWarning(context, result),
              ],
              const SizedBox(height: 20),

              // 硬件配置与传感器详情卡片
              GlassCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.computer, size: 18, color: AppTheme.accentCyan),
                        SizedBox(width: 8),
                        Text('宿主机硬件规格透视', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(context, '处理器 (CPU)', hardwareSpec.cpuModel),
                    _buildInfoRow(context, '独立显卡 (GPU)', hardwareSpec.gpuModel),
                    _buildInfoRow(context, '物理内存 (RAM)', hardwareSpec.memorySpec),
                    _buildInfoRow(context, '主板与固件', hardwareSpec.motherboard),
                    _buildInfoRow(context, '操作系统', hardwareSpec.osVersion),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // SSD S.M.A.R.T. 健康状况卡片
              GlassCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.health_and_safety, size: 18, color: AppTheme.successGreen),
                            SizedBox(width: 8),
                            Text('系统主盘 S.M.A.R.T. 寿命与健康度', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        StatusBadge(
                          text: '剩余寿命 ${hardwareSpec.primaryDiskSmart.healthPercent.toInt()}%',
                          color: AppTheme.successGreen,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(context, '驱动器型号', hardwareSpec.primaryDiskSmart.model),
                    _buildInfoRow(context, '总线接口协议', hardwareSpec.primaryDiskSmart.interfaceType),
                    _buildInfoRow(context, '累计写入 (TBW)', '${hardwareSpec.primaryDiskSmart.totalWrittenTB} TB · 累计读取: ${hardwareSpec.primaryDiskSmart.totalReadTB} TB'),
                    _buildInfoRow(context, '通电时间与温度', '${hardwareSpec.primaryDiskSmart.powerOnHours} 小时 · 当前温度: ${hardwareSpec.primaryDiskSmart.tempCelsius.toInt()}°C (正常)'),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 架构与安全理念
              GlassCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.verified_user, size: 18, color: AppTheme.primaryLight),
                        SizedBox(width: 8),
                        Text('设计理念与安全保障', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'SysMaster-Pro 严格遵循 Windows 最佳工程实践与安全规范。所有清理操作均对系统核心文件进行防误删白名单校验；提供简单版与专家版双界面模式，兼顾普通用户的一键维护与高级极客的底层微调需求。',
                      style: TextStyle(fontSize: 13, height: 1.5, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      // T-20：旧实现无条件弹「已是最新稳定版本」——从未访问
                      // 任何更新源，属于凭空断言。如实说明尚未接入。
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('在线更新检查尚未接入（未配置更新源），'
                              '当前版本信息来自本地构建常量'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('检查软件更新'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryBlue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                '© 2026 SysMaster-Pro Contributors. All rights reserved.',
                style: TextStyle(fontSize: 11, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 采集状态警示条（T-19）。
  ///
  /// `failed` 用红色警示（完全没读到数据），`fallback` 用琥珀色警示
  /// （部分字段是占位值），`ok` 返回空Widget 不占位。
  Widget _buildCollectionWarning(BuildContext context, PlatformCallResult<HardwareSpec> result) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final bool failed = result.isFailed;
    final Color accent = failed ? AppTheme.dangerRose : AppTheme.warningAmber;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isDark ? 0.14 : 0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accent.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(failed ? Icons.error_outline : Icons.warning_amber_rounded, size: 18, color: accent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  failed ? '硬件信息采集失败' : '部分硬件信息未能实测',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: accent),
                ),
                const SizedBox(height: 4),
                Text(result.message, style: const TextStyle(fontSize: 12, height: 1.4)),
                if (!failed) ...[
                  const SizedBox(height: 4),
                  Text(
                    '上述字段的数值来自内置演示数据，不可用于判断本机实际配置或硬盘健康状况。',
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.4,
                      color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _loadHardware,
                  icon: const Icon(Icons.refresh, size: 14),
                  label: const Text('重新采集'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: isDark ? AppTheme.darkTextMuted : AppTheme.lightTextMuted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, fontFamily: 'monospace'),
            ),
          ),
        ],
      ),
    );
  }
}
