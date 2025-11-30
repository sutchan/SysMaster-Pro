/// 文件名: system_info_service.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-29
/// 作者: Sut
/// 描述: 系统信息服务类，用于获取系统概览数据

import 'dart:async';
import 'dart:io';
import '../modules/log_manager.dart';
import 'package:process_run/process_run.dart';

/// 系统信息服务类，用于获取系统概览数据
class SystemInfoService {
  /// 获取CPU使用率
  Future<double> getCpuUsage() async {
    try {
      // 使用wmic命令获取CPU使用率
      final result = await runExecutableArguments(
        'wmic',
        ['cpu', 'get', 'LoadPercentage', '/value'],
        runInShell: true,
      );
      
      final output = result.stdout.toString();
      final match = RegExp(r'LoadPercentage=(\d+)').firstMatch(output);
      if (match != null) {
        return double.parse(match.group(1)!);
      }
      return 0.0;
    } catch (e) {
      LogManager.logError('获取CPU使用率失败: $e', 'SystemInfoService');
      return 0.0;
    }
  }

  /// 获取内存使用情况
  Future<Map<String, dynamic>> getMemoryUsage() async {
    try {
      // 使用wmic命令获取内存信息
      final result = await runExecutableArguments(
        'wmic',
        ['OS', 'get', 'TotalVisibleMemorySize,FreePhysicalMemory', '/value'],
        runInShell: true,
      );
      
      final output = result.stdout.toString();
      final totalMatch = RegExp(r'TotalVisibleMemorySize=(\d+)').firstMatch(output);
      final freeMatch = RegExp(r'FreePhysicalMemory=(\d+)').firstMatch(output);
      
      if (totalMatch != null && freeMatch != null) {
        final total = int.parse(totalMatch.group(1)!);
        final free = int.parse(freeMatch.group(1)!);
        final used = total - free;
        final usedPercent = (used / total) * 100;
        
        return {
          'total': total,
          'free': free,
          'used': used,
          'usedPercent': usedPercent,
        };
      }
      return {
        'total': 0,
        'free': 0,
        'used': 0,
        'usedPercent': 0.0,
      };
    } catch (e) {
      LogManager.logError('获取内存使用情况失败: $e', 'SystemInfoService');
      return {
        'total': 0,
        'free': 0,
        'used': 0,
        'usedPercent': 0.0,
      };
    }
  }

  /// 获取磁盘使用情况
  Future<List<Map<String, dynamic>>> getDiskUsage() async {
    try {
      // 使用wmic命令获取磁盘信息
      final result = await runExecutableArguments(
        'wmic',
        ['logicaldisk', 'where', 'DriveType=3', 'get', 'DeviceID,Size,FreeSpace', '/value'],
        runInShell: true,
      );
      
      final output = result.stdout.toString();
      final disks = <Map<String, dynamic>>[];
      
      // 分割输出为多个磁盘信息
      final diskBlocks = output.split('\r\n\r\n');
      for (final block in diskBlocks) {
        if (block.isEmpty) continue;
        
        final deviceIdMatch = RegExp(r'DeviceID=(\w:)').firstMatch(block);
        final sizeMatch = RegExp(r'Size=(\d+)').firstMatch(block);
        final freeSpaceMatch = RegExp(r'FreeSpace=(\d+)').firstMatch(block);
        
        if (deviceIdMatch != null && sizeMatch != null && freeSpaceMatch != null) {
          final deviceId = deviceIdMatch.group(1)!;
          final size = int.parse(sizeMatch.group(1)!);
          final freeSpace = int.parse(freeSpaceMatch.group(1)!);
          final usedSpace = size - freeSpace;
          final usedPercent = (usedSpace / size) * 100;
          
          disks.add({
            'deviceId': deviceId,
            'size': size,
            'freeSpace': freeSpace,
            'usedSpace': usedSpace,
            'usedPercent': usedPercent,
          });
        }
      }
      
      return disks;
    } catch (e) {
      LogManager.logError('获取磁盘使用情况失败: $e', 'SystemInfoService');
      return [];
    }
  }

  /// 获取网络使用情况
  Future<Map<String, dynamic>> getNetworkUsage() async {
    try {
      // 使用netstat命令获取网络连接数
      final result = await runExecutableArguments(
        'netstat',
        ['-an'],
        runInShell: true,
      );
      
      final output = result.stdout.toString();
      final lines = output.split('\n');
      final connections = lines.where((line) => 
        line.contains('TCP') || line.contains('UDP')
      ).length;
      
      return {
        'connections': connections,
      };
    } catch (e) {
      LogManager.logError('获取网络使用情况失败: $e', 'SystemInfoService');
      return {
        'connections': 0,
      };
    }
  }

  /// 获取系统基本信息
  Future<Map<String, dynamic>> getSystemInfo() async {
    try {
      // 获取操作系统版本
      final osVersion = Platform.operatingSystemVersion;
      
      // 获取CPU型号
      final cpuResult = await runExecutableArguments(
        'wmic',
        ['cpu', 'get', 'Name', '/value'],
        runInShell: true,
      );
      final cpuOutput = cpuResult.stdout.toString();
      final cpuMatch = RegExp(r'Name=(.+)').firstMatch(cpuOutput);
      final cpuName = cpuMatch?.group(1)?.trim() ?? '未知';
      
      // 获取系统启动时间
      final uptimeResult = await runExecutableArguments(
        'net',
        ['statistics', 'server'],
        runInShell: true,
      );
      final uptimeOutput = uptimeResult.stdout.toString();
      final uptimeMatch = RegExp(r'Statistics since (.+)').firstMatch(uptimeOutput);
      final uptime = uptimeMatch?.group(1) ?? '未知';
      
      return {
        'osVersion': osVersion,
        'cpuName': cpuName,
        'uptime': uptime,
        'hostname': Platform.localHostname,
      };
    } catch (e) {
      LogManager.logError('获取系统基本信息失败: $e', 'SystemInfoService');
      return {
        'osVersion': '未知',
        'cpuName': '未知',
        'uptime': '未知',
        'hostname': Platform.localHostname,
      };
    }
  }

  /// 获取进程数量
  Future<int> getProcessCount() async {
    try {
      final result = await runExecutableArguments(
        'tasklist',
        [],
        runInShell: true,
      );
      
      final output = result.stdout.toString();
      final lines = output.split('\n');
      // 减去标题行和空行
      return lines.length - 4;
    } catch (e) {
      LogManager.logError('获取进程数量失败: $e', 'SystemInfoService');
      return 0;
    }
  }

  /// 获取实时系统概览数据
  Future<Map<String, dynamic>> getSystemOverview() async {
    final cpuUsage = await getCpuUsage();
    final memoryUsage = await getMemoryUsage();
    final diskUsage = await getDiskUsage();
    final networkUsage = await getNetworkUsage();
    final systemInfo = await getSystemInfo();
    final processCount = await getProcessCount();
    
    return {
      'cpuUsage': cpuUsage,
      'memoryUsage': memoryUsage,
      'diskUsage': diskUsage,
      'networkUsage': networkUsage,
      'systemInfo': systemInfo,
      'processCount': processCount,
    };
  }

  /// 监听系统概览数据变化
  Stream<Map<String, dynamic>> listenSystemOverview({
    Duration interval = const Duration(seconds: 1),
  }) {
    return Stream.periodic(interval, (_) async {
      return await getSystemOverview();
    }).asyncMap((event) => event);
  }
}