import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/modules/system_info_monitor.dart';

void main() {
  group('SystemInfoMonitor', () {
    late SystemInfoMonitor monitor;

    setUp(() {
      monitor = SystemInfoMonitor();
    });

    tearDown(() {
      monitor.dispose();
    });

    test('应该正确初始化系统信息监控器', () async {
      await monitor.initialize();
      // 验证初始化不会抛出异常
      expect(() => monitor.getSystemInfo(), returnsNormally);
    });

    test('应该获取系统信息而不崩溃', () async {
      // 初始化监控器
      await monitor.initialize();
      
      // 获取系统信息
      final systemInfo = await monitor.getSystemInfo();
      
      // 验证返回的对象不为空且包含有效数据
      expect(systemInfo, isNotNull);
      expect(systemInfo.osName, isNotEmpty);
      expect(systemInfo.osVersion, isNotNull);
      expect(systemInfo.architecture, isNotEmpty);
    });

    test('应该获取硬件信息而不崩溃', () async {
      // 初始化监控器
      await monitor.initialize();
      
      // 获取硬件信息
      final hardwareInfo = await monitor.getHardwareInfo();
      
      // 验证返回的对象不为空且包含有效数据
      expect(hardwareInfo, isNotNull);
      expect(hardwareInfo.cpuModel, isNotNull);
      expect(hardwareInfo.cpuCores, isPositive);
      expect(hardwareInfo.totalMemory, isNotNull);
      expect(hardwareInfo.disks, isNotNull);
      expect(hardwareInfo.networkInterfaces, isNotNull);
    });

    test('SystemInfo对象应该正确转换为Map', () async {
      final systemInfo = SystemInfo(
        osName: 'Windows',
        osVersion: '10.0.19045',
        architecture: 'x86_64',
        systemUptime: 3600,
        hostname: 'test-pc',
        browserInfo: '',
      );

      final map = systemInfo.toMap();
      
      expect(map['osName'], 'Windows');
      expect(map['osVersion'], '10.0.19045');
      expect(map['architecture'], 'x86_64');
      expect(map['systemUptime'], 3600);
      expect(map['hostname'], 'test-pc');
    });

    test('HardwareInfo对象应该正确转换为Map', () {
      final disk = DiskInfo(
        name: 'C:',
        mountPoint: 'C:',
        fileSystem: 'NTFS',
        totalSpace: 100000,
        freeSpace: 50000,
      );

      final networkInterface = NetworkInterfaceInfo(
        name: 'Ethernet',
        macAddress: '00:11:22:33:44:55',
        ipAddresses: ['192.168.1.100'],
        isUp: true,
      );

      final hardwareInfo = HardwareInfo(
        cpuModel: 'Intel Core i7',
        cpuCores: 8,
        totalMemory: 16384,
        availableMemory: 8192,
        disks: [disk],
        networkInterfaces: [networkInterface],
        gpuInfo: 'NVIDIA GTX 1660',
        motherboard: 'ASUS ROG',
      );

      final map = hardwareInfo.toMap();
      
      expect(map['cpuModel'], 'Intel Core i7');
      expect(map['cpuCores'], 8);
      expect(map['totalMemory'], 16384);
      expect(map['availableMemory'], 8192);
      expect(map['disks'], isList);
      expect(map['networkInterfaces'], isList);
      expect(map['gpuInfo'], 'NVIDIA GTX 1660');
    });

    test('DiskInfo对象应该正确转换为Map', () {
      final disk = DiskInfo(
        name: 'C:',
        mountPoint: 'C:',
        fileSystem: 'NTFS',
        totalSpace: 100000,
        freeSpace: 50000,
      );

      final map = disk.toMap();
      
      expect(map['name'], 'C:');
      expect(map['mountPoint'], 'C:');
      expect(map['fileSystem'], 'NTFS');
      expect(map['totalSpace'], 100000);
      expect(map['freeSpace'], 50000);
    });

    test('NetworkInterfaceInfo对象应该正确转换为Map', () {
      final interface = NetworkInterfaceInfo(
        name: 'Ethernet',
        macAddress: '00:11:22:33:44:55',
        ipAddresses: ['192.168.1.100'],
        isUp: true,
      );

      final map = interface.toMap();
      
      expect(map['name'], 'Ethernet');
      expect(map['macAddress'], '00:11:22:33:44:55');
      expect(map['ipAddresses'], ['192.168.1.100']);
      expect(map['isUp'], true);
    });

    test('监控流应该返回有效的Stream对象', () async {
      // 初始化监控器
      await monitor.initialize();
      
      // 验证监控流方法返回Stream对象
      final stream = monitor.monitorSystemStateChanges(intervalSeconds: 1);
      expect(stream, isA<Stream<Map<String, dynamic>>>());
      
      // 简单验证流可以被订阅
      final subscription = stream.listen(null);
      subscription.cancel(); // 立即取消订阅以避免测试运行过长
    });

    test('dispose方法应该正常工作', () {
      // 初始化后再清理，验证不会抛出异常
      monitor.initialize();
      expect(() => monitor.dispose(), returnsNormally);
    });

    test('即使未初始化也能安全获取系统信息', () {
      // 不调用initialize，直接获取信息
      expect(() => monitor.getSystemInfo(), returnsNormally);
    });

    test('即使未初始化也能安全获取硬件信息', () {
      // 不调用initialize，直接获取信息
      expect(() => monitor.getHardwareInfo(), returnsNormally);
    });
  });
}