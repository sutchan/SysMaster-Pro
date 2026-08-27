// test/models/optimization_result_test.dart
//
// 优化结果 / 服务项 / 网络模型 序列化（fromJson <-> toJson）单元测试。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/models/optimization_result.dart';

void main() {
  group('OptimizationSuggestion', () {
    final json = {
      'id': 'opt-1',
      'title': '关闭特效',
      'description': '减少动画',
      'impactLevel': 3,
      'isApplied': false,
      'category': 'visual',
    };

    test('fromJson 正确解析', () {
      final s = OptimizationSuggestion.fromJson(json);
      expect(s.id, 'opt-1');
      expect(s.title, '关闭特效');
      expect(s.impactLevel, 3);
      expect(s.isApplied, isFalse);
      expect(s.category, 'visual');
    });

    test('toJson 往返一致', () {
      final s = OptimizationSuggestion.fromJson(json);
      expect(s.toJson(), equals(json));
    });
  });

  group('OptimizationResult', () {
    final timestamp = DateTime(2026, 8, 26, 12, 0, 0);
    final json = {
      'success': true,
      'message': 'ok',
      'optimizedCount': 5,
      'beforeScore': 60,
      'afterScore': 85,
      'timestamp': timestamp.toIso8601String(),
    };

    test('fromJson 解析含 DateTime', () {
      final r = OptimizationResult.fromJson(json);
      expect(r.success, isTrue);
      expect(r.optimizedCount, 5);
      expect(r.beforeScore, 60);
      expect(r.afterScore, 85);
      expect(r.timestamp, timestamp);
    });

    test('toJson 往返一致', () {
      final r = OptimizationResult.fromJson(json);
      expect(r.toJson(), equals(json));
    });
  });

  group('ServiceItem', () {
    final json = {
      'id': 'svc-1',
      'name': 'Spooler',
      'displayName': '打印后台',
      'description': 'desc',
      'status': 'running',
      'startupType': 'automatic',
      'score': 10,
      'path': 'C:\\x.exe',
      'processId': 4321,
    };

    test('fromJson 解析枚举', () {
      final s = ServiceItem.fromJson(json);
      expect(s.status, ServiceStatus.running);
      expect(s.startupType, ServiceStartupType.automatic);
      expect(s.processId, 4321);
    });

    test('toJson 往返一致（枚举转为 name）', () {
      final s = ServiceItem.fromJson(json);
      expect(s.toJson(), equals(json));
    });
  });

  group('NetworkInfo / NetworkAdapter', () {
    final json = {
      'isConnected': true,
      'networkType': 'WiFi',
      'downloadSpeed': 100.5,
      'uploadSpeed': 20.0,
      'latency': 12,
      'score': 90,
      'adapters': [
        {
          'name': 'Wi-Fi',
          'description': 'Intel',
          'isEnabled': true,
          'ipAddresses': ['192.168.1.2'],
          'macAddress': 'AA:BB:CC:DD:EE:FF',
          'speed': 866,
        },
      ],
    };

    test('fromJson 嵌套解析适配器列表', () {
      final n = NetworkInfo.fromJson(json);
      expect(n.isConnected, isTrue);
      expect(n.adapters, hasLength(1));
      expect(n.adapters.first.macAddress, 'AA:BB:CC:DD:EE:FF');
      expect(n.adapters.first.ipAddresses, ['192.168.1.2']);
    });

    test('toJson 往返一致', () {
      final n = NetworkInfo.fromJson(json);
      expect(n.toJson(), equals(json));
    });
  });
}
