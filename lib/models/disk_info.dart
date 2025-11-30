/// 文件名: disk_info.dart
/// 版本: 1.0.6
/// 更新日期: 2025-11-30
/// 描述: 磁盘信息模型，用于存储磁盘空间相关信息
/// 作者: Sut

/// 磁盘信息模型
class DiskInfo {
  final String deviceId;
  final String volumeName;
  final int totalSize;
  final int freeSpace;
  final int usedSpace;
  
  /// 已用空间百分比
  double get usedPercent => totalSize > 0 ? (usedSpace / totalSize) * 100 : 0.0;
  
  /// 可用空间百分比
  double get freePercent => totalSize > 0 ? (freeSpace / totalSize) * 100 : 0.0;
  
  DiskInfo({
    required this.deviceId,
    required this.volumeName,
    required this.totalSize,
    required this.freeSpace,
    required this.usedSpace,
  });
  
  /// 将字节转换为可读的大小格式
  static String formatSize(int bytes) {
    if (bytes == 0) return '0 B';
    
    final units = ['B', 'KB', 'MB', 'GB', 'TB'];
    int i = 0;
    double size = bytes.toDouble();
    
    while (size >= 1024 && i < units.length - 1) {
      size /= 1024;
      i++;
    }
    
    return '${size.toStringAsFixed(1)} ${units[i]}';
  }
  
  @override
  String toString() {
    return 'DiskInfo{deviceId: $deviceId, volumeName: $volumeName, totalSize: $totalSize, freeSpace: $freeSpace, usedSpace: $usedSpace}';
  }
}
