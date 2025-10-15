import 'dart:convert';
import 'package:path/path.dart' as path;
import '../modules/log_manager.dart';
import './file_util.dart';

/// 配置管理器基类，提供通用的配置管理功能
abstract class BaseConfigManager {
  /// 获取配置文件路径
  Future<String> getConfigFilePath();

  /// 加载配置
  Future<Map<String, dynamic>?> loadConfig() async {
    try {
      final String configPath = await getConfigFilePath();

      if (!await FileUtil.fileExists(configPath)) {
        return null;
      }

      final String jsonContent = await FileUtil.readFileContent(configPath);
      return json.decode(jsonContent) as Map<String, dynamic>;
    } catch (e) {
      LogManager.logError('Failed to load config: $e', runtimeType.toString());
      return null;
    }
  }

  /// 保存配置
  Future<bool> saveConfig(Map<String, dynamic> config) async {
    try {
      final String configPath = await getConfigFilePath();

      // 确保目录存在
      final directory = path.dirname(configPath);
      await FileUtil.createDirectory(directory);

      await FileUtil.writeFileContent(configPath, json.encode(config));
      return true;
    } catch (e) {
      LogManager.logError('Failed to save config: $e', runtimeType.toString());
      return false;
    }
  }

  /// 检查配置文件是否存在
  Future<bool> isConfigFileExists() async {
    try {
      final String configPath = await getConfigFilePath();
      return await FileUtil.fileExists(configPath);
    } catch (e) {
      LogManager.logError(
          'Failed to check config file existence: $e', runtimeType.toString());
      return false;
    }
  }

  /// 获取配置文件大小
  Future<int> getConfigFileSize() async {
    try {
      final String configPath = await getConfigFilePath();
      return await FileUtil.getFileSize(configPath);
    } catch (e) {
      LogManager.logError(
          'Failed to get config file size: $e', runtimeType.toString());
      return 0;
    }
  }

  /// 导出配置到指定路径
  Future<bool> exportConfig(String exportPath) async {
    try {
      final String configPath = await getConfigFilePath();

      // 确保目录存在
      final directory = path.dirname(exportPath);
      await FileUtil.createDirectory(directory);

      // 复制配置文件
      await FileUtil.copyFile(configPath, exportPath);

      LogManager.logInfo(
          'Configuration exported successfully', runtimeType.toString());
      return true;
    } catch (e) {
      LogManager.logError(
          'Failed to export config: $e', runtimeType.toString());
      return false;
    }
  }

  /// 从指定路径导入配置
  Future<bool> importConfig(String importPath) async {
    try {
      final String configPath = await getConfigFilePath();

      // 检查导入文件是否存在
      if (!await FileUtil.fileExists(importPath)) {
        LogManager.logError(
            'Import file does not exist: $importPath', runtimeType.toString());
        return false;
      }

      // 创建备份
      final backupPath =
          '$configPath.backup.${DateTime.now().millisecondsSinceEpoch}';
      if (await FileUtil.fileExists(configPath)) {
        await FileUtil.copyFile(configPath, backupPath);
        LogManager.logInfo('Configuration backup created: $backupPath',
            runtimeType.toString());
      }

      // 复制导入的配置文件
      await FileUtil.copyFile(importPath, configPath);

      LogManager.logInfo(
          'Configuration imported successfully', runtimeType.toString());
      return true;
    } catch (e) {
      LogManager.logError(
          'Failed to import config: $e', runtimeType.toString());
      return false;
    }
  }
}
