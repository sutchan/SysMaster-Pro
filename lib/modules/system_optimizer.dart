import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:process_run/process_run.dart';
import './log_manager.dart';
import '../modules/memory_cleaner.dart' as memory_cleaner;
import '../modules/memory_cleaner.dart' show OperationCanceledError;
import '../modules/process_manager.dart';
import '../modules/system_cleanup.dart' as cleanup;
import '../utils/config_manager.dart';
import '../models/app_config.dart'; // �����������ú�ö������
// ����ƽ̨���������ļ�ϵͳ��
import 'dart:io' if (dart.library.html) 'dart:html' as platform;
import 'dart:io' as io;

// ��������Ϣ��
class StartupItem {
  final String name;
  final String path;
  final String type; // registry, task, folder
  final bool canDisable; // �Ƿ���Խ���

  StartupItem({
    required this.name,
    required this.path,
    required this.type,
    this.canDisable = true,
  });
}

// ϵͳ������Ϣ��
class ServiceInfo {
  final String name; // ��������
  final String displayName; // ��ʾ����
  final String status; // Running, Stopped, Paused
  final String startType; // Automatic, Manual, Disabled
  final bool canOptimize; // �Ƿ�����Ż�

  ServiceInfo({
    required this.name,
    required this.displayName,
    required this.status,
    required this.startType,
    this.canOptimize = true,
  });
}

// �������������
class DiskCleanupResult {
  final bool success;
  final int cleanedFiles;
  final int freedSpaceMB;
  final List<String> cleanedPaths;

  DiskCleanupResult({
    required this.success,
    this.cleanedFiles = 0,
    this.freedSpaceMB = 0,
    this.cleanedPaths = const [],
  });
}

// �����Ż������
class NetworkOptimizationResult {
  final bool success;
  final List<String> optimizedSettings;
  final List<String> failedSettings;

  NetworkOptimizationResult({
    required this.success,
    this.optimizedSettings = const [],
    this.failedSettings = const [],
  });
}

/// ϵͳ�Ż�����
class SystemOptimizer {
  late memory_cleaner.MemoryCleaner _memoryCleaner;
  late ProcessManager _processManager;
  bool _operationCanceled = false;

  /// ���캯��
  SystemOptimizer() {
    LogManager.logInfo('ϵͳ�Ż�����ʼ��', 'SystemOptimizer');
    // ���ý���performOptimizationAsync���첽����
    _memoryCleaner = memory_cleaner.MemoryCleaner();
    _processManager = ProcessManager();
  }
  
  /// ȡ����ǰ����ִ�е��Ż�����
  void cancelOperation() {
    _operationCanceled = true;
    LogManager.logInfo('�Ż������ѱ�ȡ��', 'SystemOptimizer');
  }
  
  /// ����ȡ��״̬
  void resetCanceledState() {
    _operationCanceled = false;
  }
  
  /// �������Ƿ��ѱ�ȡ�������ȡ�����׳�OperationCanceledError
  void _checkIfCanceled() {
    if (_operationCanceled) {
      throw OperationCanceledError('������ȡ��');
    }
  }

  /// ִ��ϵͳ�Ż�
  Future<bool> performOptimizationAsync() async {
    LogManager.logInfo('��ʼִ��ϵͳ�Ż�', 'SystemOptimizer');
    resetCanceledState(); // ����ȡ��״̬

    try {
      // ʹ�þ�̬������������
      final config = await ConfigManager.loadConfig();

      // ��¼�Ż�ǰ��ϵͳ״̬
      await _logSystemState('�Ż�ǰ');
      _checkIfCanceled();

      // ִ�и����Ż�����
      final tasks = <String>[];

      // 1. �����ڴ�
      if (config.memoryOptimizationEnabled) {
        tasks.add('�����ڴ�');
        await _optimizeMemory(config);
        _checkIfCanceled();
      }

      // 2. �Ż�������
      if (config.startupOptimizationEnabled) {
        tasks.add('�Ż�������');
        await _optimizeStartup(config);
        _checkIfCanceled();
      }
  
      // 3. �Ż�ϵͳ����
      if (config.servicesOptimizationEnabled) {
        tasks.add('�Ż�ϵͳ����');
        await _optimizeServices(config);
        _checkIfCanceled();
      }

      // 4. �������̿ռ�
      if (config.diskCleanupEnabled) {
        tasks.add('�������̿ռ�');
        final diskResult = await _cleanDiskSpace(config);
        _checkIfCanceled();
        if (diskResult.success) {
          LogManager.logInfo(
              '�����������: ${diskResult.cleanedFiles}���ļ�, �ͷ�${diskResult.freedSpaceMB}MB',
              'SystemOptimizer');
        } else {
          LogManager.logWarning('������������ʧ�ܣ��ѳ�������: ${diskResult.cleanedFiles}���ļ�',
              'SystemOptimizer');
        }
      }

      // 5. �Ż���������
      if (config.networkOptimizationEnabled) {
        tasks.add('�Ż���������');
        final networkResult = await _optimizeNetwork(config);
        _checkIfCanceled();
        if (networkResult.success) {
          LogManager.logInfo(
              '�����Ż����: ${networkResult.optimizedSettings.length}���������Ż�',
              'SystemOptimizer');
        } else {
          LogManager.logWarning(
              '�����Ż�����ʧ�ܣ��ɹ�: ${networkResult.optimizedSettings.length}��, ʧ��: ${networkResult.failedSettings.length}��',
              'SystemOptimizer');
        }
      }

      // ��¼�Ż����ϵͳ״̬
      await _logSystemState('�Ż���');

      LogManager.logInfo(
          'ϵͳ�Ż���ɣ���ִ������: ${tasks.join(', ')}', 'SystemOptimizer');
      return true;
    } catch (e) {
      if (e is OperationCanceledError) {
        LogManager.logInfo('ϵͳ�Ż���ȡ��', 'SystemOptimizer');
        return false;
      }
      LogManager.logError('ϵͳ�Ż�ִ��ʧ��: $e', 'SystemOptimizer');
      return false;
    } finally {
      resetCanceledState(); // ��ɺ�����ȡ��״̬
    }
  }

  /// ִ���ض����Ż�����
  /// [taskName] ��������: memory, startup, services, disk, network
  Future<bool> performSpecificOptimization(String taskName) async {
    LogManager.logInfo('��ʼִ���ض��Ż�����: $taskName', 'SystemOptimizer');
    resetCanceledState(); // ����ȡ��״̬

    try {
      // ʹ�þ�̬������������
      final config = await ConfigManager.loadConfig();
      _checkIfCanceled();

      switch (taskName.toLowerCase()) {
        case 'memory':
          await _optimizeMemory(config);
          _checkIfCanceled();
          break;
        case 'startup':
          await _optimizeStartup(config);
          _checkIfCanceled();
          break;
        case 'services':
          await _optimizeServices(config);
          _checkIfCanceled();
          break;
        case 'disk':
          final diskResult = await _cleanDiskSpace(config);
          _checkIfCanceled();
          LogManager.logInfo(
              '�����������: ${diskResult.cleanedFiles}���ļ�, �ͷ�${diskResult.freedSpaceMB}MB',
              'SystemOptimizer');
          break;
        case 'network':
          final networkResult = await _optimizeNetwork(config);
          _checkIfCanceled();
          LogManager.logInfo(
              '�����Ż����: ${networkResult.optimizedSettings.length}���������Ż�',
              'SystemOptimizer');
          break;
        default:
          LogManager.logError('δ֪���Ż�����: $taskName', 'SystemOptimizer');
          return false;
      }

      LogManager.logInfo('�ض��Ż��������: $taskName', 'SystemOptimizer');
      return true;
    } catch (e) {
      if (e is OperationCanceledError) {
        LogManager.logInfo('�ض��Ż�������ȡ��: $taskName', 'SystemOptimizer');
        return false;
      }
      LogManager.logError('�ض��Ż�����ִ��ʧ��: $e', 'SystemOptimizer');
      return false;
    } finally {
      resetCanceledState(); // ��ɺ�����ȡ��״̬
    }
  }

  /// ��¼ϵͳ״̬
  Future<void> _logSystemState(String prefix) async {
    try {
      final memoryUsage = await _getCurrentMemoryUsage();
      final diskSpace = await _getCurrentDiskSpace();
      final runningProcesses = await _processManager.getRunningProcesses();

      LogManager.logInfo(
          '''$prefix ϵͳ״̬:\n'''
              '''�ڴ�ʹ��: ${memoryUsage['used']}MB/${memoryUsage['total']}MB\n'''
              '''���̿ռ�: ${diskSpace['used']}GB/${diskSpace['total']}GB\n'''
              '''���н�����: ${runningProcesses.length}''',
          'SystemOptimizer');
    } catch (e) {
      LogManager.logError('��¼ϵͳ״̬ʧ��: $e', 'SystemOptimizer');
    }
  }

  /// ��ȡ��ǰ�ڴ�ʹ�����
  Future<Map<String, int>> _getCurrentMemoryUsage() async {
    try {
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          final result = await runExecutableArguments('wmic', [
            'OS',
            'get',
            'FreePhysicalMemory,TotalVisibleMemorySize',
            '/Value'
          ]);
          final output = result.stdout.toString();

          final freeMemoryMatch = 
              RegExp(r'FreePhysicalMemory=(\d+)').firstMatch(output);
          final totalMemoryMatch = 
              RegExp(r'TotalVisibleMemorySize=(\d+)').firstMatch(output);

          if (freeMemoryMatch != null && totalMemoryMatch != null) {
            final freeMemory = int.parse(freeMemoryMatch.group(1)!);
            final totalMemory = int.parse(totalMemoryMatch.group(1)!);

            return {
              'total': totalMemory ~/ 1024,
              'free': freeMemory ~/ 1024,
              'used': (totalMemory - freeMemory) ~/ 1024,
            };
          }
        } else if (io.Platform.isMacOS || io.Platform.isLinux) {
          // MacOS��Linuxʹ��vm_stat��free�����ȡ�ڴ���Ϣ
          if (io.Platform.isMacOS) {
            // MacOSʹ��vm_stat����
            final result = await runExecutableArguments('vm_stat', []);
            final output = result.stdout.toString();

            // ����vm_stat���
            // ҳ���Сͨ��Ϊ4KB
            final pageSize = 4096;
            
            // ��ȡҳ������
            final freePagesMatch = RegExp(r'Pages free:\s+(\d+)').firstMatch(output);
            final activePagesMatch = RegExp(r'Pages active:\s+(\d+)').firstMatch(output);
            final inactivePagesMatch = RegExp(r'Pages inactive:\s+(\d+)').firstMatch(output);
            final wiredPagesMatch = RegExp(r'Pages wired down:\s+(\d+)').firstMatch(output);
            
            if (freePagesMatch != null) {
              final freePages = int.parse(freePagesMatch.group(1)!);
              int totalPages = freePages;
              
              // �ۼ�����ҳ�����
              if (activePagesMatch != null) totalPages += int.parse(activePagesMatch.group(1)!);
              if (inactivePagesMatch != null) totalPages += int.parse(inactivePagesMatch.group(1)!);
              if (wiredPagesMatch != null) totalPages += int.parse(wiredPagesMatch.group(1)!);
              
              // ת��ΪMB
              final totalMemoryMB = (totalPages * pageSize) ~/ (1024 * 1024);
              final freeMemoryMB = (freePages * pageSize) ~/ (1024 * 1024);
              
              return {
                'total': totalMemoryMB,
                'free': freeMemoryMB,
                'used': totalMemoryMB - freeMemoryMB,
              };
            }
          } else {
            // Linuxʹ��free����
            final result = await runExecutableArguments('free', ['-m']);
            final output = result.stdout.toString();
            
            // ����free�������
            final lines = output.split('\n');
            for (final line in lines) {
              if (line.startsWith('Mem:')) {
                final parts = line.split(RegExp(r'\s+'));
                if (parts.length >= 4) {
                  return {
                    'total': int.parse(parts[1]),
                    'free': int.parse(parts[3]),
                    'used': int.parse(parts[2]),
                  };
                }
              }
            }
          }
        }
      }
    } catch (e) {
      LogManager.logError('��ȡ�ڴ�ʹ�����ʧ��: $e', 'SystemOptimizer');
    }

    // ����Ĭ��ֵ
    return {'total': 0, 'free': 0, 'used': 0};
  }

  /// ��ȡ��ǰ���̿ռ����
  Future<Map<String, double>> _getCurrentDiskSpace() async {
    try {
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          final result = await runExecutableArguments('wmic', [
            'logicaldisk',
            'where',
            'DriveType=3',
            'get',
            'FreeSpace,Size',
            '/Value'
          ]);
          final output = result.stdout.toString();

          final freeSpaceMatch = RegExp(r'FreeSpace=(\d+)').firstMatch(output);
          final sizeMatch = RegExp(r'Size=(\d+)').firstMatch(output);

          if (freeSpaceMatch != null && sizeMatch != null) {
            final freeSpace = int.parse(freeSpaceMatch.group(1)!);
            final size = int.parse(sizeMatch.group(1)!);

            return {
              'total': size / (1024 * 1024 * 1024), // ת��ΪGB
              'free': freeSpace / (1024 * 1024 * 1024),
              'used': (size - freeSpace) / (1024 * 1024 * 1024),
            };
          }
        } else if (io.Platform.isMacOS || io.Platform.isLinux) {
          // MacOS��Linuxʹ��df�����ȡ������Ϣ
          final result = await runExecutableArguments('df', ['-h', '/']);
          final output = result.stdout.toString();
          
          // ����df�������
          final lines = output.split('\n');
          for (final line in lines) {
            // ����������
            if (!line.startsWith('/')) continue;
            
            final parts = line.split(RegExp(r'\s+'));
            // ͨ��df -h�����ʽ: �ļ�ϵͳ ���� ���� ���� ����% ���ص�
            // ���ǹ�ע���ص�Ϊ'/'����
            if (parts.length >= 6 && parts[parts.length-1] == '/') {
              // ���Խ������������úͿ��ÿռ�
              // ע�⣺����򻯴���������ֻȡ��һ��ƥ��Ĵ��̣�ͨ���Ǹ�Ŀ¼��
              // ʵ��ʹ���п�����Ҫ������Ҫ����
              final totalStr = parts[1];
              final usedStr = parts[2];
              final freeStr = parts[3];
              
              // ���Խ����е�λ���ַ���ת��ΪGB
              double? totalGB = _parseSizeToGB(totalStr);
              double? usedGB = _parseSizeToGB(usedStr);
              double? freeGB = _parseSizeToGB(freeStr);
              
              if (totalGB != null && (usedGB != null || freeGB != null)) {
                // �����һ��ֵȱʧ��ͨ��������������
                if (usedGB == null && freeGB != null) {
                  usedGB = totalGB - freeGB;
                } else if (freeGB == null && usedGB != null) {
                  freeGB = totalGB - usedGB;
                }
                
                return {
                  'total': totalGB,
                  'free': freeGB ?? 0,
                  'used': usedGB ?? 0,
                };
              }
            }
          }
        }
      }
    } catch (e) {
      LogManager.logError('��ȡ���̿ռ����ʧ��: $e', 'SystemOptimizer');
    }

    // ����Ĭ��ֵ
    return {'total': 0, 'free': 0, 'used': 0};
  }
  
  /// �����е�λ�Ĵ�С�ַ�������ΪGB
  double? _parseSizeToGB(String sizeStr) {
    try {
      // ������ͬ��λ
      if (sizeStr.contains('G') || sizeStr.contains('g')) {
        return double.parse(sizeStr.replaceAll(RegExp(r'[^0-9.]'), ''));
      } else if (sizeStr.contains('M') || sizeStr.contains('m')) {
        return double.parse(sizeStr.replaceAll(RegExp(r'[^0-9.]'), '')) / 1024;
      } else if (sizeStr.contains('K') || sizeStr.contains('k')) {
        return double.parse(sizeStr.replaceAll(RegExp(r'[^0-9.]'), '')) / (1024 * 1024);
      } else if (sizeStr.contains('T') || sizeStr.contains('t')) {
        return double.parse(sizeStr.replaceAll(RegExp(r'[^0-9.]'), '')) * 1024;
      } else {
        // �������ֽ�
        return double.parse(sizeStr) / (1024 * 1024 * 1024);
      }
    } catch (e) {
      LogManager.logError('������С�ַ���ʧ��: $e', 'SystemOptimizer');
      return null;
    }
  }

  /// �Ż��ڴ�
  Future<void> _optimizeMemory(AppConfig config) async {
    LogManager.logInfo('��ʼ�ڴ��Ż�', 'SystemOptimizer');

    try {
      // ��������ȷ���ڴ�������������ͣ���ת��ΪMemoryCleaner��Ҫ������
      final appLevel = config.memoryCleanLevel;
      final appCleanupTypes = config.memoryCleanupTypes;

      // ӳ�䵽MemoryCleaner�е�ö������
      final level = _mapToMemoryCleanerLevel(appLevel);
      final cleanupTypes = _mapToMemoryCleanerTypes(appCleanupTypes, appLevel);

      LogManager.logDebug('ʹ���ڴ���������: $level', 'SystemOptimizer');
      LogManager.logDebug(
          'ʹ���ڴ���������: ${cleanupTypes.map((t) => t.toString().split('.').last).join(', ')}',
          'SystemOptimizer');

      // ִ���ڴ�����
      final result = await _memoryCleaner.cleanMemoryAsync(level, cleanupTypes);
      LogManager.logInfo(
          '�ڴ��Ż���ɣ��ͷ��ڴ�: ${result.freedMemoryMB}MB', 'SystemOptimizer');
    } catch (e) {
      LogManager.logError('�ڴ��Ż�ʧ��: $e', 'SystemOptimizer');
    }
  }

  // ӳ��AppConfig�е�MemoryCleanLevel��MemoryCleaner�е�MemoryCleanLevel
  memory_cleaner.MemoryCleanLevel _mapToMemoryCleanerLevel(dynamic level) {
    switch (level.toString()) {
      case 'MemoryCleanLevel.light':
        return memory_cleaner.MemoryCleanLevel.light;
      case 'MemoryCleanLevel.aggressive':
        return memory_cleaner.MemoryCleanLevel.aggressive;
      default:
        return memory_cleaner.MemoryCleanLevel.normal;
    }
  }

  // ӳ��AppConfig�е�CleanupType��MemoryCleaner�е�CleanupType
  List<memory_cleaner.CleanupType> _mapToMemoryCleanerTypes(
      List<dynamic> types, dynamic level) {
    final result = <memory_cleaner.CleanupType>[];

    // ����Ĭ����������
    result.addAll([
      memory_cleaner.CleanupType.fileSystemCache,
      memory_cleaner.CleanupType.systemServicesCache,
      memory_cleaner.CleanupType.tempFiles,
    ]);

    // ���������������
    if (level.toString() != 'MemoryCleanLevel.light') {
      result.add(memory_cleaner.CleanupType.processWorkingSet);
    }

    if (level.toString() == 'MemoryCleanLevel.aggressive') {
      result.add(memory_cleaner.CleanupType.pageFile);
    }

    // �����û�ѡ�����Ӷ������������
    if (types.contains('temporaryFiles')) {
      result.add(memory_cleaner.CleanupType.tempFiles);
    }
    if (types.contains('cacheFiles')) {
      result.add(memory_cleaner.CleanupType.fileSystemCache);
    }
    if (types.contains('memory')) {
      result.add(memory_cleaner.CleanupType.processWorkingSet);
    }
    // �Ƴ���֧�ֵ�ö��ֵ����

    return result;
  }

  /// �Ż�������
  Future<void> _optimizeStartup(AppConfig config) async {
    LogManager.logInfo('��ʼ�Ż�������', 'SystemOptimizer');

    try {
      if (!kIsWeb) {
        _checkIfCanceled();
        if (io.Platform.isWindows) {
          // Windowsƽ̨�Ż�
          // ��ȡ�����е����������б�
          final exceptions = config.startupExceptions;
          LogManager.logDebug(
              '�������Ż������б�: ${exceptions.join(', ')}', 'SystemOptimizer');
          _checkIfCanceled();

          // �Ż�ע���������
          await _optimizeRegistryStartup(exceptions);
          _checkIfCanceled();

          // �Ż�����ƻ�������
          await _optimizeTaskSchedulerStartup(exceptions);
          _checkIfCanceled();

          // �Ż������ļ���
          await _optimizeStartupFolder(exceptions);
        } else if (io.Platform.isMacOS) {
          // MacOSƽ̨�Ż�
          await _optimizeMacOSStartup();
        } else if (io.Platform.isLinux) {
          // Linuxƽ̨�Ż�
          await _optimizeLinuxStartup();
        } else {
          // ����ƽ̨�ݲ�֧���������Ż�
          LogManager.logWarning('��ǰƽ̨�ݲ�֧���������Ż����ܡ�', 'SystemOptimizer');
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('�������Ż�ʧ��: $e', 'SystemOptimizer');
    }
  }
  
  /// �Ż�MacOS������
  Future<void> _optimizeMacOSStartup() async {
    try {
      LogManager.logInfo('��ʼ�Ż�MacOS������...', 'SystemOptimizer');
      
      // ��ȡ��ǰ�������б�
      final startupItems = await _getMacOSStartupItems();
      
      LogManager.logInfo(
          '���� ${startupItems.length} ��MacOS������', 
          'SystemOptimizer');
      
      // Ϊ�˰�ȫ��������ǲ����Զ���������������
      // �����ṩʵ�ʵ��Ż���������������������ִ����Ӧ���Ż�����
      int optimizedCount = 0;
      
      for (final item in startupItems) {
        _checkIfCanceled();
        
        LogManager.logInfo(
            '׼���Ż�������: ${item.name} (����: ${item.type})', 
            'SystemOptimizer');
        
        bool success = false;
        
        // ��������������ִ�в�ͬ���Ż�����
        switch (item.type) {
          case 'launchd':
            // ����launchd���񣬳��Խ��ã�unload��
            success = await _disableMacOSLaunchdService(item.name);
            break;
          case 'plist':
            // ����plist�ļ����ƶ�������Ŀ¼
            success = await _backupAndDisablePlist(item.path);
            break;
          case 'login_item':
            // ����UI��¼�ʹ��AppleScript����
            success = await _disableMacOSLoginItem(item.name);
            break;
        }
        
        if (success) {
          optimizedCount++;
          LogManager.logInfo(
              '�ɹ��Ż�������: ${item.name}', 
              'SystemOptimizer');
        } else {
          LogManager.logWarning(
              '�Ż�������ʧ��: ${item.name}', 
              'SystemOptimizer');
        }
        
        // ���Ӷ����ӳ٣������������
        await Future.delayed(const Duration(milliseconds: 100));
      }
      
      LogManager.logInfo(
          'MacOS�������Ż���ɣ��ɹ��Ż� $optimizedCount �������', 
          'SystemOptimizer');
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('�Ż�MacOS������ʱ����: $e', 'SystemOptimizer');
    }
  }
  
  /// ����MacOS launchd����
  Future<bool> _disableMacOSLaunchdService(String serviceLabel) async {
    try {
      LogManager.logDebug('����MacOS launchd����: $serviceLabel', 'SystemOptimizer');
      
      // ʹ��launchctl unload���÷���
      final result = await runExecutableArguments(
          'launchctl', 
          ['unload', '-w', serviceLabel]
      );
      
      return result.exitCode == 0;
    } catch (e) {
      LogManager.logError('����launchd����ʧ��: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// ���ݲ�����MacOS plist�ļ�
  Future<bool> _backupAndDisablePlist(String plistPath) async {
    try {
      LogManager.logDebug('���ݲ�����MacOS plist�ļ�: $plistPath', 'SystemOptimizer');
      
      // ��������Ŀ¼
      final backupDir = io.Directory('${io.Platform.environment['HOME']}/.SysMaster/startup_backup');
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }
      
      // ���ɱ����ļ�·��
      final fileName = plistPath.split('/').last;
      final backupPath = '${backupDir.path}/$fileName.bak';
      
      // �����ļ�������Ŀ¼
      final sourceFile = io.File(plistPath);
      final backupFile = io.File(backupPath);
      
      // ����ļ��Ƿ����
      if (await sourceFile.exists()) {
        await sourceFile.copy(backupFile.path);
        
        // ������ԭʼ�ļ��Խ�����
        await sourceFile.rename('${sourceFile.path}.disabled');
        LogManager.logInfo('�ѱ��ݲ�����plist�ļ�: $plistPath', 'SystemOptimizer');
        return true;
      }
      
      return false;
    } catch (e) {
      LogManager.logError('���ݲ�����plist�ļ�ʧ��: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// ����MacOS��¼��
  Future<bool> _disableMacOSLoginItem(String itemName) async {
    try {
      LogManager.logDebug('����MacOS��¼��: $itemName', 'SystemOptimizer');
      
      // ʹ��AppleScript���õ�¼��
      final result = await runExecutableArguments(
        'osascript',
        [
          '-e',
          'tell application "System Events" to delete login item "$itemName"'
        ]
      );
      
      return result.exitCode == 0;
    } catch (e) {
      LogManager.logError('����MacOS��¼��ʧ��: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// �Ż�Linux������
  Future<void> _optimizeLinuxStartup() async {
    try {
      LogManager.logInfo('��ʼ�Ż�Linux������...', 'SystemOptimizer');
      
      // ��ȡ��ǰ�������б�
      final startupItems = await _getLinuxStartupItems();
      
      LogManager.logInfo(
          '���� ${startupItems.length} ��Linux������', 
          'SystemOptimizer');
      
      // Ϊ�˰�ȫ��������ǲ����Զ���������������
      // �����ṩʵ�ʵ��Ż���������������������ִ����Ӧ���Ż�����
      int optimizedCount = 0;
      
      for (final item in startupItems) {
        _checkIfCanceled();
        
        LogManager.logInfo(
            '׼���Ż�������: ${item.name} (����: ${item.type})', 
            'SystemOptimizer');
        
        bool success = false;
        
        // ��������������ִ�в�ͬ���Ż�����
        switch (item.type) {
          case 'systemd_service':
            // ����systemd���񣬳��Խ���
            success = await _disableLinuxSystemdService(item.name);
            break;
          case 'desktop':
            // ����.desktop�ļ����ƶ�������Ŀ¼
            success = await _backupAndDisableDesktopFile(item.path);
            break;
          case 'script':
            // ���������ű���ע�͵�ִ���л��ƶ�������Ŀ¼
            success = await _disableLinuxStartupScript(item.path);
            break;
        }
        
        if (success) {
          optimizedCount++;
          LogManager.logInfo(
              '�ɹ��Ż�������: ${item.name}', 
              'SystemOptimizer');
        } else {
          LogManager.logWarning(
              '�Ż�������ʧ��: ${item.name}', 
              'SystemOptimizer');
        }
        
        // ���Ӷ����ӳ٣������������
        await Future.delayed(const Duration(milliseconds: 100));
      }
      
      LogManager.logInfo(
          'Linux�������Ż���ɣ��ɹ��Ż� $optimizedCount �������', 
          'SystemOptimizer');
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('�Ż�Linux������ʱ����: $e', 'SystemOptimizer');
    }
  }
  
  /// ����Linux systemd����
  Future<bool> _disableLinuxSystemdService(String serviceName) async {
    try {
      LogManager.logDebug('����Linux systemd����: $serviceName', 'SystemOptimizer');
      
      // ����ʹ��--userѡ������û�����
      final result = await runExecutableArguments(
          'systemctl', 
          ['--user', 'disable', serviceName]
      );
      
      if (result.exitCode == 0) {
        LogManager.logInfo('�ѽ���systemd�û�����: $serviceName', 'SystemOptimizer');
        return true;
      } else {
        // ����ʹ��sudo����ϵͳ���񣨿�����Ҫ����ԱȨ�ޣ�
        LogManager.logDebug('����ʹ��sudo����ϵͳ����: $serviceName', 'SystemOptimizer');
        final sudoResult = await runExecutableArguments(
            'sudo', 
            ['systemctl', 'disable', serviceName]
        );
        
        if (sudoResult.exitCode == 0) {
          LogManager.logInfo('��ʹ��sudo����ϵͳ����: $serviceName', 'SystemOptimizer');
          return true;
        }
      }
      
      return false;
    } catch (e) {
      LogManager.logError('����systemd����ʧ��: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// ���ݲ�����Linux .desktop�ļ�
  Future<bool> _backupAndDisableDesktopFile(String desktopFilePath) async {
    try {
      LogManager.logDebug('���ݲ�����Linux .desktop�ļ�: $desktopFilePath', 'SystemOptimizer');
      
      // ��������Ŀ¼
      final backupDir = io.Directory('${io.Platform.environment['HOME']}/.SysMaster/startup_backup');
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }
      
      // ���ɱ����ļ�·��
      final fileName = desktopFilePath.split('/').last;
      final backupPath = '${backupDir.path}/$fileName.bak';
      
      // �����ļ�������Ŀ¼
      final sourceFile = io.File(desktopFilePath);
      final backupFile = io.File(backupPath);
      
      // ����ļ��Ƿ����
      if (await sourceFile.exists()) {
        await sourceFile.copy(backupFile.path);
        
        // �޸��ļ����ݣ������Զ�����
        final content = await sourceFile.readAsString();
        final modifiedContent = content.replaceAll(
            'X-GNOME-Autostart-enabled=true', 
            'X-GNOME-Autostart-enabled=false'
        );
        
        // ȷ�����ӽ��ñ��
        if (!modifiedContent.contains('X-GNOME-Autostart-enabled=false')) {
          await sourceFile.writeAsString('$modifiedContent\nX-GNOME-Autostart-enabled=false\n');
        } else {
          await sourceFile.writeAsString(modifiedContent);
        }
        
        LogManager.logInfo('�ѱ��ݲ�����.desktop�ļ�: $desktopFilePath', 'SystemOptimizer');
        return true;
      }
      
      return false;
    } catch (e) {
      LogManager.logError('���ݲ�����.desktop�ļ�ʧ��: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// ����Linux�����ű�
  Future<bool> _disableLinuxStartupScript(String scriptPath) async {
    try {
      LogManager.logDebug('����Linux�����ű�: $scriptPath', 'SystemOptimizer');
      
      // ��������Ŀ¼
      final backupDir = io.Directory('${io.Platform.environment['HOME']}/.SysMaster/startup_backup');
      if (!await backupDir.exists()) {
        await backupDir.create(recursive: true);
      }
      
      // ���ɱ����ļ�·��
      final fileName = scriptPath.split('/').last;
      final backupPath = '${backupDir.path}/$fileName.bak';
      
      // �����ļ�������Ŀ¼
      final sourceFile = io.File(scriptPath);
      final backupFile = io.File(backupPath);
      
      // ����ļ��Ƿ����
      if (await sourceFile.exists()) {
        await sourceFile.copy(backupFile.path);
        
        // �����Ƴ�ִ��Ȩ�ޣ�����ȫ�ķ�����
        final chmodResult = await runExecutableArguments(
            'chmod', 
            ['-x', scriptPath]
        );
        
        if (chmodResult.exitCode == 0) {
          LogManager.logInfo('���Ƴ��ű�ִ��Ȩ��: $scriptPath', 'SystemOptimizer');
          return true;
        } else {
          // ����ʹ��sudo�Ƴ�ִ��Ȩ��
          final sudoChmodResult = await runExecutableArguments(
              'sudo', 
              ['chmod', '-x', scriptPath]
          );
          
          if (sudoChmodResult.exitCode == 0) {
            LogManager.logInfo('��ʹ��sudo�Ƴ��ű�ִ��Ȩ��: $scriptPath', 'SystemOptimizer');
            return true;
          }
        }
      }
      
      return false;
    } catch (e) {
      LogManager.logError('���������ű�ʧ��: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// ��ȡ�����������б�
  Future<List<StartupItem>> getAllStartupItems() async {
    LogManager.logInfo('��ȡ�����������б�', 'SystemOptimizer');
    final startupItems = <StartupItem>[];

    try {
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          // ��ȡע���������
          startupItems.addAll(await _getRegistryStartupItems());
          // ��ȡ����ƻ�������
          startupItems.addAll(await _getTaskSchedulerStartupItems());
          // ��ȡ�����ļ�����Ŀ
          startupItems.addAll(await _getStartupFolderItems());
        } else if (io.Platform.isMacOS) {
          // ��ȡMacOS������
          startupItems.addAll(await _getMacOSStartupItems());
        } else if (io.Platform.isLinux) {
          // ��ȡLinux������
          startupItems.addAll(await _getLinuxStartupItems());
        }
      }
    } catch (e) {
      LogManager.logError('��ȡ�������б�ʧ��: $e', 'SystemOptimizer');
    }

    return startupItems;
  }

  /// ��ȡע���������
  Future<List<StartupItem>> _getRegistryStartupItems() async {
    final items = <StartupItem>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // ��ȡ�û���������
        final result1 = await runExecutableArguments('powershell', [
          '-Command',
          r'''Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' | Select-Object -ExpandProperty PSObject.Properties | Where-Object { $_.Name -ne 'PSPath' -and $_.Name -ne 'PSParentPath' -and $_.Name -ne 'PSChildName' -and $_.Name -ne 'PSDrive' -and $_.Name -ne 'PSProvider' } | ForEach-Object { "$($_.Name)|$($_.Value)|registry" }'''
        ]);

        if (result1.exitCode == 0) {
          final lines = result1.stdout.toString().split('\n');
          for (var line in lines) {
            line = line.trim();
            if (line.isNotEmpty) {
              final parts = line.split('|');
              if (parts.length >= 3) {
                items.add(StartupItem(
                  name: parts[0],
                  path: parts[1],
                  type: 'registry',
                ));
              }
            }
          }
        }

        // ��ȡϵͳ���������Ҫ����ԱȨ�ޣ�
        final result2 = await runExecutableArguments('powershell', [
          '-Command',
          r'''Get-ItemProperty 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Run' | Select-Object -ExpandProperty PSObject.Properties | Where-Object { $_.Name -ne 'PSPath' -and $_.Name -ne 'PSParentPath' -and $_.Name -ne 'PSChildName' -and $_.Name -ne 'PSDrive' -and $_.Name -ne 'PSProvider' } | ForEach-Object { "$($_.Name)|$($_.Value)|registry" }'''
        ]);

        if (result2.exitCode == 0) {
          final lines = result2.stdout.toString().split('\n');
          for (var line in lines) {
            line = line.trim();
            if (line.isNotEmpty) {
              final parts = line.split('|');
              if (parts.length >= 3) {
                items.add(StartupItem(
                  name: parts[0],
                  path: parts[1],
                  type: 'registry',
                ));
              }
            }
          }
        }
      }
    } catch (e) {
      LogManager.logError('��ȡע���������ʧ��: $e', 'SystemOptimizer');
    }

    return items;
  }

  /// �Ż�ע���������
  Future<void> _optimizeRegistryStartup(List<String> exceptions) async {
    LogManager.logDebug('�Ż�ע���������', 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // ��ȡע���������
        final registryItems = await _getRegistryStartupItems();
        _checkIfCanceled();

        // ������Ҫ�Ż���������
        for (final item in registryItems) {
          _checkIfCanceled();
          if (!exceptions.contains(item.name)) {
            LogManager.logDebug(
                'Ǳ�ڿ��Ż���ע���������: ${item.name} - ${item.path}', 'SystemOptimizer');
                
            // ʵ��ִ���Ż����� - ��ʵ��Ӧ���У�����Ҫ��������
            // ���������ṩ����ѡ�1.���ݲ����� 2.��ȫɾ��
            // Ϊ��ȫ���������Ĭ�ϲ��ñ��ݲ����õķ�ʽ
            final backupResult = await _backupAndDisableRegistryStartup(item.name, 'HKCU');
            if (backupResult) {
              LogManager.logInfo('�ѱ��ݲ�����ע���������: ${item.name}', 'SystemOptimizer');
            }
          }
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('ע����������Ż�ʧ��: $e', 'SystemOptimizer');
    }
  }
  
  /// ���ݲ�����ע���������
  Future<bool> _backupAndDisableRegistryStartup(String name, String rootKey) async {
    try {
      // ��ʵ��Ӧ���У�Ӧ���ȱ���ע����Ȼ���ٽ��û�ɾ��
      // �������ʾ����ʵ��Ӧ����Ҫ�����ƵĴ������ͻع�����
      final backupResult = await runExecutableArguments('powershell', [
        '-Command',
        r"Copy-ItemProperty -Path '$rootKey:\Software\Microsoft\Windows\CurrentVersion\Run' -Name '$name' -Destination 'HKCU:\Software\SysMaster\Backup\Startup' -Force -ErrorAction SilentlyContinue"
      ]);
      
      if (backupResult.exitCode == 0) {
        LogManager.logDebug('�ѱ���������: $name', 'SystemOptimizer');
      }
      
      // ���������������ɾ����
      final disableResult = await runExecutableArguments('powershell', [
        '-Command',
        r"Rename-ItemProperty -Path '$rootKey:\Software\Microsoft\Windows\CurrentVersion\Run' -Name '$name' -NewName 'DISABLED_$name' -Force -ErrorAction SilentlyContinue"
      ]);
      
      return disableResult.exitCode == 0;
    } catch (e) {
      LogManager.logError('���ݲ�����������ʧ��: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// ��ȡ����ƻ�������
  Future<List<StartupItem>> _getTaskSchedulerStartupItems() async {
    final items = <StartupItem>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // ʹ��PowerShell��ȡ��������
        final result = await runExecutableArguments('powershell', [
          '-Command',
          r'''Get-ScheduledTask | Where-Object { $_.Settings.Enabled -eq $true -and ($_.TaskPath -like '*\\Microsoft\\Windows\\Start Menu\\Programs\\Startup*' -or $_.Triggers.StartBoundary) } | Select-Object TaskName, TaskPath, @{Name='Execute';Expression={(Get-ScheduledTaskInfo $_.TaskPath$_.TaskName).TaskName}} | ForEach-Object { "$($_.TaskName)|$($_.TaskPath)|task" }'''
        ]);

        if (result.exitCode == 0) {
          final lines = result.stdout.toString().split('\n');
          for (var line in lines) {
            line = line.trim();
            if (line.isNotEmpty) {
              final parts = line.split('|');
              if (parts.length >= 3) {
                items.add(StartupItem(
                  name: parts[0],
                  path: parts[1],
                  type: 'task',
                ));
              }
            }
          }
        }
      }
    } catch (e) {
      LogManager.logError('��ȡ����ƻ�������ʧ��: $e', 'SystemOptimizer');
    }

    return items;
  }

  /// �Ż�����ƻ�������
  Future<void> _optimizeTaskSchedulerStartup(List<String> exceptions) async {
    LogManager.logDebug('�Ż�����ƻ�������', 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // ��ȡ����ƻ�������
        final taskItems = await _getTaskSchedulerStartupItems();
        _checkIfCanceled();

        // ������Ҫ�Ż�������
        for (final item in taskItems) {
          _checkIfCanceled();
          if (!exceptions.contains(item.name)) {
            LogManager.logDebug('Ǳ�ڿ��Ż�������ƻ�������: ${item.name} - ${item.path}',
                'SystemOptimizer');
            
            // ʵ��ִ���Ż����� - �������������ɾ��
            final disabled = await _disableScheduledTask(item.name, item.path);
            if (disabled) {
              LogManager.logInfo('�ѽ�������ƻ�������: ${item.name}', 'SystemOptimizer');
            }
          }
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('����ƻ��������Ż�ʧ��: $e', 'SystemOptimizer');
    }
  }
  
  /// ��������ƻ�
  Future<bool> _disableScheduledTask(String taskName, String taskPath) async {
    try {
      // ʵ�ʽ�������ƻ�
      final result = await runExecutableArguments('powershell', [
        '-Command',
        r"Disable-ScheduledTask -TaskName '$taskName' -TaskPath '$taskPath' -ErrorAction Stop"
      ]);
      
      return result.exitCode == 0;
    } catch (e) {
      LogManager.logError('��������ƻ�ʧ��: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// ��ȡ�����ļ�����Ŀ
  Future<List<StartupItem>> _getStartupFolderItems() async {
    final items = <StartupItem>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // ��ȡ�����ļ���·��
        final userStartupPath = 
            '${io.Platform.environment['APPDATA']}\Microsoft\Windows\Start Menu\Programs\Startup';
        final commonStartupPath = 
            '${io.Platform.environment['ALLUSERSPROFILE']}\Microsoft\Windows\Start Menu\Programs\Startup';

        // ����û������ļ���
        final userDir = io.Directory(userStartupPath);
        if (await userDir.exists()) {
          final files = userDir.listSync();
          for (final file in files) {
            if (file is platform.File) {
              items.add(StartupItem(
                name: file.path.split('\\').last,
                path: file.path,
                type: 'folder',
              ));
            }
          }
        }

        // ��鹫�������ļ��У���Ҫ����ԱȨ�ޣ�
        final commonDir = platform.Directory(commonStartupPath);
        if (await commonDir.exists()) {
          try {
            final files = commonDir.listSync();
            for (final file in files) {
              if (file is platform.File) {
                items.add(StartupItem(
                  name: file.path.split('\\').last,
                  path: file.path,
                  type: 'folder',
                ));
              }
            }
          } catch (e) {
            LogManager.logWarning(
                '�޷����ʹ��������ļ��У���Ҫ����ԱȨ�ޣ�: $e', 'SystemOptimizer');
          }
        }
      }
    } catch (e) {
      LogManager.logError('��ȡ�����ļ�����Ŀʧ��: $e', 'SystemOptimizer');
    }

    return items;
  }

  /// �Ż������ļ���
  Future<void> _optimizeStartupFolder(List<String> exceptions) async {
    LogManager.logDebug('�Ż������ļ���', 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // ��ȡ�����ļ�����Ŀ
        final folderItems = await _getStartupFolderItems();
        _checkIfCanceled();

        // ������Ҫ�Ż�����Ŀ
        for (final item in folderItems) {
          _checkIfCanceled();
          if (!exceptions.contains(item.name)) {
            LogManager.logDebug('Ǳ�ڿ��Ż��������ļ�����Ŀ: ${item.name} - ${item.path}',
                'SystemOptimizer');
                
            // ʵ��ִ���Ż����� - �ƶ��������ļ��ж�����ɾ��
            final moved = await _backupAndRemoveStartupFolderItem(item.path);
            if (moved) {
              LogManager.logInfo('�ѱ��ݲ��Ƴ������ļ�����Ŀ: ${item.name}', 'SystemOptimizer');
            }
          }
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('�����ļ����Ż�ʧ��: $e', 'SystemOptimizer');
    }
  }
  
  /// ���ݲ��Ƴ������ļ�����Ŀ
  Future<bool> _backupAndRemoveStartupFolderItem(String itemPath) async {
    try {
      // ���������ļ���
      final backupFolder = io.Directory(
          '${io.Platform.environment['APPDATA']}\SysMaster\Backup\Startup');
      if (!await backupFolder.exists()) {
        await backupFolder.create(recursive: true);
      }
      
      // ��ȡ�ļ���
      final fileName = itemPath.split('\\').last;
      final backupPath = '${backupFolder.path}\\$fileName';
      
      // �ƶ��ļ��������ļ���
      final file = io.File(itemPath);
      if (await file.exists()) {
        await file.rename(backupPath);
        LogManager.logDebug('�ѱ����������ļ�: $fileName', 'SystemOptimizer');
        return true;
      }
      return false;
    } catch (e) {
      LogManager.logError('���ݲ��Ƴ������ļ�����Ŀʧ��: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// ��ȡ����ϵͳ����
  Future<List<ServiceInfo>> getAllServices() async {
    LogManager.logInfo('��ȡ����ϵͳ����', 'SystemOptimizer');
    final services = <ServiceInfo>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        final result = await runExecutableArguments('powershell', [
          '-Command',
          r'''Get-Service | Select-Object Name, DisplayName, Status, StartType | ForEach-Object { "$($_.Name)|$($_.DisplayName)|$($_.Status)|$($_.StartType)" }'''
        ]);

        if (result.exitCode == 0) {
          final lines = result.stdout.toString().split('\n');
          for (var line in lines) {
            line = line.trim();
            if (line.isNotEmpty) {
              final parts = line.split('|');
              if (parts.length >= 4) {
                // ���˵�ϵͳ���ķ��񣬱��������
                final canOptimize = !_isEssentialSystemService(parts[0]);

                services.add(ServiceInfo(
                  name: parts[0],
                  displayName: parts[1],
                  status: parts[2],
                  startType: parts[3],
                  canOptimize: canOptimize,
                ));
              }
            }
          }
        }
      }
    } catch (e) {
      LogManager.logError('��ȡϵͳ����ʧ��: $e', 'SystemOptimizer');
    }

    return services;
  }

  /// ����Ƿ�Ϊ��Ҫ��ϵͳ����
  bool _isEssentialSystemService(String serviceName) {
    // �г�ϵͳ���ķ�����Щ����Ӧ�ñ��Ż�
    final essentialServices = [
      'WinDefend',
      'WSearch',
      'wuauserv',
      'TrustedInstaller',
      'WindowsAudio',
      'DcomLaunch',
      'PlugPlay',
      'RpcSs',
      'LanmanWorkstation',
      'LanmanServer',
      'BITS',
      'CryptSvc',
      'dhcp',
      'dns',
      'EventLog',
      'FontCache',
      'lmhosts',
      'MpsSvc',
      'Spooler',
      'TermService',
      'Schedule',
      'sysmain',
      'TimeBroker',
      'wdiservicehost',
      'WpnService',
      'WpnUserService',
      'ShellHWDetection'
    ];

    return essentialServices.contains(serviceName.toLowerCase());
  }

  /// �Ż�ϵͳ����
  Future<void> _optimizeServices(AppConfig config) async {
    LogManager.logInfo('��ʼ�Ż�ϵͳ����', 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // ��ȡ�����еķ��������б�
        final exceptions = config.serviceExceptions;
        LogManager.logDebug(
            '�����Ż������б�: ${exceptions.join(', ')}', 'SystemOptimizer');

        // ��ȡ���з���
        final allServices = await getAllServices();
        _checkIfCanceled();

        // �ҳ������Ż��ķ������Զ���������ǰδ���еķ���
        final servicesToOptimize = allServices.where((service) {
          return service.canOptimize &&
              !exceptions.contains(service.name.toLowerCase()) &&
              service.startType == 'Automatic' &&
              service.status != 'Running';
        }).toList();

        LogManager.logInfo(
            '���� ${servicesToOptimize.length} ��Ǳ�ڿ��Ż��ķ���', 'SystemOptimizer');

        // ���ڿ��Ż��ķ��񣬽����������޸�Ϊ�ֶ�
        int optimizedCount = 0;
        for (final service in servicesToOptimize) {
          _checkIfCanceled();
          LogManager.logDebug(
              '�Ż�����: ${service.displayName} (${service.name}) - �� ${service.startType} ��Ϊ Manual',
              'SystemOptimizer');
              
          // ʵ��ִ���Ż�����
          final success = await _changeServiceStartType(service.name, 'Manual');
          if (success) {
            optimizedCount++;
          }
          
          // �����ӳ٣������������
          await Future.delayed(const Duration(milliseconds: 100));
        }
        
        LogManager.logInfo('�ɹ��Ż� $optimizedCount ��ϵͳ����', 'SystemOptimizer');
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('ϵͳ�����Ż�ʧ��: $e', 'SystemOptimizer');
    }
  }

  /// �޸ķ������������
  Future<bool> _changeServiceStartType(String serviceName, String startType) async {
    LogManager.logDebug(
        '�޸ķ�����������: $serviceName -> $startType', 'SystemOptimizer');

    try {
      // ��ʵ��Ӧ���У��޸ķ�������������Ҫ����ԱȨ��
      // ����ʹ��PowerShell�����޸ķ�����������
      final result = await runExecutableArguments('powershell', [
        '-Command',
        r"Set-Service -Name '$serviceName' -StartupType $startType -ErrorAction Stop"
      ]);

      if (result.exitCode == 0) {
        LogManager.logInfo(
            '�ɹ��޸ķ��� $serviceName ����������Ϊ $startType', 'SystemOptimizer');
        return true;
      } else {
        LogManager.logError(
            '�޸ķ�����������ʧ��: ${result.stderr}', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      LogManager.logError(
          '�޸ķ��� $serviceName ��������ʱ�����쳣: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// �������̿ռ�
  Future<DiskCleanupResult> _cleanDiskSpace(AppConfig config) async {
    LogManager.logInfo('��ʼ�������̿ռ�', 'SystemOptimizer');

    int totalCleanedFiles = 0;
    int totalFreedSpaceMB = 0;
    final allCleanedPaths = <String>[];

    try {
      // ��ȡ�����еĴ�������ѡ��
      final cleanupOptions = config.diskCleanupOptions;
      LogManager.logDebug(
          '��������ѡ��: ${cleanupOptions.map((o) => o.toString().split('.').last).join(', ')}',
          'SystemOptimizer');

      // ��������ִ����Ӧ����������
      if (cleanupOptions.contains(DiskCleanupOption.tempFiles)) {
        LogManager.logDebug('ִ����ʱ�ļ�����', 'SystemOptimizer');
        final tempResult = await _cleanTempFolders();
        totalCleanedFiles += tempResult.cleanedFiles;
        totalFreedSpaceMB += tempResult.freedSpaceMB;
        allCleanedPaths.addAll(tempResult.cleanedPaths);
      }

      if (cleanupOptions.contains(DiskCleanupOption.browserCache)) {
        LogManager.logDebug('ִ���������������', 'SystemOptimizer');
        final browserResult = await _cleanBrowserCache();
        totalCleanedFiles += browserResult.cleanedFiles;
        totalFreedSpaceMB += browserResult.freedSpaceMB;
        allCleanedPaths.addAll(browserResult.cleanedPaths);
      }

      if (cleanupOptions.contains(DiskCleanupOption.windowsUpdateCache)) {
        LogManager.logDebug('ִ��Windows���»�������', 'SystemOptimizer');
        // ����Ƿ���Ҫȷ��Σ�ղ���
        if (!config.requiresConfirmationForDangerousActions) {
          // ʵ������Windows���»��棨��Ҫ����ԱȨ�ޣ�
          await _cleanWindowsUpdateCache();
        } else {
          LogManager.logWarning('Windows���»���������Ҫ����ԱȨ�޺��û�ȷ��', 'SystemOptimizer');
        }
      }

      if (cleanupOptions.contains(DiskCleanupOption.recycleBin)) {
        LogManager.logDebug('ִ�л���վ����', 'SystemOptimizer');
        // ����Ƿ���Ҫȷ��Σ�ղ���
        if (!config.requiresConfirmationForDangerousActions) {
          // ʵ����ջ���վ
          await _emptyRecycleBin();
        } else {
          LogManager.logWarning('����վ�����Ҫ�û�ȷ��', 'SystemOptimizer');
        }
      }

      LogManager.logInfo(
          '���̿ռ�������ɣ������ļ���: $totalCleanedFiles, �ͷſռ�: ${totalFreedSpaceMB}MB',
          'SystemOptimizer');

      return DiskCleanupResult(
        success: true,
        cleanedFiles: totalCleanedFiles,
        freedSpaceMB: totalFreedSpaceMB,
        cleanedPaths: allCleanedPaths,
      );
    } catch (e) {
      LogManager.logError('���̿ռ�����ʧ��: $e', 'SystemOptimizer');
      return DiskCleanupResult(
        success: false,
        cleanedFiles: totalCleanedFiles,
        freedSpaceMB: totalFreedSpaceMB,
        cleanedPaths: allCleanedPaths,
      );
    }
  }

  /// ������ʱ�ļ���
  Future<DiskCleanupResult> _cleanTempFolders() async {
    LogManager.logDebug('������ʱ�ļ���', 'SystemOptimizer');

    int cleanedFiles = 0;
    int freedSpaceMB = 0;
    final cleanedPaths = <String>[];

    try {
      if (!kIsWeb) {
        // ����Ƿ���ȡ��
        _checkIfCanceled();
        
        if (io.Platform.isWindows) {
          // Windowsƽ̨��ʱ�ļ���
          final userTempPath = 
              io.Platform.environment['TEMP'] ?? 'C:\Windows\Temp';
          final windowsTempPath = 'C:\\Windows\\Temp';
          
          for (final path in [userTempPath, windowsTempPath]) {
            await _cleanSingleTempFolder(path, cleanedFiles, freedSpaceMB, cleanedPaths);
          }
        } else if (io.Platform.isMacOS) {
          // MacOSƽ̨��ʱ�ļ���
          final homeDir = io.Platform.environment['HOME'] ?? '';
          final tempDirs = [
            '/tmp',
            '/var/tmp',
            '/private/var/tmp',
            if (homeDir.isNotEmpty) '$homeDir/Library/Caches',
            if (homeDir.isNotEmpty) '$homeDir/Library/Logs',
          ];
          
          for (final path in tempDirs) {
            await _cleanSingleTempFolder(path, cleanedFiles, freedSpaceMB, cleanedPaths);
          }
        } else if (io.Platform.isLinux) {
          // Linuxƽ̨��ʱ�ļ���
          final homeDir = io.Platform.environment['HOME'] ?? '';
          final tempDirs = [
            '/tmp',
            '/var/tmp',
            '/var/cache',
            if (homeDir.isNotEmpty) '$homeDir/.cache',
            if (homeDir.isNotEmpty) '$homeDir/.local/share/Trash',
          ];
          
          for (final path in tempDirs) {
            await _cleanSingleTempFolder(path, cleanedFiles, freedSpaceMB, cleanedPaths);
          }
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('������ʱ�ļ���ʧ��: $e', 'SystemOptimizer');
    }

    return DiskCleanupResult(
      success: true,
      cleanedFiles: cleanedFiles,
      freedSpaceMB: freedSpaceMB,
      cleanedPaths: cleanedPaths,
    );
  }
  
  /// ����������ʱ�ļ���
  Future<void> _cleanSingleTempFolder(
      String path,
      int cleanedFiles,
      int freedSpaceMB,
      List<String> cleanedPaths) async {
    try {
      _checkIfCanceled();
      
      final dir = io.Directory(path);
      if (await dir.exists()) {
        // ȷ���ǰ�ȫ��Ŀ¼������ɾ����ҪϵͳĿ¼��
        if (!_isProtectedSystemDir(path)) {
          final result = await _deleteDirectoryContentsWithStats(dir);
          cleanedFiles += result['files'] ?? 0;
          freedSpaceMB += result['spaceMB'] ?? 0;
          cleanedPaths.add(path);
          LogManager.logDebug(
              '������ʱ�ļ��� $path: ${result['files']} ���ļ�, ${result['spaceMB']}MB',
              'SystemOptimizer');
        } else {
          LogManager.logWarning('�����ܱ���Ŀ¼: $path', 'SystemOptimizer');
        }
      }
    } catch (e) {
      LogManager.logWarning('�޷�������ʱ�ļ��� $path: $e', 'SystemOptimizer');
    }
  }
  
  /// ���Ŀ¼�Ƿ�Ϊ�ܱ�����ϵͳĿ¼
  bool _isProtectedSystemDir(String path) {
    // �����ܱ�����ϵͳĿ¼�б�
    final protectedDirs = [
      '/etc',
      '/bin',
      '/sbin',
      '/lib',
      '/lib64',
      '/usr/bin',
      '/usr/sbin',
      '/usr/lib',
      '/usr/lib64',
      '/var/lib',
      '/boot',
      'C:\\Windows\\System32',
      'C:\\Windows\\SysWOW64',
    ];
    
    // ���·���Ƿ�����κ��ܱ�����Ŀ¼
    for (final protectedDir in protectedDirs) {
      if (path.startsWith(protectedDir)) {
        return true;
      }
    }
    
    return false;
  }

  /// ɾ��Ŀ¼���ݲ�ͳ����Ϣ
  /// 递归删除目录内容并收集统计信息
  /// 
  /// 这个方法会递归删除指定目录下的所有文件，并返回
  /// 删除的文件数量和释放的空间大小（以MB为单位）。
  Future<Map<String, int>> _deleteDirectoryContentsWithStats(
      io.Directory directory) async {
    int filesDeleted = 0;
    int totalSizeBytes = 0;
    int skippedCount = 0;
    int errorCount = 0;

    try {
      _checkIfCanceled();
      
      // 检查目录是否存在
      if (!await directory.exists()) {
        LogManager.logInfo('目录不存在，跳过: ${directory.path}', 'SystemOptimizer');
        return {'files': 0, 'spaceMB': 0};
      }
      
      LogManager.logInfo('开始清理目录并统计: ${directory.path}', 'SystemOptimizer');
      
      // 先删除所有文件并统计
      final entities = directory.list(recursive: true);
      await for (final entity in entities) {
        _checkIfCanceled();
        try {
          if (entity is io.File) {
            if (await entity.exists()) {
              final fileStat = await entity.stat();
              totalSizeBytes += fileStat.size;
              await entity.delete();
              filesDeleted++;
              
              // 定期记录进度
              if (filesDeleted % 100 == 0) {
                final currentMB = (totalSizeBytes / (1024 * 1024)).toStringAsFixed(2);
                LogManager.logInfo('已删除${filesDeleted}个文件，释放${currentMB} MB', 'SystemOptimizer');
              }
            } else {
              skippedCount++;
            }
          }
        } catch (e) {
          errorCount++;
          // 避免日志过度膨胀
          if (errorCount <= 5) {
            LogManager.logWarning('无法删除文件 ${entity.path}: $e', 'SystemOptimizer');
          } else if (errorCount == 6) {
            LogManager.logWarning('还有更多文件删除错误，不再记录详细信息', 'SystemOptimizer');
          }
        }
      }

      // 删除空目录 - 使用递归方法从底部开始删除
      LogManager.logInfo('开始删除空目录...', 'SystemOptimizer');
      await _deleteEmptyDirectoriesRecursive(directory);
      
      // 记录清理结果摘要
      final freedSpaceMB = (totalSizeBytes / (1024 * 1024)).round();
      LogManager.logInfo(
        '目录${directory.path}清理完成 - 删除: $filesDeleted个文件, 释放: $freedSpaceMB MB, 跳过: $skippedCount, 错误: $errorCount',
        'SystemOptimizer'
      );
      
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('删除目录内容失败: $e', 'SystemOptimizer');
    }

    // 转换为MB并返回结果
    final freedSpaceMB = (totalSizeBytes / (1024 * 1024)).round();

    return {
      'files': filesDeleted, 
      'spaceMB': freedSpaceMB,
      'skipped': skippedCount,
      'errors': errorCount
    };
  }
  
  /// 递归删除空目录
  /// 
  /// 从最深层的目录开始，递归删除所有空目录。
  /// 这可以确保在删除父目录之前，所有子目录都已被处理。
  Future<void> _deleteEmptyDirectoriesRecursive(io.Directory directory) async {
    try {
      _checkIfCanceled();
      
      // 检查目录是否存在
      if (!await directory.exists()) {
        return;
      }
      
      // 先递归处理所有子目录
      final entities = await directory.list().toList();
      for (final entity in entities) {
        _checkIfCanceled();
        if (entity is io.Directory) {
          // 递归处理子目录
          await _deleteEmptyDirectoriesRecursive(entity);
        }
      }
      
      // 再次列出目录内容，检查是否为空
      final remainingEntities = await directory.list().toList();
      if (remainingEntities.isEmpty) {
        try {
          await directory.delete();
          LogManager.logInfo('删除空目录: ${directory.path}', 'SystemOptimizer');
        } catch (e) {
          LogManager.logWarning('无法删除空目录: ${directory.path}, 错误: $e', 'SystemOptimizer');
        }
      } else if (remainingEntities.every((e) => e is! io.File)) {
        // 如果目录只包含其他目录符号链接等非文件项，也尝试删除
        try {
          await directory.delete();
          LogManager.logInfo('删除仅包含子目录/符号链接的目录: ${directory.path}', 'SystemOptimizer');
        } catch (e) {
          LogManager.logWarning('无法删除目录: ${directory.path}, 错误: $e', 'SystemOptimizer');
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logWarning('递归删除空目录时出错: $e', 'SystemOptimizer');
    }
  }
  
  // 原始方法内容（保留作为备份）
  Future<void> _deleteEmptyDirectoriesRecursiveOriginal(io.Directory directory) async {
    try {
      _checkIfCanceled();
      
      // 先递归处理所有子目录
      final entities = await directory.list().toList();
      for (final entity in entities) {
        _checkIfCanceled();
        if (entity is io.Directory) {
          await _deleteEmptyDirectoriesRecursive(entity);
        }
      }
      
      // 检查当前目录是否为空
      final remainingEntities = await directory.list().toList();
      if (remainingEntities.isEmpty) {
        try {
          await directory.delete();
          LogManager.logDebug('删除空目录: ${directory.path}', 'SystemOptimizer');
        } catch (e) {
          // 忽略无法删除的空目录
          LogManager.logDebug('无法删除目录 ${directory.path}: $e', 'SystemOptimizer');
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('�ݹ�ɾ����Ŀ¼ʧ��: $e', 'SystemOptimizer');
    }
  }
  
  /// ����Windows���»���
  Future<void> _cleanWindowsUpdateCache() async {
    LogManager.logInfo('��ʼ����Windows���»���', 'SystemOptimizer');
    
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        _checkIfCanceled();
        
        // Windows���»���Ŀ¼
        final updateCachePath = 'C:\Windows\SoftwareDistribution\Download';
        final updateDir = io.Directory(updateCachePath);
        
        // ���Ŀ¼�Ƿ����
        if (!await updateDir.exists()) {
          LogManager.logWarning('Windows���»���Ŀ¼������: $updateCachePath', 'SystemOptimizer');
          return;
        }
        
        // ֹͣWindows���·���
        LogManager.logDebug('ֹͣWindows���·���...', 'SystemOptimizer');
        await _stopWindowsUpdateService();
        
        try {
          // ɾ����������
          LogManager.logDebug('ɾ��Windows���»�������...', 'SystemOptimizer');
          final result = await _deleteDirectoryContentsWithStats(updateDir);
          LogManager.logInfo('Windows���»����������: ${result['files']} ���ļ�, ${result['spaceMB']}MB', 'SystemOptimizer');
        } finally {
          // �����Ƿ�ɹ�������������Windows���·���
          LogManager.logDebug('����Windows���·���...', 'SystemOptimizer');
          await _startWindowsUpdateService();
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('����Windows���»���ʧ��: $e', 'SystemOptimizer');
      // ȷ�����쳣�����Ҳ������������
      await _startWindowsUpdateService();
    }
  }
  
  /// ֹͣWindows���·���
  Future<void> _stopWindowsUpdateService() async {
    try {
      final result = await runExecutableArguments('powershell', [
        '-Command',
        r"Stop-Service -Name wuauserv -Force -ErrorAction Stop"
      ]);
      
      if (result.exitCode == 0) {
        LogManager.logDebug('Windows���·�����ֹͣ', 'SystemOptimizer');
      } else {
        LogManager.logError('ֹͣWindows���·���ʧ��: ${result.stderr}', 'SystemOptimizer');
      }
    } catch (e) {
      LogManager.logError('ֹͣWindows���·����쳣: $e', 'SystemOptimizer');
    }
  }
  
  /// ����Windows���·���
  Future<void> _startWindowsUpdateService() async {
    try {
      final result = await runExecutableArguments('powershell', [
        '-Command',
        r"Start-Service -Name wuauserv -ErrorAction Stop"
      ]);
      
      if (result.exitCode == 0) {
        LogManager.logDebug('Windows���·���������', 'SystemOptimizer');
      } else {
        LogManager.logError('����Windows���·���ʧ��: ${result.stderr}', 'SystemOptimizer');
      }
    } catch (e) {
      LogManager.logError('����Windows���·����쳣: $e', 'SystemOptimizer');
    }
  }
  
  /// ��ջ���վ
  Future<void> _emptyRecycleBin() async {
    LogManager.logInfo('��ʼ��ջ���վ', 'SystemOptimizer');
    
    try {
      if (!kIsWeb && io.Platform.isWindows) {
        _checkIfCanceled();
        
        // ʹ��PowerShell������ջ���վ
        final result = await runExecutableArguments('powershell', [
          '-Command',
          r"Clear-RecycleBin -Force -ErrorAction Stop"
        ]);
        
        if (result.exitCode == 0) {
          LogManager.logInfo('����վ��ճɹ�', 'SystemOptimizer');
        } else {
          LogManager.logError('��ջ���վʧ��: ${result.stderr}', 'SystemOptimizer');
        }
      }
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('��ջ���վʧ��: $e', 'SystemOptimizer');
    }
  }
  
  /// �������������
  Future<DiskCleanupResult> _cleanBrowserCache() async {
    LogManager.logDebug('�������������', 'SystemOptimizer');
    
    int cleanedFiles = 0;
    int freedSpaceMB = 0;
    final cleanedPaths = <String>[];
    
    try {
      _checkIfCanceled();
      
      // ����ϵͳ����ģ��������������������
      final cleanupResult = await cleanup.SystemCleanup().cleanupBrowserData();
      
      // ͳ���������
      cleanedFiles = cleanupResult.cleanedFiles;
      freedSpaceMB = (cleanupResult.freedSpace / (1024 * 1024)).round();
      cleanedPaths.addAll(cleanupResult.cleanedPaths);
      
      LogManager.logInfo('����������������: $cleanedFiles ���ļ�, $freedSpaceMB MB', 'SystemOptimizer');
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('�������������ʧ��: $e', 'SystemOptimizer');
    }
    
    return DiskCleanupResult(
      success: true,
      cleanedFiles: cleanedFiles,
      freedSpaceMB: freedSpaceMB,
      cleanedPaths: cleanedPaths,
    );
  }
  
  /// �������Ƿ���ȡ��
  void _checkIfCanceled() {
    if (_cancelToken?.isCancellationRequested ?? false) {
      LogManager.logInfo('�����ѱ��û�ȡ��', 'SystemOptimizer');
      throw OperationCanceledError();
    }
  }

  /// ����Windows���»���
  Future<void> _cleanWindowsUpdateCache() async {
    LogManager.logInfo('��ʼ����Windows���»���', 'SystemOptimizer');

    try {
      // ����Ƿ�ΪWindowsϵͳ
      if (kIsWeb || !io.Platform.isWindows) {
        LogManager.logWarning('��Windowsϵͳ������Windows���»�������', 'SystemOptimizer');
        return;
      }

      // ��鲢ȷ��Σ�ղ���
      if (!await _confirmDangerousAction('����Windows���»��棨��Ҫ����ԱȨ�ޣ�')) {
        LogManager.logInfo('�û�ȡ������Windows���»���', 'SystemOptimizer');
        return;
      }

      // ��ֹͣWindows Update����
      LogManager.logDebug('ֹͣWindows Update����', 'SystemOptimizer');
      await runExecutableArguments('net', ['stop', 'wuauserv']);

      // ɾ��SoftwareDistribution�ļ���
      final updateCachePath = r'C:\Windows\SoftwareDistribution';
      final dir = io.Directory(updateCachePath);
      if (await dir.exists()) {
        LogManager.logDebug('ɾ�����»���Ŀ¼: $updateCachePath', 'SystemOptimizer');
        // ע�⣺��ʵ�����������У�����ʹ���첽ɾ�����������ļ�
        await dir.delete(recursive: true);
        await dir.create();
      }

      // ����Windows Update����
      LogManager.logDebug('����Windows Update����', 'SystemOptimizer');
      await runExecutableArguments('net', ['start', 'wuauserv']);

      LogManager.logInfo('Windows���»����������', 'SystemOptimizer');
    } catch (e) {
      LogManager.logError('����Windows���»���ʧ��: $e', 'SystemOptimizer');
      // ������������Windows Update����ȷ��ϵͳ���ܲ���Ӱ��
      try {
        await runExecutableArguments('net', ['start', 'wuauserv']);
      } catch (startError) {
        LogManager.logError(
            '����Windows Update����ʧ��: $startError', 'SystemOptimizer');
      }
    }
  }

  // ɾ����δʹ�õ�_calculateDirectorySize����

  /// ��ջ���վ
  Future<void> _emptyRecycleBin() async {
    LogManager.logInfo('��ʼ��ջ���վ', 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // ��鲢ȷ��Σ�ղ���
        if (!await _confirmDangerousAction('��ջ���վ�����ݽ��޷��ָ���')) {
          LogManager.logInfo('�û�ȡ����ջ���վ', 'SystemOptimizer');
          return;
        }

        // ʹ��Windows Shell������ջ���վ
        LogManager.logDebug('ִ��Windows����վ�������', 'SystemOptimizer');

        // ʹ��PowerShell������ջ���վ
        final result = await runExecutableArguments(
            'powershell', ['-Command', 'Clear-RecycleBin -Force']);

        if (result.exitCode == 0) {
          LogManager.logInfo('����վ��ճɹ�', 'SystemOptimizer');
        } else {
          LogManager.logError(
              '����վ���ʧ�ܣ�������: ${result.exitCode}', 'SystemOptimizer');
          LogManager.logError('�������: ${result.stderr}', 'SystemOptimizer');
        }
      } else {
        LogManager.logWarning('��Windowsϵͳ����������վ���', 'SystemOptimizer');
      }
    } catch (e) {
      LogManager.logError('��ջ���վʧ��: $e', 'SystemOptimizer');
    }
  }

  /// �������������
  Future<DiskCleanupResult> _cleanBrowserCache() async {
    LogManager.logDebug('�������������', 'SystemOptimizer');

    int totalCleanedFiles = 0;
    int totalFreedSpaceMB = 0;
    final cleanedPaths = <String>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // ����Chrome���������
        final chromeResult = await _cleanChromeCache();
        totalCleanedFiles += chromeResult.cleanedFiles;
        totalFreedSpaceMB += chromeResult.freedSpaceMB;
        if (chromeResult.cleanedPaths.isNotEmpty) {
          cleanedPaths.addAll(chromeResult.cleanedPaths);
        }

        // ����Firefox���������
        final firefoxResult = await _cleanFirefoxCache();
        totalCleanedFiles += firefoxResult.cleanedFiles;
        totalFreedSpaceMB += firefoxResult.freedSpaceMB;
        if (firefoxResult.cleanedPaths.isNotEmpty) {
          cleanedPaths.addAll(firefoxResult.cleanedPaths);
        }

        // ����Edge���������
        final edgeResult = await _cleanEdgeCache();
        totalCleanedFiles += edgeResult.cleanedFiles;
        totalFreedSpaceMB += edgeResult.freedSpaceMB;
        if (edgeResult.cleanedPaths.isNotEmpty) {
          cleanedPaths.addAll(edgeResult.cleanedPaths);
        }
      }
    } catch (e) {
      LogManager.logError('�������������ʧ��: $e', 'SystemOptimizer');
    }

    return DiskCleanupResult(
      success: true,
      cleanedFiles: totalCleanedFiles,
      freedSpaceMB: totalFreedSpaceMB,
      cleanedPaths: cleanedPaths,
    );
  }

  /// ����Chrome���������
  Future<DiskCleanupResult> _cleanChromeCache() async {
    int cleanedFiles = 0;
    int freedSpaceMB = 0;
    final cleanedPaths = <String>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        final chromeCachePath =
            '${io.Platform.environment['LOCALAPPDATA']}\\Google\\Chrome\\User Data\\Default\\Cache';
        final chromeCacheDir = io.Directory(chromeCachePath);

        if (await chromeCacheDir.exists()) {
          final result =
              await _deleteDirectoryContentsWithStats(chromeCacheDir);
          cleanedFiles = result['files'] ?? 0;
          freedSpaceMB = result['spaceMB'] ?? 0;
          cleanedPaths.add(chromeCachePath);
          LogManager.logDebug('����Chrome����: $cleanedFiles ���ļ�, $freedSpaceMB MB',
              'SystemOptimizer');
        }
      }
    } catch (e) {
      LogManager.logWarning('����Chrome����ʧ��: $e', 'SystemOptimizer');
    }

    return DiskCleanupResult(
      success: true,
      cleanedFiles: cleanedFiles,
      freedSpaceMB: freedSpaceMB,
      cleanedPaths: cleanedPaths,
    );
  }

  /// ����Firefox���������
  Future<DiskCleanupResult> _cleanFirefoxCache() async {
    int cleanedFiles = 0;
    int freedSpaceMB = 0;
    final cleanedPaths = <String>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        final firefoxProfilesPath =
            '${io.Platform.environment['APPDATA']}\\Mozilla\\Firefox\\Profiles';
        final firefoxProfilesDir = io.Directory(firefoxProfilesPath);

        if (await firefoxProfilesDir.exists()) {
          final profiles = firefoxProfilesDir.listSync().whereType<io.Directory>();
          for (final profile in profiles) {
            final cacheDir = io.Directory('${profile.path}\cache2');
            if (await cacheDir.exists()) {
              final result = await _deleteDirectoryContentsWithStats(cacheDir);
              cleanedFiles += result['files'] ?? 0;
              freedSpaceMB += result['spaceMB'] ?? 0;
              cleanedPaths.add(cacheDir.path);
            }
          }
          LogManager.logDebug(
              '����Firefox����: $cleanedFiles ���ļ�, $freedSpaceMB MB',
              'SystemOptimizer');
        }
      }
    } catch (e) {
      LogManager.logWarning('����Firefox����ʧ��: $e', 'SystemOptimizer');
    }

    return DiskCleanupResult(
      success: true,
      cleanedFiles: cleanedFiles,
      freedSpaceMB: freedSpaceMB,
      cleanedPaths: cleanedPaths,
    );
  }

  /// ����Edge���������
  Future<DiskCleanupResult> _cleanEdgeCache() async {
    int cleanedFiles = 0;
    int freedSpaceMB = 0;
    final cleanedPaths = <String>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        final edgeCachePath =
            '${io.Platform.environment['LOCALAPPDATA']}\\Microsoft\\Edge\\User Data\\Default\\Cache';
        final edgeCacheDir = io.Directory(edgeCachePath);

        if (await edgeCacheDir.exists()) {
          final result = await _deleteDirectoryContentsWithStats(edgeCacheDir);
          cleanedFiles = result['files'] ?? 0;
          freedSpaceMB = result['spaceMB'] ?? 0;
          cleanedPaths.add(edgeCachePath);
          LogManager.logDebug('����Edge����: $cleanedFiles ���ļ�, $freedSpaceMB MB',
              'SystemOptimizer');
        }
      }
    } catch (e) {
      LogManager.logWarning('����Edge����ʧ��: $e', 'SystemOptimizer');
    }

    return DiskCleanupResult(
      success: true,
      cleanedFiles: cleanedFiles,
      freedSpaceMB: freedSpaceMB,
      cleanedPaths: cleanedPaths,
    );
  }

  // ɾ����δʹ�õ�_deleteDirectoryContents����������_deleteDirectoryContentsWithStats����

  /// ����Ƿ�Ϊ����ԱȨ������
  Future<bool> _isRunningAsAdmin() async {
    if (kIsWeb) {
      return false;
    }

    try {
      // ʹ��PowerShell�������Ƿ��й���ԱȨ��
      final result = await runExecutableArguments('powershell', [
        '-Command',
        '([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")'
      ]);

      return result.stdout.toString().trim().toLowerCase() == 'true';
    } catch (e) {
      LogManager.logError('������ԱȨ��ʧ��: $e', 'SystemOptimizer');
      return false;
    }
  }

  /// ȷ��Σ�ղ���
  /// ��ʵ��Ӧ���У���Ӧ����ʾһ���Ի������û�ȷ��
  /// Ŀǰ����һ��ģ���ȷ�Ͻ��
  Future<bool> _confirmDangerousAction(String actionDescription) async {
    LogManager.logWarning('Σ�ղ���ȷ������: $actionDescription', 'SystemOptimizer');

    // ����Ƿ�Ϊ����ԱȨ��
    final isAdmin = await _isRunningAsAdmin();

    // ��¼ȷ����Ϣ����־
      if (!isAdmin) {
        LogManager.logError('Σ�ղ�����Ҫ����ԱȨ��', 'SystemOptimizer');
        return false;
      }

    // ��ʵ�ʵ�UIʵ���У�����Ӧ�õ���showDialog�������û���ѡ��
    // �����ǿ���̨ģʽ��������ʱ����true������ʾ
    // ע�⣺������������Ӧ�ø�Ϊ����false����Ҫ���û���UI����ȷȷ��
    return true;
  }

  /// �Ż���������
  Future<NetworkOptimizationResult> _optimizeNetwork(AppConfig config) async {
    LogManager.logInfo('��ʼ�Ż���������', 'SystemOptimizer');

    final optimizedSettings = <String>[];
    final failedSettings = <String>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // �������þ����Ƿ�����DNS����
        if (config.flushDnsOnOptimization) {
          final dnsSuccess = await _flushDnsCache();
          if (dnsSuccess) {
            optimizedSettings.add('DNS��������');
          } else {
            failedSettings.add('DNS��������');
          }
        } else {
          LogManager.logDebug('DNS���������ѽ���', 'SystemOptimizer');
        }

        // �ͷ��ѹ��ڵ�DHCP��Լ
        final dhcpSuccess = await _releaseRenewDhcp();
        if (dhcpSuccess) {
          optimizedSettings.add('DHCP��Լ����');
        } else {
          failedSettings.add('DHCP��Լ����');
        }

        // �������þ����Ƿ��Ż�TCP/IP����
        if (config.optimizeTcpSettings) {
          // �Ż�TCP/IP���ã���Ҫ����ԱȨ�ޣ�
          final tcpIpSuccess = await _optimizeTcpIpSettings();
          if (tcpIpSuccess.isNotEmpty) {
            optimizedSettings.addAll(tcpIpSuccess);
          }
        } else {
          LogManager.logDebug('TCP/IP�����Ż��ѽ���', 'SystemOptimizer');
        }

        // ����Ƿ���Ҫȷ��Σ�ղ����������Ƿ�����Winsock
        if (!config.requiresConfirmationForDangerousActions) {
          // ����Winsock����
          final winsockSuccess = await _resetWinsock();
          if (winsockSuccess) {
            optimizedSettings.add('Winsock����');
          } else {
            failedSettings.add('Winsock����');
          }
        } else {
          LogManager.logWarning('Winsock������Ҫ�û�ȷ��', 'SystemOptimizer');
          // ִֻ��״̬���
          final result = await runExecutableArguments(
              'netsh', ['winsock', 'show', 'catalog']);
          if (result.exitCode == 0) {
            optimizedSettings.add('Winsock״̬���');
          } else {
            failedSettings.add('Winsock״̬���');
          }
        }
      }
    } catch (e) {
      LogManager.logError('�����Ż�ʧ��: $e', 'SystemOptimizer');
      failedSettings.add('�����Ż�������');
    }

    return NetworkOptimizationResult(
      success: failedSettings.isEmpty,
      optimizedSettings: optimizedSettings,
      failedSettings: failedSettings,
    );
  }

  /// ����DNS����
  Future<bool> _flushDnsCache() async {
    LogManager.logDebug('����DNS����', 'SystemOptimizer');

    try {
      _checkIfCanceled();
      
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          // Windowsƽ̨����DNS����
          final result = await runExecutableArguments('ipconfig', ['/flushdns']);
          
          if (result.exitCode == 0) {
            LogManager.logInfo('DNS���������ɹ�', 'SystemOptimizer');
            return true;
          } else {
            LogManager.logError('DNS��������ʧ��: ${result.stdout}', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isMacOS) {
          // MacOSƽ̨����DNS����
          final result = await runExecutableArguments('dscacheutil', ['-flushcache']);
          final result2 = await runExecutableArguments('killall', ['-HUP', 'mDNSResponder']);
          
          if (result.exitCode == 0 && result2.exitCode == 0) {
            LogManager.logInfo('MacOS DNS���������ɹ�', 'SystemOptimizer');
            return true;
          } else {
            LogManager.logError('MacOS DNS��������ʧ��', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isLinux) {
          // Linuxƽ̨����DNS����
          try {
            // ����systemdϵͳ
            final result = await runExecutableArguments('systemctl', ['restart', 'systemd-resolved']);
            if (result.exitCode == 0) {
              LogManager.logInfo('Linux DNS���������ɹ� (systemd)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            LogManager.logDebug('����systemd��ʽ����DNS����ʧ�ܣ�����������ʽ', 'SystemOptimizer');
          }
          
          // ��ѡ����
          try {
            final result = await runExecutableArguments('resolvectl', ['flush-caches']);
            if (result.exitCode == 0) {
              LogManager.logInfo('Linux DNS���������ɹ� (resolvectl)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            LogManager.logError('Linux DNS��������ʧ��', 'SystemOptimizer');
          }
          
          return false;
        }
      }
      return false;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('����DNS����ʱ�����쳣: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// �ͷŲ�����DHCP��Լ
  Future<bool> _releaseRenewDhcp() async {
    LogManager.logDebug('�ͷŲ�����DHCP��Լ', 'SystemOptimizer');
    
    try {
      _checkIfCanceled();
      
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          // �ͷ�����������������DHCP��Լ
          final releaseResult = await runExecutableArguments('ipconfig', ['/release']);
          if (releaseResult.exitCode != 0) {
            LogManager.logWarning('�ͷ�DHCP��Լʧ��: ${releaseResult.stdout}', 'SystemOptimizer');
          }
          
          // ��������������������DHCP��Լ
          final renewResult = await runExecutableArguments('ipconfig', ['/renew']);
          if (renewResult.exitCode == 0) {
            LogManager.logInfo('DHCP��Լ���³ɹ�', 'SystemOptimizer');
            return true;
          } else {
            LogManager.logError('����DHCP��Լʧ��: ${renewResult.stdout}', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isMacOS) {
          // ��ȡ���л����ӿ�
          final result = await runExecutableArguments('networksetup', ['-listallhardwareports']);
          final output = result.stdout.toString();
          
          final interfaceRegex = RegExp(r'Hardware Port: (.+?)\r?\nDevice: (.+?)\r?\n');
          final matches = interfaceRegex.allMatches(output);
          
          bool atLeastOneSuccess = false;
          
          for (final match in matches) {
            final interfaceName = match.group(2);
            if (interfaceName != null) {
              try {
                // �ͷ�DHCP��Լ
                await runExecutableArguments('sudo', ['ipconfig', 'set', interfaceName, 'BOOTP']);
                // ����DHCP��Լ
                final renewResult = await runExecutableArguments('sudo', ['ipconfig', 'set', interfaceName, 'DHCP']);
                if (renewResult.exitCode == 0) {
                  LogManager.logInfo('MacOS ����ӿ� $interfaceName DHCP��Լ���³ɹ�', 'SystemOptimizer');
                  atLeastOneSuccess = true;
                }
              } catch (e) {
                LogManager.logWarning('MacOS ����ӿ� $interfaceName DHCP��Լ����ʧ��: $e', 'SystemOptimizer');
              }
            }
          }
          
          return atLeastOneSuccess;
        } else if (io.Platform.isLinux) {
          try {
            // ��ȡ��������ӿ�
            final result = await runExecutableArguments('ip', ['link', 'show']);
            final output = result.stdout.toString();
            
            final interfaceRegex = RegExp(r'^\d+: ([^:]+):');
            final matches = interfaceRegex.allMatches(output);
            
            bool atLeastOneSuccess = false;
            
            for (final match in matches) {
              final interfaceName = match.group(1);
              if (interfaceName != null && !interfaceName.startsWith('lo')) {
                try {
                  // ����DHCP���»�ȡ
                  final renewResult = await runExecutableArguments('dhclient', ['-r', interfaceName]);
                  final startResult = await runExecutableArguments('dhclient', [interfaceName]);
                  
                  if (startResult.exitCode == 0) {
                    LogManager.logInfo('Linux ����ӿ� $interfaceName DHCP��Լ���³ɹ�', 'SystemOptimizer');
                    atLeastOneSuccess = true;
                  }
                } catch (e) {
                  LogManager.logWarning('Linux ����ӿ� $interfaceName DHCP��Լ����ʧ��: $e', 'SystemOptimizer');
                }
              }
            }
            
            return atLeastOneSuccess;
          } catch (e) {
            LogManager.logError('Linux DHCP��Լ����ʧ��: $e', 'SystemOptimizer');
            return false;
          }
        }
      }
      return false;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('�ͷŲ�����DHCP��Լʱ�����쳣: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// �Ż�TCP/IP����
  Future<List<String>> _optimizeTcpIpSettings() async {
    LogManager.logDebug('�Ż�TCP/IP����', 'SystemOptimizer');
    
    final optimizedSettings = <String>[];
    
    try {
      _checkIfCanceled();
      
      if (!kIsWeb && io.Platform.isWindows) {
        // �Ż�TCP���ڴ�С�ͻ�����
        final tcpWindowResult = await _optimizeTcpWindowSize();
        if (tcpWindowResult) {
          optimizedSettings.add('TCP���ڴ�С�Ż�');
        }
        
        _checkIfCanceled();
        
        // ����TCP Chimney Offload��������٣�
        final chimneyResult = await _enableTcpChimneyOffload();
        if (chimneyResult) {
          optimizedSettings.add('TCP Chimney Offload����');
        }
        
        _checkIfCanceled();
        
        // �Ż�TCPӵ�������㷨
        final congestionResult = await _optimizeTcpCongestionControl();
        if (congestionResult) {
          optimizedSettings.add('TCPӵ�������㷨�Ż�');
        }
        
        _checkIfCanceled();
        
        // �Ż�MTU����
        final mtuResult = await _optimizeMtuSettings();
        if (mtuResult) {
          optimizedSettings.add('MTU�����Ż�');
        }
      }
      
      return optimizedSettings;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('�Ż�TCP/IP����ʱ�����쳣: $e', 'SystemOptimizer');
      return optimizedSettings;
    }
  }
  
  /// �Ż�TCP���ڴ�С
  Future<bool> _optimizeTcpWindowSize() async {
    try {
      // ����TCP���ڴ�С�ͻ���������
      final tcpWindowScript = '''
        Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' -Name 'TcpWindowSize' -Value 65536 -Type DWord -ErrorAction SilentlyContinue
        Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' -Name 'Tcp1323Opts' -Value 3 -Type DWord -ErrorAction SilentlyContinue
      ''';
      
      final result = await runExecutableArguments('powershell', [
        '-Command',
        tcpWindowScript
      ]);
      
      if (result.exitCode == 0) {
        LogManager.logDebug('TCP���ڴ�С�Ż��ɹ�', 'SystemOptimizer');
        return true;
      } else {
        LogManager.logWarning('TCP���ڴ�С�Ż�ʧ�ܣ�������Ҫ����ԱȨ�ޣ�', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      LogManager.logError('TCP���ڴ�С�Ż��쳣: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// ����TCP Chimney Offload
  Future<bool> _enableTcpChimneyOffload() async {
    try {
      final result = await runExecutableArguments('powershell', [
        '-Command',
        r"Set-NetTCPSetting -SettingName InternetCustom -CongestionProvider CTCP -WindowScalingFactor 8 -Timestamps Disabled -InitialRtoMs 3000 -ErrorAction SilentlyContinue"
      ]);
      
      if (result.exitCode == 0) {
        LogManager.logDebug('TCP Chimney Offload���óɹ�', 'SystemOptimizer');
        return true;
      } else {
        LogManager.logWarning('TCP Chimney Offload����ʧ�ܣ�������Ҫ����ԱȨ�ޣ�', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      LogManager.logError('TCP Chimney Offload�����쳣: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// �Ż�TCPӵ�������㷨
  Future<bool> _optimizeTcpCongestionControl() async {
    try {
      final result = await runExecutableArguments('powershell', [
        '-Command',
        r"Get-NetTCPSetting | Where-Object {$_.SettingName -eq 'InternetCustom'} | Set-NetTCPSetting -CongestionProvider CTCP -ErrorAction SilentlyContinue"
      ]);
      
      if (result.exitCode == 0) {
        LogManager.logDebug('TCPӵ�������㷨�Ż��ɹ�', 'SystemOptimizer');
        return true;
      } else {
        LogManager.logWarning('TCPӵ�������㷨�Ż�ʧ�ܣ�������Ҫ����ԱȨ�ޣ�', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      LogManager.logError('TCPӵ�������㷨�Ż��쳣: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// �Ż�MTU����
  Future<bool> _optimizeMtuSettings() async {
    try {
      // ����Ϊ��Ҫ�����������������MTU
      final getAdaptersScript = '''
        \$adapters = Get-NetAdapter | Where-Object {\$_.Status -eq 'Up'} | Select-Object -First 1
        if (\$adapters) {
          Get-NetIPInterface -InterfaceAlias \$adapters.Name -AddressFamily IPv4 | Set-NetIPInterface -Mtu 1400 -ErrorAction SilentlyContinue
          return 0
        }
        return 1
      ''';
      
      final result = await runExecutableArguments('powershell', [
        '-Command',
        getAdaptersScript
      ]);
      
      if (result.exitCode == 0) {
        LogManager.logDebug('MTU�����Ż��ɹ�', 'SystemOptimizer');
        return true;
      } else {
        LogManager.logWarning('MTU�����Ż�ʧ�ܣ�������Ҫ����ԱȨ�ޣ�', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      LogManager.logError('MTU�����Ż��쳣: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// ����Winsock
  Future<bool> _resetWinsock() async {
    LogManager.logDebug('����Winsock', 'SystemOptimizer');
    
    try {
      _checkIfCanceled();
      
      if (!kIsWeb && io.Platform.isWindows) {
        // ����WinsockĿ¼
        final resetResult = await runExecutableArguments('netsh', ['winsock', 'reset']);
        
        if (resetResult.exitCode == 0) {
          LogManager.logInfo('Winsock���óɹ�', 'SystemOptimizer');
          LogManager.logWarning('Winsock�����ã����������������Ӧ�ø���', 'SystemOptimizer');
          return true;
        } else {
          LogManager.logError('Winsock����ʧ��: ${resetResult.stdout}', 'SystemOptimizer');
          return false;
        }
      }
      return false;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('����Winsockʱ�����쳣: $e', 'SystemOptimizer');
      return false;
    }
  }
      
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          // Windowsƽ̨����DNS����
          final result = await runExecutableArguments('ipconfig', ['/flushdns']);
          
          if (result.exitCode == 0) {
            LogManager.logInfo('DNS���������ɹ�', 'SystemOptimizer');
            return true;
          } else {
            LogManager.logError('DNS��������ʧ��: ${result.stdout}', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isMacOS) {
          // MacOSƽ̨����DNS����
          final result = await runExecutableArguments('dscacheutil', ['-flushcache']);
          final result2 = await runExecutableArguments('killall', ['-HUP', 'mDNSResponder']);
          
          if (result.exitCode == 0 && result2.exitCode == 0) {
            LogManager.logInfo('MacOS DNS���������ɹ�', 'SystemOptimizer');
            return true;
          } else {
            LogManager.logError('MacOS DNS��������ʧ��', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isLinux) {
          // Linuxƽ̨����DNS����
          try {
            // ����systemdϵͳ
            final result = await runExecutableArguments('systemctl', ['restart', 'systemd-resolved']);
            if (result.exitCode == 0) {
              LogManager.logInfo('Linux DNS���������ɹ� (systemd)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            LogManager.logDebug('����systemd��ʽ����DNS����ʧ�ܣ�����������ʽ', 'SystemOptimizer');
          }
          
          // ��ѡ����
          try {
            final result = await runExecutableArguments('resolvectl', ['flush-caches']);
            if (result.exitCode == 0) {
              LogManager.logInfo('Linux DNS���������ɹ� (resolvectl)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            LogManager.logError('Linux DNS��������ʧ��', 'SystemOptimizer');
          }
          
          return false;
        }
      }
      return false;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('����DNS����ʱ�����쳣: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// �ͷŲ�����DHCP��Լ
  Future<bool> _releaseRenewDhcp() async {
    LogManager.logDebug('�ͷŲ�����DHCP��Լ', 'SystemOptimizer');
    
    try {
      _checkIfCanceled();
      
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          // �ͷ�����������������DHCP��Լ
          final releaseResult = await runExecutableArguments('ipconfig', ['/release']);
          if (releaseResult.exitCode != 0) {
            LogManager.logWarning('�ͷ�DHCP��Լʧ��: ${releaseResult.stdout}', 'SystemOptimizer');
          }
          
          // ��������������������DHCP��Լ
          final renewResult = await runExecutableArguments('ipconfig', ['/renew']);
          if (renewResult.exitCode == 0) {
            LogManager.logInfo('DHCP��Լ���³ɹ�', 'SystemOptimizer');
            return true;
          } else {
            LogManager.logError('����DHCP��Լʧ��: ${renewResult.stdout}', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isMacOS) {
          // ��ȡ���л����ӿ�
          final result = await runExecutableArguments('networksetup', ['-listallhardwareports']);
          final output = result.stdout.toString();
          
          final interfaceRegex = RegExp(r'Hardware Port: (.+?)\r?\nDevice: (.+?)\r?\n');
          final matches = interfaceRegex.allMatches(output);
          
          bool atLeastOneSuccess = false;
          
          for (final match in matches) {
            final interfaceName = match.group(2);
            if (interfaceName != null) {
              try {
                // �ͷ�DHCP��Լ
                await runExecutableArguments('sudo', ['ipconfig', 'set', interfaceName, 'BOOTP']);
                // ����DHCP��Լ
                final renewResult = await runExecutableArguments('sudo', ['ipconfig', 'set', interfaceName, 'DHCP']);
                if (renewResult.exitCode == 0) {
                  LogManager.logInfo('MacOS ����ӿ� $interfaceName DHCP��Լ���³ɹ�', 'SystemOptimizer');
                  atLeastOneSuccess = true;
                }
              } catch (e) {
                LogManager.logWarning('MacOS ����ӿ� $interfaceName DHCP��Լ����ʧ��: $e', 'SystemOptimizer');
              }
            }
          }
          
          return atLeastOneSuccess;
        } else if (io.Platform.isLinux) {
          try {
            // ��ȡ��������ӿ�
            final result = await runExecutableArguments('ip', ['link', 'show']);
            final output = result.stdout.toString();
            
            final interfaceRegex = RegExp(r'^\d+: ([^:]+):');
            final matches = interfaceRegex.allMatches(output);
            
            bool atLeastOneSuccess = false;
            
            for (final match in matches) {
              final interfaceName = match.group(1);
              if (interfaceName != null && !interfaceName.startsWith('lo')) {
                try {
                  // ����DHCP���»�ȡ
                  final renewResult = await runExecutableArguments('dhclient', ['-r', interfaceName]);
                  final startResult = await runExecutableArguments('dhclient', [interfaceName]);
                  
                  if (startResult.exitCode == 0) {
                    LogManager.logInfo('Linux ����ӿ� $interfaceName DHCP��Լ���³ɹ�', 'SystemOptimizer');
                    atLeastOneSuccess = true;
                  }
                } catch (e) {
                  LogManager.logWarning('Linux ����ӿ� $interfaceName DHCP��Լ����ʧ��: $e', 'SystemOptimizer');
                }
              }
            }
            
            return atLeastOneSuccess;
          } catch (e) {
            LogManager.logError('Linux DHCP��Լ����ʧ��: $e', 'SystemOptimizer');
            return false;
          }
        }
      }
      return false;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('�ͷŲ�����DHCP��Լʱ�����쳣: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// �Ż�TCP/IP����
  Future<List<String>> _optimizeTcpIpSettings() async {
    LogManager.logDebug('�Ż�TCP/IP����', 'SystemOptimizer');
    
    final optimizedSettings = <String>[];
    
    try {
      _checkIfCanceled();
      
      if (!kIsWeb && io.Platform.isWindows) {
        // �Ż�TCP���ڴ�С�ͻ�����
        final tcpWindowResult = await _optimizeTcpWindowSize();
        if (tcpWindowResult) {
          optimizedSettings.add('TCP���ڴ�С�Ż�');
        }
        
        _checkIfCanceled();
        
        // ����TCP Chimney Offload��������٣�
        final chimneyResult = await _enableTcpChimneyOffload();
        if (chimneyResult) {
          optimizedSettings.add('TCP Chimney Offload����');
        }
        
        _checkIfCanceled();
        
        // �Ż�TCPӵ�������㷨
        final congestionResult = await _optimizeTcpCongestionControl();
        if (congestionResult) {
          optimizedSettings.add('TCPӵ�������㷨�Ż�');
        }
        
        _checkIfCanceled();
        
        // �Ż�MTU����
        final mtuResult = await _optimizeMtuSettings();
        if (mtuResult) {
          optimizedSettings.add('MTU�����Ż�');
        }
      }
      
      return optimizedSettings;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('�Ż�TCP/IP����ʱ�����쳣: $e', 'SystemOptimizer');
      return optimizedSettings;
    }
  }
  
  /// �Ż�TCP���ڴ�С
  Future<bool> _optimizeTcpWindowSize() async {
    try {
      // ����TCP���ڴ�С�ͻ���������
      final tcpWindowScript = '''
        Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' -Name 'TcpWindowSize' -Value 65536 -Type DWord -ErrorAction SilentlyContinue
        Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' -Name 'Tcp1323Opts' -Value 3 -Type DWord -ErrorAction SilentlyContinue
        Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters' -Name 'TcpWindowSize' -Value 65536 -Type DWord -ErrorAction SilentlyContinue
      ''';
      
      final result = await runExecutableArguments('powershell', [
        '-Command',
        tcpWindowScript
      ]);
      
      if (result.exitCode == 0) {
        LogManager.logDebug('TCP���ڴ�С�Ż��ɹ�', 'SystemOptimizer');
        return true;
      } else {
        LogManager.logWarning('TCP���ڴ�С�Ż�ʧ�ܣ�������Ҫ����ԱȨ�ޣ�', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      LogManager.logError('TCP���ڴ�С�Ż��쳣: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// ����TCP Chimney Offload
  Future<bool> _enableTcpChimneyOffload() async {
    try {
      final result = await runExecutableArguments('powershell', [
        '-Command',
        r"Set-NetTCPSetting -SettingName InternetCustom -CongestionProvider CTCP -WindowScalingFactor 8 -Timestamps Disabled -InitialRtoMs 3000 -ErrorAction SilentlyContinue"
      ]);
      
      if (result.exitCode == 0) {
        LogManager.logDebug('TCP Chimney Offload���óɹ�', 'SystemOptimizer');
        return true;
      } else {
        LogManager.logWarning('TCP Chimney Offload����ʧ�ܣ�������Ҫ����ԱȨ�ޣ�', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      LogManager.logError('TCP Chimney Offload�����쳣: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// �Ż�TCPӵ�������㷨
  Future<bool> _optimizeTcpCongestionControl() async {
    try {
      final result = await runExecutableArguments('powershell', [
        '-Command',
        r"Get-NetTCPSetting | Where-Object {$_.SettingName -eq 'InternetCustom'} | Set-NetTCPSetting -CongestionProvider CTCP -ErrorAction SilentlyContinue"
      ]);
      
      if (result.exitCode == 0) {
        LogManager.logDebug('TCPӵ�������㷨�Ż��ɹ�', 'SystemOptimizer');
        return true;
      } else {
        LogManager.logWarning('TCPӵ�������㷨�Ż�ʧ�ܣ�������Ҫ����ԱȨ�ޣ�', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      LogManager.logError('TCPӵ�������㷨�Ż��쳣: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// �Ż�MTU����
  Future<bool> _optimizeMtuSettings() async {
    try {
      // ����Ϊ��Ҫ�����������������MTU
      final getAdaptersScript = '''
        \$adapters = Get-NetAdapter | Where-Object {\$_.Status -eq 'Up'} | Select-Object -First 1
        if (\$adapters) {
          Get-NetIPInterface -InterfaceAlias \$adapters.Name -AddressFamily IPv4 | Set-NetIPInterface -Mtu 1400 -ErrorAction SilentlyContinue
          return 0
        }
        return 1
      ''';
      
      final result = await runExecutableArguments('powershell', [
        '-Command',
        getAdaptersScript
      ]);
      
      if (result.exitCode == 0) {
        LogManager.logDebug('MTU�����Ż��ɹ�', 'SystemOptimizer');
        return true;
      } else {
        LogManager.logWarning('MTU�����Ż�ʧ�ܣ�������Ҫ����ԱȨ�ޣ�', 'SystemOptimizer');
        return false;
      }
    } catch (e) {
      LogManager.logError('MTU�����Ż��쳣: $e', 'SystemOptimizer');
      return false;
    }
  }
  
  /// ����Winsock
  Future<bool> _resetWinsock() async {
    LogManager.logDebug('����Winsock', 'SystemOptimizer');
    
    try {
      _checkIfCanceled();
      
      if (!kIsWeb && io.Platform.isWindows) {
        // ����WinsockĿ¼
        final resetResult = await runExecutableArguments('netsh', ['winsock', 'reset']);
        
        if (resetResult.exitCode == 0) {
          LogManager.logInfo('Winsock���óɹ�', 'SystemOptimizer');
          LogManager.logWarning('Winsock�����ã����������������Ӧ�ø���', 'SystemOptimizer');
          return true;
        } else {
          LogManager.logError('Winsock����ʧ��: ${resetResult.stdout}', 'SystemOptimizer');
          return false;
        }
      }
      return false;
    } catch (e) {
      if (e is OperationCanceledError) {
        rethrow;
      }
      LogManager.logError('����Winsockʱ�����쳣: $e', 'SystemOptimizer');
      return false;
    }
  }
          final result = await runExecutableArguments('ipconfig', ['/flushdns']);
          if (result.exitCode == 0 &&
              result.stdout.toString().contains('DNS ���������ѳɹ�ˢ��')) {
            LogManager.logInfo('DNS���������ɹ�', 'SystemOptimizer');
            return true;
          } else {
            LogManager.logWarning('DNS������������ִ�У������������Ԥ��', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isMacOS) {
          // MacOS����DNS���������
          // ��ͬ�汾��macOS����ʹ�ò�ͬ������
          final commands = [
            ['sudo', 'killall', '-HUP', 'mDNSResponder'],
            ['sudo', 'killall', '-HUP', 'mDNSResponderHelper'],
            ['sudo', 'dscacheutil', '-flushcache']
          ];
          
          for (final cmd in commands) {
            try {
              final result = await runExecutableArguments(cmd[0], cmd.sublist(1));
              if (result.exitCode == 0) {
                LogManager.logInfo('MacOS DNS���������ɹ�', 'SystemOptimizer');
                return true;
              }
            } catch (e) {
              // ���һ������ʧ�ܣ�������һ��
              LogManager.logDebug('�������� $cmd ʧ��: $e', 'SystemOptimizer');
            }
          }
          
          // ����������ʧ����
          LogManager.logWarning('MacOS DNS��������ʧ�ܣ�������Ҫ����ԱȨ��', 'SystemOptimizer');
          return false;
        } else if (io.Platform.isLinux) {
          // Linux����DNS���������
          // ����ʹ��systemd-resolved�����µ�Linuxϵͳ��
          try {
            final result = await runExecutableArguments('sudo', ['systemctl', 'restart', 'systemd-resolved']);
            if (result.exitCode == 0) {
              LogManager.logInfo('Linux DNS���������ɹ� (systemd-resolved)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            LogManager.logDebug('����systemd-resolved����ʧ��: $e', 'SystemOptimizer');
          }
          
          // ����ʹ��dns-clean��һЩ�Ͼɵ�ϵͳ��
          try {
            final result = await runExecutableArguments('sudo', ['service', 'dns-clean', 'restart']);
            if (result.exitCode == 0) {
              LogManager.logInfo('Linux DNS���������ɹ� (dns-clean)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            LogManager.logDebug('����dns-clean����ʧ��: $e', 'SystemOptimizer');
          }
          
          // ����ֱ�����nscd����
          try {
            final result = await runExecutableArguments('sudo', ['nscd', '-i', 'hosts']);
            if (result.exitCode == 0) {
              LogManager.logInfo('Linux DNS���������ɹ� (nscd)', 'SystemOptimizer');
              return true;
            }
          } catch (e) {
            LogManager.logDebug('����nscd����ʧ��: $e', 'SystemOptimizer');
          }
          
          LogManager.logWarning('Linux DNS��������ʧ�ܣ�������Ҫ����ԱȨ�޻�֧�ֵ�ǰ��DNS������', 'SystemOptimizer');
          return false;
        } else {
          LogManager.logWarning('��ǰƽ̨��֧��DNS��������', 'SystemOptimizer');
        }
      }
    } catch (e) {
      LogManager.logError('DNS��������ʧ��: $e', 'SystemOptimizer');
    }
    return false;
  }

  /// �ͷŲ�����DHCP��Լ
  Future<bool> _releaseRenewDhcp() async {
    LogManager.logDebug('�ͷŲ�����DHCP��Լ', 'SystemOptimizer');

    try {
      if (!kIsWeb) {
        if (io.Platform.isWindows) {
          // ���ͷ�
          await runExecutableArguments('ipconfig', ['/release']);
          await Future.delayed(Duration(seconds: 1));
          // �ٸ���
          final renewResult = await runExecutableArguments('ipconfig', ['/renew']);

          if (renewResult.exitCode == 0) {
            LogManager.logInfo('DHCP��Լ���³ɹ�', 'SystemOptimizer');
            return true;
          } else {
            LogManager.logWarning('DHCP��Լ����ʧ��', 'SystemOptimizer');
            return false;
          }
        } else if (io.Platform.isMacOS) {
          // MacOS����DHCP��Լ
          try {
            // ��ȡ�����ӿ��б�
            final interfacesResult = await runExecutableArguments('ifconfig', ['-l']);
            if (interfacesResult.exitCode == 0) {
              final interfaces = interfacesResult.stdout.toString().trim().split(' ');
              
              // ���˳����ܵ�����ӿڣ��ų��ػ��ӿڵȣ�
              final networkInterfaces = interfaces.where((iface) {
                return iface.isNotEmpty && 
                       !iface.startsWith('lo') && 
                       !iface.startsWith('gif') && 
                       !iface.startsWith('stf');
              }).toList();
              
              if (networkInterfaces.isNotEmpty) {
                // ����ÿ������ӿڣ����Թرպ���������DHCP
                for (final iface in networkInterfaces) {
                  try {
                    // �ر�DHCP
                    await runExecutableArguments('sudo', ['ipconfig', 'set', iface, 'BOOTP']);
                    await Future.delayed(Duration(milliseconds: 500));
                    // ��������DHCP
                    final result = await runExecutableArguments('sudo', ['ipconfig', 'set', iface, 'DHCP']);
                    
                    if (result.exitCode == 0) {
                      LogManager.logInfo('MacOS $iface �ӿ�DHCP��Լ���³ɹ�', 'SystemOptimizer');
                      // �ɹ�����һ���ӿھͷ��سɹ�
                      return true;
                    }
                  } catch (e) {
                    LogManager.logDebug('MacOS $iface �ӿ�DHCP����ʧ��: $e', 'SystemOptimizer');
                  }
                }
              }
            }
          } catch (e) {
            LogManager.logError('MacOS DHCP��Լ����ʧ��: $e', 'SystemOptimizer');
          }
          
          LogManager.logWarning('MacOS DHCP��Լ����ʧ�ܣ�������Ҫ����ԱȨ��', 'SystemOptimizer');
          return false;
        } else if (io.Platform.isLinux) {
          // Linux����DHCP��Լ
          try {
            // ��ȡ����ӿ��б�
            final interfacesResult = await runExecutableArguments('ip', ['link', 'show']);
            if (interfacesResult.exitCode == 0) {
              final output = interfacesResult.stdout.toString();
              final interfaceLines = output.split('\n').where((line) => line.contains('state')).toList();
              
              // ��ȡ�ӿ�����
              final networkInterfaces = interfaceLines.map((line) {
                final parts = line.split(':');
                return parts.length > 1 ? parts[1].trim() : null;
              }).where((iface) => iface != null && iface != 'lo').toList().cast<String>();
              
              if (networkInterfaces.isNotEmpty) {
                // ����ÿ������ӿڣ������ͷź͸���DHCP��Լ
                for (final iface in networkInterfaces) {
                  try {
                    // �ͷ���Լ
                    await runExecutableArguments('sudo', ['dhclient', '-r', iface]);
                    await Future.delayed(Duration(milliseconds: 500));
                    // ��������Լ
                    final result = await runExecutableArguments('sudo', ['dhclient', iface]);
                    
                    if (result.exitCode == 0 || result.exitCode == 1) {
                      // dhclient�ڳɹ�ʱ���ܷ���0��1��ȡ���ڰ汾��
                      LogManager.logInfo('Linux $iface �ӿ�DHCP��Լ���³ɹ�', 'SystemOptimizer');
                      // �ɹ�����һ���ӿھͷ��سɹ�
                      return true;
                    }
                  } catch (e) {
                    LogManager.logDebug('Linux $iface �ӿ�DHCP����ʧ��: $e', 'SystemOptimizer');
                  }
                }
              }
            }
          } catch (e) {
            LogManager.logError('Linux DHCP��Լ����ʧ��: $e', 'SystemOptimizer');
          }
          
          LogManager.logWarning('Linux DHCP��Լ����ʧ�ܣ�������Ҫ����ԱȨ��', 'SystemOptimizer');
          return false;
        } else {
          LogManager.logWarning('��ǰƽ̨��֧��DHCP��Լ����', 'SystemOptimizer');
        }
      }
    } catch (e) {
      LogManager.logError('DHCP��Լ����ʧ��: $e', 'SystemOptimizer');
    }
    return false;
  }

  /// �Ż�TCP/IP����
  Future<List<String>> _optimizeTcpIpSettings() async {
    LogManager.logInfo('��ʼ�Ż�TCP/IP����', 'SystemOptimizer');
    final optimizedSettings = <String>[];

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // ����Ƿ�Ϊ����ԱȨ��
        final isAdmin = await _isRunningAsAdmin();

        // ���TCP�Զ����ż���
        LogManager.logDebug('���TCP�Զ����ż���', 'SystemOptimizer');
        // ִ�������ʹ�ý������������־��¼
        await runExecutableArguments('netsh', ['int', 'tcp', 'show', 'global']);

        if (isAdmin) {
          LogManager.logDebug('�Թ���ԱȨ��ִ��TCP/IP�Ż�', 'SystemOptimizer');

          // ����TCP/IPջ
          LogManager.logDebug('����TCP/IPջ', 'SystemOptimizer');
          final resetResult =
              await runExecutableArguments('netsh', ['int', 'ip', 'reset']);

          if (resetResult.exitCode == 0) {
            optimizedSettings.add('TCP/IPջ����');
          } else {
            LogManager.logWarning('TCP/IPջ����ʧ�ܣ�������Ҫ����ԱȨ��', 'SystemOptimizer');
          }
          
          // ����TCP�����Զ���г����
          LogManager.logDebug('����TCP�����Զ���г����', 'SystemOptimizer');
          final tcpResult = await runExecutableArguments('netsh',
              ['int', 'tcp', 'set', 'global', 'autotuninglevel=normal']);

          if (tcpResult.exitCode == 0) {
            optimizedSettings.add('TCP�����Զ���г����');
          } else {
            LogManager.logWarning('TCP�����Զ���г����ʧ�ܣ�������Ҫ����ԱȨ��', 'SystemOptimizer');
          }

          // ���ý��ջ�������С
          try {
            LogManager.logDebug('�Ż�TCP���ջ�������С', 'SystemOptimizer');
            final bufferResult = await runExecutableArguments(
                'netsh', ['int', 'tcp', 'set', 'global', 'rss=enabled']);
            if (bufferResult.exitCode == 0) {
              optimizedSettings.add('TCP���ջ������Ż�');
            }
          } catch (e) {
            LogManager.logDebug('TCP���ջ������Ż�ʧ��: $e', 'SystemOptimizer');
          }
        } else {
          LogManager.logWarning('TCP/IP�����Ż���Ҫ����ԱȨ��', 'SystemOptimizer');
          optimizedSettings.add('TCP/IP���ü�⣨��Ȩ���޸ģ�');
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        LogManager.logDebug('ִ��MacOS TCP/IP�Ż�', 'SystemOptimizer');
        
        try {
          // ��ȡ��ǰ����ӿ���Ϣ
          LogManager.logDebug('��ȡ����ӿ���Ϣ', 'SystemOptimizer');
          await runExecutableArguments('ifconfig', []);
          
          // �Ż�TCP���Ӳ���
          LogManager.logDebug('�Ż�TCP���Ӳ���', 'SystemOptimizer');
          final tcpParams = [
            ['sysctl', ['-w', 'net.inet.tcp.win_scale_factor=8']],
            ['sysctl', ['-w', 'net.inet.tcp.autorcvbufmax=16777216']],
            ['sysctl', ['-w', 'net.inet.tcp.autosndbufmax=16777216']]
          ];
          
          for (var param in tcpParams) {
            try {
              final result = await runExecutableArguments(param[0] as String, param[1] as List<String>);
              if (result.exitCode == 0) {
                optimizedSettings.add('MacOS TCP�����Ż�');
                break; // ֻҪһ���ɹ��ͼ�¼һ��
              }
            } catch (e) {
              LogManager.logDebug('MacOS TCP�����Ż�ʧ��: $e', 'SystemOptimizer');
            }
          }
          
          // ���ARP����
          LogManager.logDebug('���ARP����', 'SystemOptimizer');
          try {
            final arpResult = await runExecutableArguments('sudo', ['arp', '-a', '-d']);
            if (arpResult.exitCode == 0) {
              optimizedSettings.add('ARP��������');
            }
          } catch (e) {
            LogManager.logDebug('ARP��������ʧ��: $e', 'SystemOptimizer');
          }
        } catch (e) {
          LogManager.logWarning('MacOS TCP/IP�Ż�ʧ��: $e', 'SystemOptimizer');
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        LogManager.logDebug('ִ��Linux TCP/IP�Ż�', 'SystemOptimizer');
        
        try {
          // �Ż�TCP����������
          LogManager.logDebug('�Ż�TCP����������', 'SystemOptimizer');
          final tcpSettings = [
            ['sudo', ['sysctl', '-w', 'net.core.rmem_max=16777216']],
            ['sudo', ['sysctl', '-w', 'net.core.wmem_max=16777216']],
            ['sudo', ['sysctl', '-w', 'net.ipv4.tcp_rmem=4096 87380 16777216']],
            ['sudo', ['sysctl', '-w', 'net.ipv4.tcp_wmem=4096 65536 16777216']],
            ['sudo', ['sysctl', '-w', 'net.ipv4.tcp_window_scaling=1']]
          ];
          
          bool settingsApplied = false;
          for (var setting in tcpSettings) {
            try {
              final result = await runExecutableArguments(setting[0] as String, setting[1] as List<String>);
              if (result.exitCode == 0) {
                settingsApplied = true;
              }
            } catch (e) {
              LogManager.logDebug('Linux TCP�����Ż�ʧ��: $e', 'SystemOptimizer');
            }
          }
          
          if (settingsApplied) {
            optimizedSettings.add('Linux TCP�������Ż�');
            
            // �������õ�sysctl.conf�������Ҫ��
            try {
              await runExecutableArguments('sudo', ['sysctl', '-p']);
            } catch (e) {
              LogManager.logDebug('����sysctl����ʧ��: $e', 'SystemOptimizer');
            }
          }
          
          // ���ARP����
          LogManager.logDebug('���ARP����', 'SystemOptimizer');
          try {
            final arpResult = await runExecutableArguments('sudo', ['ip', 'neighbor', 'flush', 'all']);
            if (arpResult.exitCode == 0) {
              optimizedSettings.add('ARP��������');
            }
          } catch (e) {
            LogManager.logDebug('ARP��������ʧ��: $e', 'SystemOptimizer');
          }
        } catch (e) {
          LogManager.logWarning('Linux TCP/IP�Ż�ʧ��: $e', 'SystemOptimizer');
        }
      }

      LogManager.logInfo('TCP/IP�����Ż���ɣ��ɹ��Ż���Ŀ��: ${optimizedSettings.length}',
          'SystemOptimizer');
    } catch (e) {
      LogManager.logError('TCP/IP�����Ż�ʧ��: $e', 'SystemOptimizer');
    }

    return optimizedSettings;
  }

  /// ����Winsock����
  Future<bool> _resetWinsock() async {
    LogManager.logInfo('��ʼ�������ò���', 'SystemOptimizer');

    try {
      if (!kIsWeb && io.Platform.isWindows) {
        // ��鲢ȷ��Σ�ղ���
        if (!await _confirmDangerousAction('����Winsock���ã�������Ҫ������')) {
          LogManager.logInfo('�û�ȡ������Winsock����', 'SystemOptimizer');
          // ��Ȼִ��״̬���
          final checkResult = await runExecutableArguments(
              'netsh', ['winsock', 'show', 'catalog']);
          return checkResult.exitCode == 0;
        }

        // ����WinsockĿ¼
        LogManager.logDebug('ִ��Winsock��������', 'SystemOptimizer');
        final result =
            await runExecutableArguments('netsh', ['winsock', 'reset']);

        if (result.exitCode == 0) {
          LogManager.logInfo('Winsock���óɹ�', 'SystemOptimizer');
          return true;
        } else {
          LogManager.logError(
              'Winsock����ʧ�ܣ�������: ${result.exitCode}', 'SystemOptimizer');
          LogManager.logError('�������: ${result.stderr}', 'SystemOptimizer');
          // ���Լ�鵱ǰ״̬
          final checkResult = await runExecutableArguments(
              'netsh', ['winsock', 'show', 'catalog']);
          return checkResult.exitCode == 0;
        }
      } else if (!kIsWeb && io.Platform.isMacOS) {
        // ��鲢ȷ��Σ�ղ���
        if (!await _confirmDangerousAction('��������ӿڣ�������Ҫ�����������ӣ�')) {
          LogManager.logInfo('�û�ȡ��MacOS��������', 'SystemOptimizer');
          return false;
        }

        LogManager.logDebug('ִ��MacOS�������ò���', 'SystemOptimizer');
        
        // ��ȡ��Ծ������ӿ�
        final ifconfigResult = await runExecutableArguments('ifconfig', []);
        if (ifconfigResult.exitCode == 0) {
          final output = ifconfigResult.stdout.toString();
          
          // ���Ҳ�������Ҫ����ӿڣ�ͨ����en0��en1��
          final interfaces = ['en0', 'en1'];
          bool resetSuccess = false;
          
          for (var interface in interfaces) {
            if (output.contains(interface)) {
              try {
                LogManager.logDebug('��������ӿ�: $interface', 'SystemOptimizer');
                
                // �رսӿ�
                final downResult = await runExecutableArguments('sudo', ['ifconfig', interface, 'down']);
                
                if (downResult.exitCode == 0) {
                  // �����ӳ�
                  await Future.delayed(Duration(milliseconds: 1000));
                  
                  // ���ýӿ�
                  final upResult = await runExecutableArguments('sudo', ['ifconfig', interface, 'up']);
                  
                  if (upResult.exitCode == 0) {
                    LogManager.logInfo('����ӿ� $interface ���óɹ�', 'SystemOptimizer');
                    resetSuccess = true;
                    break;
                  }
                }
              } catch (e) {
                LogManager.logDebug('��������ӿ� $interface ʧ��: $e', 'SystemOptimizer');
              }
            }
          }
          
          if (resetSuccess) {
            LogManager.logInfo('MacOS�������óɹ�', 'SystemOptimizer');
            return true;
          } else {
            LogManager.logWarning('δ�ҵ������õ�����ӿ�', 'SystemOptimizer');
          }
        }
      } else if (!kIsWeb && io.Platform.isLinux) {
        // ��鲢ȷ��Σ�ղ���
        if (!await _confirmDangerousAction('����������񣨿�����Ҫ�����������ӣ�')) {
          LogManager.logInfo('�û�ȡ��Linux��������', 'SystemOptimizer');
          return false;
        }

        LogManager.logDebug('ִ��Linux�������ò���', 'SystemOptimizer');
        
        // ���Բ�ͬ��Linux���������������
        final restartCommands = [
          ['sudo', ['systemctl', 'restart', 'networking']],
          ['sudo', ['systemctl', 'restart', 'NetworkManager']],
          ['sudo', ['service', 'network', 'restart']]
        ];
        
        bool resetSuccess = false;
        
        for (var command in restartCommands) {
          try {
            LogManager.logDebug('���������������: ${(command[1] as List<String>).join(' ')}', 'SystemOptimizer');
            final result = await runExecutableArguments(command[0] as String, command[1] as List<String>);
            
            if (result.exitCode == 0) {
              LogManager.logInfo('Linux������������ɹ�', 'SystemOptimizer');
              resetSuccess = true;
              break;
            }
          } catch (e) {
            LogManager.logDebug('�����������ʧ��: $e', 'SystemOptimizer');
          }
        }
        
        if (!resetSuccess) {
          // ���Ա��÷�������������ӿ�
          try {
            LogManager.logDebug('������������ӿ�', 'SystemOptimizer');
            final interfacesResult = await runExecutableArguments('ip', ['link', 'show']);
            
            if (interfacesResult.exitCode == 0) {
              final output = interfacesResult.stdout.toString();
              // ��ƥ�䳣���ӿ������������ؽӿڣ�
              final interfaceRegex = RegExp(r'(eth\d+|wlan\d+|en\w+)');
              final matches = interfaceRegex.allMatches(output);
              
              for (var match in matches) {
                final interface = match.group(1);
                if (interface != null) {
                  try {
                    // �رղ��������ýӿ�
                    await runExecutableArguments('sudo', ['ip', 'link', 'set', interface, 'down']);
                    await Future.delayed(Duration(milliseconds: 500));
                    final result = await runExecutableArguments('sudo', ['ip', 'link', 'set', interface, 'up']);
                    
                    if (result.exitCode == 0) {
                      LogManager.logInfo('����ӿ� $interface ���óɹ�', 'SystemOptimizer');
                      resetSuccess = true;
                      break;
                    }
                  } catch (e) {
                    LogManager.logDebug('��������ӿ� $interface ʧ��: $e', 'SystemOptimizer');
                  }
                }
              }
            }
          } catch (e) {
            LogManager.logDebug('����ӿ�����ʧ��: $e', 'SystemOptimizer');
          }
        }
        
        if (resetSuccess) {
          LogManager.logInfo('Linux�������óɹ�', 'SystemOptimizer');
          return true;
        }
      } else {
        LogManager.logWarning('��ǰƽ̨��֧���������ò���', 'SystemOptimizer');
      }
    } catch (e) {
      LogManager.logError('��������ʧ��: $e', 'SystemOptimizer');
    }

    return false;
  }
  
  /// ��ȡMacOS������
  Future<List<StartupItem>> _getMacOSStartupItems() async {
    final items = <StartupItem>[];
    
    try {
      // 1. ��ȡ��¼�ʹ��launchctl���
      final launchctlResult = await runExecutableArguments('launchctl', ['list']);
      if (launchctlResult.exitCode == 0) {
        final output = launchctlResult.stdout.toString();
        final lines = output.split('\n');
        
        // ����������
        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isNotEmpty) {
            final parts = line.split(RegExp(r'\s+'));
            if (parts.length >= 3) {
              final label = parts[2];
              // ���˵�ϵͳ����ֻ��ȡ�û���ص�������
              if (label.contains('user')) {
                items.add(StartupItem(
                  name: label,
                  path: label, // ��MacOS�У�����ʹ��label��Ϊ��ʶ
                  type: 'launchd',
                ));
              }
            }
          }
        }
      }
      
      // 2. ��ȡ��¼���ļ����е�����
      final userStartupPath = '${io.Platform.environment['HOME']}/Library/LaunchAgents';
      final systemStartupPath = '/Library/LaunchAgents';
      
      // ����û��������ļ���
      final userDir = io.Directory(userStartupPath);
      if (await userDir.exists()) {
        final files = userDir.listSync();
        for (final file in files) {
          if (file is io.File && file.path.endsWith('.plist')) {
            items.add(StartupItem(
              name: file.path.split('/').last,
              path: file.path,
              type: 'plist',
            ));
          }
        }
      }
      
      // ���ϵͳ�������ļ��У�������Ҫ����ԱȨ�ޣ�
      final systemDir = io.Directory(systemStartupPath);
      if (await systemDir.exists()) {
        try {
          final files = systemDir.listSync();
          for (final file in files) {
            if (file is io.File && file.path.endsWith('.plist')) {
              items.add(StartupItem(
                name: file.path.split('/').last,
                path: file.path,
                type: 'plist',
              ));
            }
          }
        } catch (e) {
          LogManager.logWarning(
              '�޷�����ϵͳ�������ļ��У�������Ҫ����ԱȨ�ޣ�: $e', 'SystemOptimizer');
        }
      }
      
      // 3. ��ȡ�û���¼�ʹ��osascript�����ȡUI��¼�
      final osascriptResult = await runExecutableArguments(
        'osascript',
        [
          '-e',
          'tell application "System Events" to get the name of every login item'
        ]
      );
      
      if (osascriptResult.exitCode == 0) {
        final output = osascriptResult.stdout.toString().trim();
        if (output.isNotEmpty) {
          // �������ŷָ���Ӧ�������б�
          final loginItems = output.split(', ');
          for (final item in loginItems) {
            if (item.isNotEmpty) {
              items.add(StartupItem(
                name: item,
                path: item, // ��UI��¼���У�����ֻ��Ӧ������
                type: 'login_item',
              ));
            }
          }
        }
      }
    } catch (e) {
      LogManager.logError('��ȡMacOS������ʧ��: $e', 'SystemOptimizer');
    }
    
    return items;
  }
  
  /// ��ȡLinux������
  Future<List<StartupItem>> _getLinuxStartupItems() async {
    final items = <StartupItem>[];
    
    try {
      // 1. ���systemd�û�����
      final systemdUserResult = await runExecutableArguments(
        'systemctl',
        ['--user', 'list-unit-files', '--type=service']
      );
      
      if (systemdUserResult.exitCode == 0) {
        final output = systemdUserResult.stdout.toString();
        final lines = output.split('\n');
        
        // ����������
        for (int i = 1; i < lines.length; i++) {
          final line = lines[i].trim();
          if (line.isNotEmpty) {
            final parts = line.split(RegExp(r'\s+'));
            if (parts.length >= 2) {
              final serviceName = parts[0];
              final state = parts[1];
              
              if (state == 'enabled') {
                items.add(StartupItem(
                  name: serviceName,
                  path: serviceName,
                  type: 'systemd_service',
                ));
              }
            }
          }
        }
      }
      
      // 2. �������Ӧ���ļ���
      final autostartPath = '${io.Platform.environment['HOME']}/.config/autostart';
      final globalAutostartPath = '/etc/xdg/autostart';
      
      // ����û��Զ������ļ���
      final userDir = io.Directory(autostartPath);
      if (await userDir.exists()) {
        final files = userDir.listSync();
        for (final file in files) {
          if (file is io.File && file.path.endsWith('.desktop')) {
            items.add(StartupItem(
              name: file.path.split('/').last,
              path: file.path,
              type: 'desktop',
            ));
          }
        }
      }
      
      // ���ȫ���Զ������ļ���
      final globalDir = io.Directory(globalAutostartPath);
      if (await globalDir.exists()) {
        try {
          final files = globalDir.listSync();
          for (final file in files) {
            if (file is io.File && file.path.endsWith('.desktop')) {
              items.add(StartupItem(
                name: file.path.split('/').last,
                path: file.path,
                type: 'desktop',
              ));
            }
          }
        } catch (e) {
          LogManager.logWarning(
              '�޷�����ȫ���Զ������ļ��У�������Ҫ����ԱȨ�ޣ�: $e', 'SystemOptimizer');
        }
      }
      
      // 3. ��������ű��������ã�
      final rcLocalPath = '/etc/rc.local';
      final rcLocalFile = io.File(rcLocalPath);
      if (await rcLocalFile.exists()) {
        items.add(StartupItem(
          name: 'rc.local',
          path: rcLocalPath,
          type: 'script',
        ));
      }
    } catch (e) {
      LogManager.logError('��ȡLinux������ʧ��: $e', 'SystemOptimizer');
    }
    
    return items;
  }
}

