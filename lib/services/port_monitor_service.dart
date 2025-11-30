// :? port_monitor_service.dart
// : 1.0.7
// : 2025-11-30
// : Sut
// : 

import 'dart:async';
import 'package:sysmaster_pro/models/network_info.dart';
import '../modules/log_manager.dart';

/// ?class PortMonitorService {
  // 
  static final PortMonitorService _instance = PortMonitorService._internal();
  factory PortMonitorService() => _instance;
  PortMonitorService._internal();

  /// 
  Future<List<PortInfo>> scanPorts(String ipAddress, PortRange range, ScanType type) async {
    try {
      //  Windows API ?      // ?ffi  Windows API ?socket 
      List<PortInfo> portInfos = [];
      
      // ?      int portCount = 0;
      switch (type) {
        case ScanType.fast:
          portCount = 100;
          break;
        case ScanType.full:
          portCount = 1000;
          break;
        case ScanType.custom:
          portCount = range.endPort - range.startPort + 1;
          break;
      }
      
      // 
      for (int i = 0; i < portCount; i++) {
        final port = range.startPort + i;
        
        // ?        bool isOpen = [21, 22, 23, 25, 53, 80, 443, 3306, 5432, 8080].contains(port);
        
        String service = '';
        String description = '';
        
        if (isOpen) {
          switch (port) {
            case 21:
              service = 'ftp';
              description = ':';
              break;
            case 22:
              service = 'ssh';
              description = '';
              break;
            case 23:
              service = 'telnet';
              description = '';
              break;
            case 25:
              service = 'smtp';
              description = '?;
              break;
            case 53:
              service = 'dns';
              description = '';
              break;
            case 80:
              service = 'http';
              description = '?;
              break;
            case 443:
              service = 'https';
              description = '?;
              break;
            case 3306:
              service = 'mysql';
              description = 'MySQL?;
              break;
            case 5432:
              service = 'postgresql';
              description = 'PostgreSQL?;
              break;
            case 8080:
              service = 'http-proxy';
              description = 'HTTP?;
              break;
            default:
              service = 'unknown';
              description = '';
          }
        }
        
        portInfos.add(PortInfo(
          ipAddress: ipAddress,
          port: port,
          protocol: NetworkProtocol.tcp,
          isOpen: isOpen,
          service: service,
          description: description,
        ));
        
        // 
        await Future.delayed(const Duration(milliseconds: 10));
      }
      
      return portInfos;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError(': $e', 'PortMonitorService');
      return [];
    }
  }

  /// 
  Future<List<PortOccupancy>> getPortOccupancies() async {
    try {
      //  Windows API ?      // ?ffi  Windows API
      List<PortOccupancy> portOccupancies = [];
      
      // 
      portOccupancies.add(PortOccupancy(
        port: 80,
        protocol: NetworkProtocol.tcp,
        pid: 4,
        processName: 'system',
        localAddress: '0.0.0.0',
        startTime: DateTime.now().subtract(const Duration(hours: 2)),
      ));
      
      portOccupancies.add(PortOccupancy(
        port: 443,
        protocol: NetworkProtocol.tcp,
        pid: 1234,
        processName: 'nginx.exe',
        localAddress: '0.0.0.0',
        startTime: DateTime.now().subtract(const Duration(hours: 1)),
      ));
      
      portOccupancies.add(PortOccupancy(
        port: 3306,
        protocol: NetworkProtocol.tcp,
        pid: 5678,
        processName: 'mysqld.exe',
        localAddress: '127.0.0.1',
        startTime: DateTime.now().subtract(const Duration(hours: 3)),
      ));
      
      portOccupancies.add(PortOccupancy(
        port: 5432,
        protocol: NetworkProtocol.tcp,
        pid: 9012,
        processName: 'postgres.exe',
        localAddress: '127.0.0.1',
        startTime: DateTime.now().subtract(const Duration(hours: 4)),
      ));
      
      portOccupancies.add(PortOccupancy(
        port: 8080,
        protocol: NetworkProtocol.tcp,
        pid: 3456,
        processName: 'java.exe',
        localAddress: '0.0.0.0',
        startTime: DateTime.now().subtract(const Duration(minutes: 30)),
      ));
      
      return portOccupancies;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError(': $e', 'PortMonitorService');
      return [];
    }
  }

  /// 
  Future<bool> addPortForwardingRule(PortForwardingRule rule) async {
    try {
      //  Windows API ?      // ?ffi  Windows API
      final logManager = LogManager();
      await logManager.logInfo(': ${rule.name} (${rule.externalPort} -> ${rule.internalIp}:${rule.internalPort})', 'PortMonitorService');
      return true;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError(': $e', 'PortMonitorService');
      return false;
    }
  }

  /// 
  Future<bool> deletePortForwardingRule(String ruleId) async {
    try {
      //  Windows API ?      // ?ffi  Windows API
      final logManager = LogManager();
      await logManager.logInfo(': $ruleId', 'PortMonitorService');
      return true;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError(': $e', 'PortMonitorService');
      return false;
    }
  }

  /// 
  Future<List<PortForwardingRule>> getPortForwardingRules() async {
    try {
      //  Windows API ?      // ?ffi  Windows API
      List<PortForwardingRule> rules = [];
      
      // 
      rules.add(PortForwardingRule(
        id: 'rule1',
        name: 'Web?,
        description: '?0eb?,
        externalIp: '0.0.0.0',
        externalPort: 80,
        internalIp: '192.168.1.101',
        internalPort: 80,
        protocol: NetworkProtocol.tcp,
        enabled: true,
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
        updatedAt: DateTime.now().subtract(const Duration(days: 7)),
      ));
      
      rules.add(PortForwardingRule(
        id: 'rule2',
        name: 'MySQL?,
        description: '?306ySQL?,
        externalIp: '0.0.0.0',
        externalPort: 3306,
        internalIp: '192.168.1.102',
        internalPort: 3306,
        protocol: NetworkProtocol.tcp,
        enabled: false,
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        updatedAt: DateTime.now().subtract(const Duration(days: 3)),
      ));
      
      rules.add(PortForwardingRule(
        id: 'rule3',
        name: '',
        description: '?389?,
        externalIp: '0.0.0.0',
        externalPort: 3389,
        internalIp: '192.168.1.103',
        internalPort: 3389,
        protocol: NetworkProtocol.tcp,
        enabled: true,
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
        updatedAt: DateTime.now().subtract(const Duration(days: 2)),
      ));
      
      return rules;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError(': $e', 'PortMonitorService');
      return [];
    }
  }

  /// 
  Future<bool> updatePortForwardingRule(PortForwardingRule rule) async {
    try {
      //  Windows API ?      // ?ffi  Windows API
      final logManager = LogManager();
      await logManager.logInfo(': ${rule.id} - ${rule.name}', 'PortMonitorService');
      return true;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError(': $e', 'PortMonitorService');
      return false;
    }
  }

  /// /
  Future<bool> setPortForwardingRuleEnabled(String ruleId, bool enabled) async {
    try {
      //  Windows API /?      // ?ffi  Windows API
      final logManager = LogManager();
      await logManager.logInfo('${enabled ? '' : ''}: $ruleId', 'PortMonitorService');
      return true;
    } catch (e) {
      final logManager = LogManager();
      await logManager.logError('${enabled ? '' : ''}: $e', 'PortMonitorService');
      return false;
    }
  }
}

