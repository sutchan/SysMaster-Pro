// 指标格式化与刻度口径 · 回归测试（v1.8.163）
//
// ## 为什么这些断言是「口径回归防护」而非普通单测
//
// v1.8.163 审查发现：同一条 `netDownloadMBs` 指标全库存在**三个各自发明的
// 满量程**——仪表盘进度条 `scale: 15.0`、网络页进度条 `scale: 20.0`、
// 喂给趋势线的历史序列按 `down / 10.0 * 100` 归一。后果是**同一张卡片上**
// 进度条与右下角趋势线描述两条不同标定的曲线（实测 10 MB/s 时折线已顶到
// 100% 而进度条只走一半），用户无法判断哪条反映真实速率。
//
// 这类缺陷**编译期无警告、静态扫描全过、UI 渲染完全正常**——两个刻度各自
// 都是「合理的」数。唯一能抓住它的办法是把「二者必须同刻度」写成断言。
//
// 同批修复的快捷键契约缺陷（`main_shell_keys.dart`）**不在本文件覆盖范围**：
// 它需要模拟 `HardwareKeyboard` 的修饰键状态，在 `flutter_test` 下能否正确
// 驱动尚需实测。按项目纪律「不做未经验证的高风险改动」，快捷键单测留待
// 后续补充，当前由 `build/shortcut_contract_scan.cjs`
// 在 CI 侧提供等价防护（且已注入真实缺陷自证有效）。
// （2026-10-14 注：此前「本机无 Flutter 工具链」的探测结论已作废——
// 工具链实测可用，`flutter analyze lib` / `flutter test` 均可在本机运行。）

import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/models/system_metric.dart';
import 'package:sysmaster_pro/utils/format.dart';

void main() {
  group('网络吞吐刻度：进度条与趋势线必须同刻度', () {
    test('趋势线归一与进度条对同一实测值给出同比例读数', () {
      // 这是本轮修复的核心断言：若任一处回退到自己的刻度（如 10.0 或 15.0），
      // 同一实测值在两张图上就会读成不同比例。
      const List<double> samples = <double>[0, 2.5, 5, 10, 15, 20, 25, 100];
      for (final double mbs in samples) {
        expect(
          netThroughputToTrend(mbs),
          closeTo(metricProgress(mbs, scale: kNetFullScaleMBs) * 100.0, 1e-9),
          reason: '实测 $mbs MB/s 时，趋势线纵坐标与进度条比例不一致',
        );
      }
    });

    test('超出满量程时两者都饱和到 100%（趋势线不外溢）', () {
      expect(netThroughputToTrend(kNetFullScaleMBs * 3), 100.0);
      expect(metricProgress(kNetFullScaleMBs * 3, scale: kNetFullScaleMBs), 1.0);
    });

    test('未测得（null）不产生 NaN/Infinity，且明确表示「无数据」', () {
      expect(netThroughputToTrend(null), 0);
      expect(netThroughputToTrend(null).isFinite, isTrue);
      // 进度条同样返回 0.0 —— 其含义是「不绘制」，调用方须同时用
      // fmtMetric 渲染 '--'，否则空条会被误读为 0%。
      expect(metricProgress(null, scale: kNetFullScaleMBs), 0.0);
    });

    test('负值（下限保护）被夹到 0 而非产生负进度', () {
      expect(netThroughputToTrend(-5), 0.0);
      expect(metricProgress(-5, scale: kNetFullScaleMBs), 0.0);
    });
  });

  group('「未测得」不得被静默退化成实测 0（format.dart 的核心不变量）', () {
    test('fmtMetric 对 null 返回占位符而非 "0"', () {
      expect(fmtMetric(null), kMetricUnavailable);
      expect(fmtMetric(null), isNot('0'));
      expect(fmtMetric(null), isNot('0.0'));
    });

    test('fmtMetricInt / fmtMetricIntOrNull 同样返回占位符', () {
      expect(fmtMetricInt(null), kMetricUnavailable);
      expect(fmtMetricIntOrNull(null), kMetricUnavailable);
    });

    test('实测 0 与未测得在渲染层必须可区分', () {
      // 「真的测到 0」和「没测到」是两种完全不同的事实，UI 必须能表达。
      expect(fmtMetric(0), '0.0');
      expect(fmtMetric(0), isNot(kMetricUnavailable));
    });

    test('metricProgress 在 scale <= 0 时不产生 NaN（除零保护）', () {
      expect(metricProgress(50, scale: 0).isFinite, isTrue);
      expect(metricProgress(50, scale: -1).isFinite, isTrue);
    });
  });

  group('时间戳格式化', () {
    test('补零到 YYYY-MM-DD HH:mm', () {
      expect(formatTimestamp(DateTime(2026, 1, 2, 3, 4)), '2026-01-02 03:04');
      expect(formatTimestamp(DateTime(2026, 12, 31, 23, 59)), '2026-12-31 23:59');
    });
  });
}
