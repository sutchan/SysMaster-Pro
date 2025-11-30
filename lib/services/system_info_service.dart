/// : system_info_service.dart
/// : 1.0.8
/// : 2025-12-01
/// : 
/// : Sut

import '../models/disk_info.dart';

/// 
class SystemInfoService {
  /// 
  Future<Map<String, dynamic>> getSystemOverview() async {
    // 
    await Future.delayed(const Duration(seconds: 1));
    
    return {
      'osName': 'Windows 11',
      'osVersion': '23H2',
      'architecture': 'x64',
      'uptime': '2h 30m',
    };
  }
  
  /// 
  Future<List<DiskInfo>> getDisks() async {
    // 
    await Future.delayed(const Duration(seconds: 1));
    
    // 
    return [
      DiskInfo(
        driveLetter: 'C:',
        name: '',
        fileSystem: 'NTFS',
        totalSize: 512 * 1024 * 1024 * 1024, // 512GB
        usedSize: 256 * 1024 * 1024 * 1024, // 256GB used
        freeSize: 256 * 1024 * 1024 * 1024, // 256GB free
      ),
      DiskInfo(
        driveLetter: 'D:',
        name: '',
        fileSystem: 'NTFS',
        totalSize: 1024 * 1024 * 1024 * 1024, // 1TB
        usedSize: 512 * 1024 * 1024 * 1024, // 512GB used
        freeSize: 512 * 1024 * 1024 * 1024, // 512GB free
      ),
    ];
  }
  
  /// 
  Future<Map<String, dynamic>> getSystemHealth() async {
    // 
    await Future.delayed(const Duration(seconds: 1));
    
    return {
      'cpuTemperature': 45.5,
      'cpuTemperatureStatus': 'normal',
      'fanSpeed': 1500,
      'fanSpeedStatus': 'normal',
      'batteryStatus': 'charging',
      'batteryLevel': 85,
    };
  }
  
  /// 
  Future<DateTime> getBootTime() async {
    // 
    await Future.delayed(const Duration(seconds: 1));
    
    return DateTime.now().subtract(const Duration(hours: 2, minutes: 30));
  }
  
  /// 
  Future<Duration> getUptime() async {
    // 
    await Future.delayed(const Duration(seconds: 1));
    
    return const Duration(hours: 2, minutes: 30);
  }
}