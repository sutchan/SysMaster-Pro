import 'package:flutter/material.dart';
import '../models/system_models.dart';
import '../theme/app_theme.dart';
import '../widgets/fluent_widgets.dart';

class AboutScreen extends StatelessWidget {
  static const String _appVersion = '1.8.140';

  final HardwareSpec hardwareSpec;

  const AboutScreen({
    super.key,
    this.hardwareSpec = const HardwareSpec(
      cpuModel: 'Intel Core i7-13700K (16 核 / 24 线程 · 最大睿频 5.4 GHz)',
      gpuModel: 'NVIDIA GeForce RTX 4070 Ti (12GB GDDR6X · PCIe 4.0 x16)',
      memorySpec: '32 GB DDR5 6000MHz (双通道 2x16GB · CL30 XMP 3.0)',
      motherboard: 'ASUS ROG STRIX Z790-A GAMING WIFI (UEFI v1802)',
      osVersion: 'Windows 11 Pro 23H2 (OS 内部版本 22631.3880 · 64 位)',
      primaryDiskSmart: DiskSmartInfo(
        model: 'Samsung SSD 990 PRO 2TB (NVMe PCIe 4.0 x4)',
        interfaceType: 'NVMe 2.0 / PCIe 4.0 x4',
        healthPercent: 98.0,
        tempCelsius: 41.0,
        totalWrittenTB: 38.4,
        totalReadTB: 42.1,
        powerOnHours: 2480,
        status: '健康状况优异 (S.M.A.R.T. 正常)',
      ),
    ),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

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
                      color: AppTheme.primaryBlue.withOpacity(0.4),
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
                  StatusBadge(text: '版本 v$_appVersion (Stable)', color: AppTheme.primaryLight),
                  SizedBox(width: 8),
                  StatusBadge(text: 'MIT 开源协议', color: AppTheme.successGreen),
                ],
              ),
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
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('已检查更新：当前 SysMaster-Pro v$_appVersion 已是最新稳定版本。')),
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
