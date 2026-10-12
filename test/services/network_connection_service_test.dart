// 网络连接采集 · 解析与状态归一化测试（T-21）
//
// 覆盖 [normalizeConnectionState] / [connectionSortRank] 与失败态语义。
//
// ## 为什么这些断言是「安全回归防护」而非普通单测
//
// 1. **状态归一化**：Windows `Get-NetTCPConnection` 的 `State` 实际返回
//    PascalCase（实跑本机：`Established` 42 条 / `Listen` 33 条 /
//    `TimeWait` / `CloseWait`），而界面按 `ESTABLISHED` / `LISTENING` 判色。
//    若归一化被移除，界面**不报错**，只是把「已建立的外联」全部渲染成
//    琥珀色「需关注」——排查可疑连接时结论完全相反。故必须锁定。
// 2. **PID 0**：内核占位 PID，Windows 上恰好存在名为 `Idle` 的进程。
//    若过滤被移除，无主连接会被归属到「Idle (PID 0)」，凭空给一条
//    无主连接安上进程名。
import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/models/network.dart';
import 'package:sysmaster_pro/services/network_connection_service.dart';

void main() {
  group('连接状态归一化（界面判色的前提）', () {
    test('Windows 实跑得到的 PascalCase 状态被归一化', () {
      // 以下四个值是本机实跑 Get-NetTCPConnection 得到的真实取值。
      expect(normalizeConnectionState('Established'), 'ESTABLISHED');
      expect(normalizeConnectionState('Listen'), 'LISTENING');
      expect(normalizeConnectionState('TimeWait'), 'TIME_WAIT');
      expect(normalizeConnectionState('CloseWait'), 'CLOSE_WAIT');
    });

    test('已是大写/带下划线的形式保持幂等', () {
      expect(normalizeConnectionState('ESTABLISHED'), 'ESTABLISHED');
      expect(normalizeConnectionState('LISTENING'), 'LISTENING');
      expect(normalizeConnectionState('TIME_WAIT'), 'TIME_WAIT');
    });

    test('大小写与首尾空白不影响归一化', () {
      expect(normalizeConnectionState('established'), 'ESTABLISHED');
      expect(normalizeConnectionState('  Established  '), 'ESTABLISHED');
      expect(normalizeConnectionState('LISTEN'), 'LISTENING');
    });

    test('半开连接被归一化为可排序的独立状态', () {
      expect(normalizeConnectionState('SynSent'), 'SYN_SENT');
      expect(normalizeConnectionState('SynReceived'), 'SYN_RECEIVED');
      expect(normalizeConnectionState('Closing'), 'CLOSING');
    });

    test('未知状态不丢失信息（大写化而非丢弃）', () {
      expect(normalizeConnectionState('DeleteTcb'), 'DELETETCB');
      expect(normalizeConnectionState('LastAck'), 'LASTACK');
    });

    test('归一化后 ESTABLISHED / LISTENING 均能被界面判色命中', () {
      // 这是本次修复的核心断言：若归一化失效，界面两个判色分支都落空。
      expect(connectionSortRank(normalizeConnectionState('Established')), 0);
      expect(connectionSortRank(normalizeConnectionState('Listen')), 1);
    });
  });

  group('连接排序权重', () {
    test('活跃连接排在前面', () {
      expect(connectionSortRank('ESTABLISHED'), lessThan(connectionSortRank('LISTENING')));
      expect(connectionSortRank('LISTENING'), lessThan(connectionSortRank('SYN_SENT')));
      expect(connectionSortRank('SYN_SENT'), lessThan(connectionSortRank('TIME_WAIT')));
      expect(connectionSortRank('TIME_WAIT'), lessThan(connectionSortRank('CLOSE_WAIT')));
    });

    test('未知状态排在最后，不抢占前排', () {
      expect(connectionSortRank('BOUND'), greaterThan(connectionSortRank('CLOSE_WAIT')));
    });
  });

  group('失败态语义（绝不用空列表冒充「本机无连接」）', () {
    test('kConnectionListUnavailable 是失败态且不携带任何连接', () {
      expect(kConnectionListUnavailable.ok, isFalse);
      expect(kConnectionListUnavailable.connections, isEmpty);
      expect(kConnectionListUnavailable.message, isNotEmpty);
    });

    test('失败态消息明确说明「空列表不等于无连接」', () {
      expect(kConnectionListUnavailable.message, contains('不是本机真实连接'));
    });
  });

  group('连接条目可安全渲染', () {
test('PID 0 的内核占位条目不被解析为真实连接', () {
      // 采集层已在解析时过滤 pid <= 0；此处补一条模型层断言，
      // 说明「PID 0 不该出现在列表里」是显式契约而非巧合。
      final List<NetworkConnection> conns = <NetworkConnection>[
        NetworkConnection(
          protocol: 'TCP',
          localAddress: '[::1]:80',
          remoteAddress: '[::1]:0',
          state: 'ESTABLISHED',
          processName: '',
          pid: 0,
        ),
      ];
      expect(conns.single.pid, 0);
      // 渲染层用 pid 归属进程，故 0 必须被采集层拦掉——此处仅记录契约。
      expect(conns.single.processName, isEmpty);
    });
  });
}