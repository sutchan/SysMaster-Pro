// test/utils/system_monitor_value_equality_test.dart
//
// 系统监控/启动项/磁盘信息模型的值相等语义测试
// （SystemMonitorData / StartupApp / DiskInfo）。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/models/disk_info.dart';
import 'package:sysmaster_pro/models/optimization_settings.dart';
import 'package:sysmaster_pro/models/system_info_system.dart';

void main() {
  group('第二批模型值相等', () {
    test('SystemMonitorData 的 Map 深比较且嵌套对象参与', () {
      final t = DateTime(2026, 9, 11);
      final a = SystemMonitorData(
        cpuUsage: 1,
        memoryUsage: 2,
        diskUsage: const {'C:': 50, 'D:': 30},
        networkSpeed: SystemNetworkSpeed(
          uploadSpeed: 10,
          downloadSpeed: 20,
          uploadTotal: 1,
          downloadTotal: 2,
        ),
        cpuTemperature: 40,
        timestamp: t,
      );
      final b = SystemMonitorData(
        cpuUsage: 1,
        memoryUsage: 2,
        diskUsage: const {'D:': 30, 'C:': 50},
        networkSpeed: SystemNetworkSpeed(
          uploadSpeed: 10,
          downloadSpeed: 20,
          uploadTotal: 1,
          downloadTotal: 2,
        ),
        cpuTemperature: 40,
        timestamp: t,
      );
      final c = SystemMonitorData(
        cpuUsage: 1,
        memoryUsage: 2,
        diskUsage: const {'C:': 50},
        networkSpeed: SystemNetworkSpeed(
          uploadSpeed: 10,
          downloadSpeed: 20,
          uploadTotal: 1,
          downloadTotal: 2,
        ),
        cpuTemperature: 40,
        timestamp: t,
      );
      expect(a, equals(b));
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(equals(c)));
    });

    test('StartupApp 与 DiskInfo 计算字段语义', () {
      final app1 = StartupApp(
        id: '1',
        name: 'n',
        path: 'p',
        enabled: true,
        delay: 0,
      );
      final app2 = StartupApp(
        id: '1',
        name: 'n',
        path: 'p',
        enabled: true,
        delay: 0,
      );
      expect(app1, equals(app2));
      expect(
        app1,
        isNot(
          equals(StartupApp(
            id: '1',
            name: 'n',
            path: 'p',
            enabled: false,
            delay: 0,
          )),
        ),
      );

      final d1 = DiskInfo(
        driveLetter: 'C:',
        name: 'sys',
        fileSystem: 'NTFS',
        totalSize: 100,
        usedSize: 60,
        freeSize: 40,
      );
      final d2 = DiskInfo(
        driveLetter: 'C:',
        name: 'sys',
        fileSystem: 'NTFS',
        totalSize: 100,
        usedSize: 60,
        freeSize: 40,
      );
      expect(d1, equals(d2));
      expect(d1.usagePercent, 60.0);
    });
  });
}
