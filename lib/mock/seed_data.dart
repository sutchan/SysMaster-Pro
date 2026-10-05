// lib/mock/seed_data.dart v1.8.154
// 应用初始演示数据（单一来源）。原散落于 main.dart 的 _initData，
// 现集中于此，避免与 server/mock、site/app.js 之外的第三处重复心智负担。

import 'package:flutter/material.dart';
import '../models/system_models.dart';

/// 聚合所有种子列表，供 Shell 在 initState 中一次性赋值。
class SeedData {
  final List<CleanCategory> cleanCategories;
  final List<LargeFileItem> largeFiles;
  final List<ProcessItem> processes;
  final List<StartupItem> startupItems;
  final List<NetworkAppUsage> networkApps;
  final List<NetworkConnection> connections;
  final List<OptimizationItem> optimizations;
  final List<LogRecord> logs;
  final List<MaintenanceTask> tasks;

  const SeedData({
    required this.cleanCategories,
    required this.largeFiles,
    required this.processes,
    required this.startupItems,
    required this.networkApps,
    required this.connections,
    required this.optimizations,
    required this.logs,
    required this.tasks,
  });
}

SeedData buildSeedData() {
  return SeedData(
    cleanCategories: [
      CleanCategory(id: 'c1', title: '系统临时文件 (Temp)', description: 'Windows 核心与用户临时生成的临时缓存文件', icon: Icons.folder_zip, sizeMB: 4250.0, fileCount: 1280),
      CleanCategory(id: 'c2', title: '浏览器缓存与历史数据', description: 'Chrome / Edge / Firefox 渲染图片缓存与离线数据', icon: Icons.public, sizeMB: 3120.0, fileCount: 8430),
      CleanCategory(id: 'c3', title: 'Windows 更新历史备份包', description: '过期的 Windows Update 安装备份与补丁补全包', icon: Icons.system_update_alt, sizeMB: 3800.0, fileCount: 45),
      CleanCategory(id: 'c4', title: '回收站残留文件', description: '各本地磁盘分区回收站中尚未清空的文件', icon: Icons.delete_outline, sizeMB: 2450.0, fileCount: 38),
      CleanCategory(id: 'c5', title: '第三方应用程序日志与 Dump', description: '应用崩溃转储文件与调试运行时日志', icon: Icons.insert_drive_file, sizeMB: 1180.0, fileCount: 420),
    ],
    largeFiles: [
      LargeFileItem(name: 'Ubuntu_22.04_x86_64.iso', path: 'C:\\Users\\User\\Downloads\\Ubuntu_22.04_x86_64.iso', sizeGB: 4.65, category: '虚拟机/镜像', lastModified: DateTime.now().subtract(const Duration(days: 42))),
      LargeFileItem(name: 'Docker_Desktop_data.vhdx', path: 'C:\\Users\\User\\AppData\\Local\\Docker\\wsl\\data\\ext4.vhdx', sizeGB: 18.20, category: '虚拟机/镜像', lastModified: DateTime.now().subtract(const Duration(days: 2))),
      LargeFileItem(name: 'Visual_Studio_2026_Enterprise_offline.cab', path: 'C:\\ProgramData\\Package Cache\\VS2026.cab', sizeGB: 6.80, category: '安装包', lastModified: DateTime.now().subtract(const Duration(days: 80))),
      LargeFileItem(name: 'Gameplay_Recording_4K_60FPS.mp4', path: 'C:\\Users\\User\\Videos\\Captures\\Gameplay_2026.mp4', sizeGB: 12.40, category: '视频媒体', lastModified: DateTime.now().subtract(const Duration(days: 15))),
      LargeFileItem(name: 'Node_modules_cache_archive.tar', path: 'C:\\Users\\User\\.npm\\_cacache\\archive.tar', sizeGB: 3.10, category: '数据库缓存', lastModified: DateTime.now().subtract(const Duration(days: 60))),
    ],
    processes: [
      ProcessItem(pid: 10420, name: 'Google Chrome', user: 'User', cpu: 14.2, memoryMB: 1840.0, diskMBs: 4.8, status: 'Running', risk: RiskLevel.safe, description: '多标签页网络浏览器'),
      ProcessItem(pid: 8422, name: 'Visual Studio Code', user: 'User', cpu: 6.5, memoryMB: 920.0, diskMBs: 1.2, status: 'Running', risk: RiskLevel.safe, description: '代码编辑器主进程'),
      ProcessItem(pid: 3110, name: 'Docker Desktop Engine', user: 'SYSTEM', cpu: 4.8, memoryMB: 2450.0, diskMBs: 8.4, status: 'Running', risk: RiskLevel.safe, description: '容器化虚拟机服务'),
      ProcessItem(pid: 1024, name: 'SysMaster-Pro Core', user: 'SYSTEM/Admin', cpu: 1.1, memoryMB: 112.0, diskMBs: 0.2, status: 'Running', risk: RiskLevel.systemCore, description: '系统监控与优化核心引擎', isSystemCore: true),
      ProcessItem(pid: 5890, name: 'Windows Explorer (explorer.exe)', user: 'User', cpu: 0.8, memoryMB: 280.0, diskMBs: 0.4, status: 'Running', risk: RiskLevel.systemCore, description: '文件资源管理器与桌面外壳', isSystemCore: true),
      ProcessItem(pid: 7412, name: 'Desktop Window Manager (dwm.exe)', user: 'DWM-1', cpu: 2.4, memoryMB: 195.0, diskMBs: 0.0, status: 'Running', risk: RiskLevel.systemCore, description: 'DirectX 窗口图层合成器', isSystemCore: true),
      ProcessItem(pid: 4120, name: 'Microsoft Teams', user: 'User', cpu: 3.2, memoryMB: 680.0, diskMBs: 0.6, status: 'Running', risk: RiskLevel.safe, description: '团队通讯协作客户端'),
      ProcessItem(pid: 9110, name: 'Background Updater Helper', user: 'User', cpu: 0.2, memoryMB: 65.0, diskMBs: 0.0, status: 'Idle', risk: RiskLevel.warning, description: '第三方自动更新辅助进程'),
      ProcessItem(pid: 2380, name: 'Unverified Remote Service', user: 'User', cpu: 7.9, memoryMB: 480.0, diskMBs: 11.2, status: 'Running', risk: RiskLevel.high, description: '未签名的后台连接服务'),
    ],
    startupItems: [
      StartupItem(id: 's1', name: 'Microsoft OneDrive', publisher: 'Microsoft Corporation', path: 'C:\\Program Files\\Microsoft OneDrive\\OneDrive.exe', type: '注册表启动项', impact: '中', bootDelaySeconds: 1.4, isEnabled: true),
      StartupItem(id: 's2', name: 'Steam 客户端', publisher: 'Valve Corp', path: 'C:\\Program Files (x86)\\Steam\\steam.exe', type: '注册表启动项', impact: '高', bootDelaySeconds: 2.8, isEnabled: true),
      StartupItem(id: 's3', name: 'Spotify 音乐', publisher: 'Spotify AB', path: 'C:\\Users\\User\\AppData\\Roaming\\Spotify\\Spotify.exe', type: '注册表启动项', impact: '高', bootDelaySeconds: 2.2, isEnabled: true),
      StartupItem(id: 's4', name: 'Docker Desktop Engine Service', publisher: 'Docker Inc.', path: 'C:\\Program Files\\Docker\\Docker\\com.docker.service', type: 'Windows 服务', impact: '高', bootDelaySeconds: 4.1, isEnabled: false),
      StartupItem(id: 's5', name: 'NVIDIA Display Container', publisher: 'NVIDIA Corporation', path: 'C:\\Program Files\\NVIDIA Corporation\\Display\\nvtray.exe', type: 'Windows 服务', impact: '低', bootDelaySeconds: 0.4, isEnabled: true),
      StartupItem(id: 's6', name: 'Windows Defender 定时快速巡检', publisher: 'Microsoft Corporation', path: 'Microsoft\\Windows\\Windows Defender\\Scan', type: '计划任务', impact: '低', bootDelaySeconds: 0.5, isEnabled: true),
    ],
    networkApps: [
      NetworkAppUsage(appName: 'Google Chrome (浏览器)', icon: 'chrome', downloadMB: 4850.2, uploadMB: 342.0, currentSpeedMBs: 2.45),
      NetworkAppUsage(appName: 'Visual Studio Code', icon: 'vscode', downloadMB: 840.5, uploadMB: 120.4, currentSpeedMBs: 0.28),
      NetworkAppUsage(appName: 'Steam 游戏更新服务', icon: 'steam', downloadMB: 12400.0, uploadMB: 65.0, currentSpeedMBs: 0.0),
      NetworkAppUsage(appName: 'Windows Update 服务', icon: 'windows', downloadMB: 2150.0, uploadMB: 45.0, currentSpeedMBs: 0.85),
      NetworkAppUsage(appName: 'SysMaster-Pro 云端特征库', icon: 'shield', downloadMB: 14.5, uploadMB: 2.1, currentSpeedMBs: 0.02),
    ],
    connections: [
      NetworkConnection(protocol: 'TCP', localAddress: '192.168.1.108:54210', remoteAddress: '142.250.207.46:443 (Google)', state: 'ESTABLISHED', processName: 'chrome.exe', pid: 10420),
      NetworkConnection(protocol: 'TCP', localAddress: '192.168.1.108:56312', remoteAddress: '20.198.118.224:443 (Microsoft)', state: 'ESTABLISHED', processName: 'Teams.exe', pid: 4120),
      NetworkConnection(protocol: 'TCP', localAddress: '0.0.0.0:3000', remoteAddress: '0.0.0.0:*', state: 'LISTENING', processName: 'SysMaster.exe', pid: 1024),
      NetworkConnection(protocol: 'TCP', localAddress: '192.168.1.108:58922', remoteAddress: '162.159.130.233:443 (Cloudflare)', state: 'ESTABLISHED', processName: 'Code.exe', pid: 8422),
      NetworkConnection(protocol: 'UDP', localAddress: '0.0.0.0:5353', remoteAddress: '*:*', state: 'LISTENING', processName: 'svchost.exe', pid: 1420),
    ],
    optimizations: [
      OptimizationItem(id: 'o1', category: '内存与响应', title: '智能清理工作集与备用内存列表', description: '定期释放 Windows 缓存的待机列表 (Standby List)，为大型程序留出充足物理内存', gain: '立即可回收 1.5 - 3.5 GB 物理内存', isApplied: true, recommended: true),
      OptimizationItem(id: 'o2', category: '网络吞吐', title: '启用 TCP BBR / CUBIC 拥塞控制算法', description: '优化网络协议栈收发包调度策略，大幅降低网络高峰期抖动与延迟', gain: '网络带宽利用率提升 15% - 25%', isApplied: true, recommended: true),
      OptimizationItem(id: 'o3', category: '视觉与动效', title: '精简非核心窗口动画过渡', description: '保留核心毛玻璃亚克力效果的同时关闭菜单展开延迟与过渡阴影渲染', gain: '窗口开启响应速度提升约 30ms', isApplied: false, recommended: true),
      OptimizationItem(id: 'o4', category: '系统服务', title: '禁用 Windows 诊断遥测与多余排错收集', description: '关闭 Connected User Experiences and Telemetry 诊断追踪服务', gain: '减少后台磁盘 I/O 与 CPU 偶发占满', isApplied: true, recommended: true),
      OptimizationItem(id: 'o5', category: '系统服务', title: '优化 Superfetch / SysMain 预读机制', description: '针对 NVMe 固态硬盘调整应用预载逻辑，减轻写入磨损', gain: '降低 SSD 无效读写负载', isApplied: true, recommended: true),
      OptimizationItem(id: 'o6', category: '内存与响应', title: '开启 Windows 卓越性能电源计划 (Ultimate Performance)', description: '解除 CPU 核心停滞与省电降频策略，确保全核睿频持续响应', gain: '高负载计算场景性能稳定性提升 8%', isApplied: false, recommended: false),
    ],
    logs: [
      LogRecord(id: 'l1', timestamp: DateTime.now().subtract(const Duration(minutes: 32)), level: LogLevel.info, module: '内核引擎', message: 'SysMaster-Pro 内核引擎 v1.8 成功加载，Win32 驱动端口就绪'),
      LogRecord(id: 'l2', timestamp: DateTime.now().subtract(const Duration(minutes: 28)), level: LogLevel.success, module: '内存优化', message: '完成物理内存深度整理，成功回收 2.18 GB 备用工作集内存'),
      LogRecord(id: 'l3', timestamp: DateTime.now().subtract(const Duration(minutes: 15)), level: LogLevel.warning, module: '进程监控', message: '检测到 PID: 2380 存在突发网络上传峰值 (11.2 MB/s)，已标记安全关注'),
      LogRecord(id: 'l4', timestamp: DateTime.now().subtract(const Duration(minutes: 2)), level: LogLevel.success, module: '系统体检', message: '一键系统健康评分巡检完成，当前健康分: 88分 (状态优异)'),
    ],
    tasks: [
      MaintenanceTask(id: 't1', name: '每周 C 盘静默垃圾深度清理', schedule: '每周日 03:00 (空闲时)', lastRun: '2026-09-28 03:00', target: '系统临时文件、回收站、更新备份', isEnabled: true, action: MaintenanceAction.junkCleanup),
      MaintenanceTask(id: 't2', name: '每日内存碎片整理与待机释放', schedule: '每日 12:30 与 18:30', lastRun: '今日 12:30', target: '未激活应用物理内存工作集', isEnabled: true, action: MaintenanceAction.memoryTrim),
      MaintenanceTask(id: 't3', name: '开机自启项异常注入巡检', schedule: '每次 Windows 启动时', lastRun: '今日 08:15', target: '注册表 Run 键值与启动文件夹校验', isEnabled: true, action: MaintenanceAction.startupInspection),
      MaintenanceTask(id: 't4', name: '系统操作日志自动归档清理', schedule: '每月 1 日', lastRun: '2026-10-01 00:00', target: '超过 30 天的历史日志流水', isEnabled: false, action: MaintenanceAction.logArchive),
    ],
  );
}
