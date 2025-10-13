import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../modules/log_manager.dart';

/// 版本管理工具类，负责应用版本信息管理和版本更新检查
class VersionManager {
  // 应用当前版本信息
  static const String currentVersion = '1.0.0';
  static const String appName = 'SysMaster Pro';
  static const String author = 'SutChan';
  
  // 版本比较常量
  static const int versionEqual = 0;
  static const int versionNewer = 1;
  static const int versionOlder = -1;
  
  // 版本更新检查相关
  static const String versionCheckUrl = 'https://api.example.com/check_version'; // 示例URL
  
  /// 检查是否有新版本更新
  /// 返回null表示检查失败，返回Map包含新版本信息
  static Future<Map<String, dynamic>?> checkForUpdates() async {
    try {
      LogManager.logInfo('开始检查应用更新', 'VersionManager');
      
      // 构建请求参数
      final requestBody = {
        'app_name': appName,
        'current_version': currentVersion,
        'platform': Platform.operatingSystem,
        'platform_version': Platform.operatingSystemVersion,
      };
      
      // 发送版本检查请求
      final response = await http.post(
        Uri.parse(versionCheckUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      ).timeout(Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final updateInfo = jsonDecode(response.body) as Map<String, dynamic>;
        
        // 验证响应数据
        if (updateInfo.containsKey('has_update') && updateInfo['has_update'] is bool) {
          if (updateInfo['has_update']) {
            LogManager.logInfo('发现新版本: ${updateInfo['version'] ?? '未知'}', 'VersionManager');
            return updateInfo;
          } else {
            LogManager.logInfo('当前已是最新版本', 'VersionManager');
            return null;
          }
        }
      } else {
        LogManager.logWarning('版本检查请求失败，状态码: ${response.statusCode}', 'VersionManager');
      }
    } catch (e) {
      LogManager.logError('检查应用更新时发生错误: $e', 'VersionManager');
    }
    
    return null;
  }
  
  /// 比较两个版本号
  /// 返回versionEqual(0)表示版本相等，versionNewer(1)表示version1较新，versionOlder(-1)表示version1较旧
  static int compareVersions(String version1, String version2) {
    try {
      // 将版本号拆分为数字部分
      final parts1 = version1.split('.').map((part) => int.tryParse(part) ?? 0).toList();
      final parts2 = version2.split('.').map((part) => int.tryParse(part) ?? 0).toList();
      
      // 补齐长度
      final maxLength = parts1.length > parts2.length ? parts1.length : parts2.length;
      while (parts1.length < maxLength) {
        parts1.add(0);
      }
      while (parts2.length < maxLength) {
        parts2.add(0);
      }
      
      // 逐部分比较
      for (int i = 0; i < maxLength; i++) {
        if (parts1[i] > parts2[i]) {
          return versionNewer;
        } else if (parts1[i] < parts2[i]) {
          return versionOlder;
        }
      }
      
      return versionEqual;
    } catch (e) {
      LogManager.logError('比较版本号时发生错误: $e', 'VersionManager');
      return versionEqual;
    }
  }
  
  /// 检查给定版本是否比当前版本新
  static bool isNewerVersion(String version) {
    return compareVersions(version, currentVersion) == versionNewer;
  }
  
  /// 解析版本号字符串，提取主要、次要和补丁版本号
  static Map<String, int> parseVersionString(String version) {
    try {
      final parts = version.split('.').map((part) => int.tryParse(part) ?? 0).toList();
      
      return {
        'major': parts.isNotEmpty ? parts[0] : 0,
        'minor': parts.length > 1 ? parts[1] : 0,
        'patch': parts.length > 2 ? parts[2] : 0,
      };
    } catch (e) {
      LogManager.logError('解析版本号时发生错误: $e', 'VersionManager');
      return {'major': 0, 'minor': 0, 'patch': 0};
    }
  }
  
  /// 获取应用的完整版本信息
  static Map<String, String> getAppVersionInfo() {
    return {
      'appName': appName,
      'version': currentVersion,
      'author': author,
      'platform': Platform.operatingSystem,
      'platformVersion': Platform.operatingSystemVersion,
      'dartVersion': Platform.version,
    };
  }
  
  /// 格式化版本信息为可读字符串
  static String formatVersionInfo(Map<String, String> versionInfo) {
    return '''$appName v${versionInfo['version']}\n作者: ${versionInfo['author']}\n运行平台: ${versionInfo['platform']} (${versionInfo['platformVersion']})\nDart版本: ${versionInfo['dartVersion']}''';
  }
  
  /// 生成新版本号（自动升级子版本号）
  static String generateNewVersion(String currentVersion, {bool incrementMajor = false, bool incrementMinor = false, bool incrementPatch = true}) {
    try {
      final versionParts = parseVersionString(currentVersion);
      
      if (incrementMajor) {
        versionParts['major'] = versionParts['major']! + 1;
        versionParts['minor'] = 0;
        versionParts['patch'] = 0;
      } else if (incrementMinor) {
        versionParts['minor'] = versionParts['minor']! + 1;
        versionParts['patch'] = 0;
      } else if (incrementPatch) {
        versionParts['patch'] = versionParts['patch']! + 1;
      }
      
      return '${versionParts['major']}.${versionParts['minor']}.${versionParts['patch']}';
    } catch (e) {
      LogManager.logError('生成新版本号时发生错误: $e', 'VersionManager');
      return currentVersion;
    }
  }
  
  /// 自动升级子版本号（默认行为）
  static String incrementMinorVersion(String currentVersion) {
    return generateNewVersion(currentVersion, incrementMinor: true);
  }
  
  /// 自动升级补丁版本号
  static String incrementPatchVersion(String currentVersion) {
    return generateNewVersion(currentVersion);
  }
  
  /// 检查应用文件版本一致性
  static Future<bool> checkFilesVersionConsistency() async {
    try {
      LogManager.logInfo('检查文件版本一致性', 'VersionManager');
      
      // 这里应该实现检查关键文件的版本信息是否一致的逻辑
      // 例如：检查pubspec.yaml、main.dart等文件中的版本信息是否与当前版本一致
      
      // 检查pubspec.yaml文件
      final pubspecFile = File('pubspec.yaml');
      if (await pubspecFile.exists()) {
        final pubspecContent = await pubspecFile.readAsString();
        final versionMatch = RegExp(r'version:\s+(\\S+)').firstMatch(pubspecContent);
        
        if (versionMatch != null) {
          final pubspecVersion = versionMatch.group(1)!;
          if (compareVersions(pubspecVersion, currentVersion) != versionEqual) {
            LogManager.logWarning('pubspec.yaml中的版本与代码中的版本不一致: $pubspecVersion vs $currentVersion', 'VersionManager');
            return false;
          }
        }
      }
      
      // 检查其他关键文件...
      
      LogManager.logInfo('文件版本一致性检查通过', 'VersionManager');
      return true;
    } catch (e) {
      LogManager.logError('检查文件版本一致性时发生错误: $e', 'VersionManager');
      return false;
    }
  }
  
  /// 同步所有代码文件的版本号
  static Future<bool> syncAllFilesVersion() async {
    try {
      LogManager.logInfo('开始同步所有代码文件的版本号', 'VersionManager');
      
      // 这里应该实现同步所有代码文件版本号的逻辑
      // 例如：更新pubspec.yaml、main.dart等文件中的版本信息
      
      // 更新pubspec.yaml文件
      final pubspecFile = File('pubspec.yaml');
      if (await pubspecFile.exists()) {
        final pubspecContent = await pubspecFile.readAsString();
        final updatedContent = pubspecContent.replaceAllMapped(
          RegExp(r'version:\s+(\\S+)'),
          (match) => 'version: $currentVersion'
        );
        
        if (pubspecContent != updatedContent) {
          await pubspecFile.writeAsString(updatedContent);
          LogManager.logInfo('已更新pubspec.yaml文件的版本号', 'VersionManager');
        }
      }
      
      // 更新其他关键文件...
      
      LogManager.logInfo('所有代码文件版本号同步完成', 'VersionManager');
      return true;
    } catch (e) {
      LogManager.logError('同步文件版本号时发生错误: $e', 'VersionManager');
      return false;
    }
  }
  
  /// 获取版本更新历史记录
  static Future<List<Map<String, dynamic>>> getUpdateHistory() async {
    final updateHistory = <Map<String, dynamic>>[];
    
    try {
      // 这里应该实现从本地存储或远程服务器获取更新历史的逻辑
      // 这里提供一个示例的更新历史
      updateHistory.addAll([
        {
          'version': '1.0.0',
          'date': '2023-07-15',
          'changes': [
            '初始版本发布',
            '系统监控功能',
            '内存清理优化',
            '进程管理功能'
          ]
        },
        {
          'version': '1.0.1',
          'date': '2023-07-20',
          'changes': [
            '修复了系统监控中的内存泄漏问题',
            '优化了进程管理的性能',
            '改进了日志系统'
          ]
        },
        {
          'version': '1.1.0',
          'date': '2023-08-05',
          'changes': [
            '增加了系统优化功能',
            '添加了配置管理模块',
            '改进了用户界面',
            '增强了安全性'
          ]
        }
      ]);
      
      LogManager.logInfo('获取更新历史记录成功', 'VersionManager');
    } catch (e) {
      LogManager.logError('获取更新历史记录时发生错误: $e', 'VersionManager');
    }
    
    return updateHistory;
  }
  
  /// 生成版本更新日志
  static Future<String> generateUpdateLog(String fromVersion, String toVersion) async {
    try {
      LogManager.logInfo('生成从 $fromVersion 到 $toVersion 的更新日志', 'VersionManager');
      
      // 获取更新历史
      final updateHistory = await getUpdateHistory();
      
      // 过滤出需要的版本更新记录
      final filteredHistory = <Map<String, dynamic>>[];
      
      for (final record in updateHistory) {
        final recordVersion = record['version'] as String;
        
        // 检查版本是否在指定范围内
          if ((compareVersions(recordVersion, fromVersion) == versionNewer || compareVersions(recordVersion, fromVersion) == versionEqual) && 
              (compareVersions(recordVersion, toVersion) == versionOlder || compareVersions(recordVersion, toVersion) == versionEqual)) {
          filteredHistory.add(record);
        }
      }
      
      // 生成更新日志
      final buffer = StringBuffer();
      buffer.writeln('版本更新日志: $fromVersion -> $toVersion\n');
      
      for (final record in filteredHistory) {
        buffer.writeln('版本 ${record['version']} (${record['date']}):');
        
        final changes = record['changes'] as List;
        for (final change in changes) {
          buffer.writeln('  • $change');
        }
        
        buffer.writeln();
      }
      
      LogManager.logInfo('更新日志生成完成', 'VersionManager');
      return buffer.toString();
    } catch (e) {
      LogManager.logError('生成更新日志时发生错误: $e', 'VersionManager');
      return '生成更新日志失败: $e';
    }
  }
}