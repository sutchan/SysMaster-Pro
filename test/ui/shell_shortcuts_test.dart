// 全局快捷键契约 · 回归测试（v1.8.163）
//
// ## 为什么这是回归防护而非普通单测
//
// T-23 把 `main.dart` 拆成 `MainShell` + `AppController` 时，**静默改写了
// 快捷键契约**：原绑定为 `Ctrl+K` / `Ctrl+Shift+O` / `Ctrl+Shift+C` /
// `Ctrl+Shift+M`（后三者均要求 Shift），重构后变成 `Ctrl+K` / `Ctrl+Q` /
// `Ctrl+M`，判别式中**根本没有 isShiftPressed**，且 `Ctrl+Shift+C`
// （秒级跳 C 盘清理页）的功能被整体删除、无任何替代入口。
//
// 后果不是「少了个功能」而是三重的静默错误：
//   ① 顶栏 tooltip 仍写「Ctrl+Shift+O」——**UI 断言了一个不存在的绑定**
//      （本项目「虚假成功提示」家族的第 5 个形态：死提示）；
//   ② `Ctrl+Shift+Q/M` 因未判别 Shift 也会误触发；
//   ③ `docs/tasks.md` §3 的 T-11 验证清单与实现双向不符。
//
// 这类缺陷对既有全部护栏都是隐形的：括号平衡绿、禁用 API 绿、未使用变量绿、
// 重复声明绿、`flutter analyze` 绿（`handleShellKeyEvent` 类型完全正确，
// 只是**绑定集合**变了）、既有 67 个用例全绿。它是**跨文件语义一致性**
// 缺陷——「A 文件的字符串」与「B 文件的分支」之间的约束。
//
// ## 为什么用「读源码做字符串断言」而不是模拟按键
//
// 直接驱动 `handleShellKeyEvent` 需要模拟 `HardwareKeyboard` 的修饰键状态
// （`simulateKeyDownEvent` + 手动 press/release control），而本机**无 Flutter
// 工具链**（第 6 次探测确认 `E:` 盘不可访问），无法验证该模拟在
// `flutter_test` 下能否正确驱动。按项目纪律「工具链不可用时不做未经验证的
// 高风险改动」——**盲写一个编译不过或行为不符的测试会让 CI 直接红**。
//
// 故本文件采用源码级断言：它**只依赖 dart:io 的文件读取**，不涉及任何
// Flutter 平台通道，编译风险极低，且同样能锁住「文档化契约 ⇄ 实现分支」
// 这个真正的失效点。等工具链可用后，应再补一层真实按键模拟测试。
//
// 另有等价的 CI 侧防护：`build/shortcut_contract_scan.cjs`
// （已注入真实缺陷自证有效），两者互为冗余。

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 读取主壳按键处理源码（已剥离注释，避免把缺陷说明当成实现）。
String readShellKeysSource() {
  final File file = File('lib/ui/main_shell_keys.dart');
  expect(file.existsSync(), isTrue, reason: '未找到 lib/ui/main_shell_keys.dart');
  return file
      .readAsStringSync()
      .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), ' ')
      .split('\n')
      .map((String l) => l.replaceFirst(RegExp(r'//.*$'), ''))
      .join('\n');
}

/// 读取 UI 文案源码（同样剥离注释）。
String readUiSource(String relativePath) {
  final File file = File(relativePath);
  expect(file.existsSync(), isTrue, reason: '未找到 $relativePath');
  return file
      .readAsStringSync()
      .split('\n')
      .map((String l) => l.replaceFirst(RegExp(r'//.*$'), ''))
      .join('\n');
}

void main() {
  group('已文档化的快捷键契约（docs/tasks.md §3 · T-11）均有实现分支', () {
    late String src;

    setUp(() {
      src = readShellKeysSource();
    });

    test('Ctrl+K：命令面板', () {
      expect(src, contains('LogicalKeyboardKey.keyK'));
    });

    test('Ctrl+Shift+O：一键体检，且判别式确实要求 Shift', () {
      // 必须匹配「keyO 与 shift 同时判断」这一形态；
      // 若写成裸 `key == keyO` 则 Ctrl+O 也会误触发。
      expect(
        src,
        matches(RegExp(r'key\s*==\s*LogicalKeyboardKey\.keyO\s*&&\s*shift')),
        reason: 'Ctrl+Shift+O 分支丢失，或未判别 Shift',
      );
    });

    test('Ctrl+Shift+C：跳 C 盘清理页（T-23 重构时曾整体丢失）', () {
      expect(
        src,
        matches(RegExp(r'key\s*==\s*LogicalKeyboardKey\.keyC\s*&&\s*shift')),
        reason: 'Ctrl+Shift+C 分支丢失，或未判别 Shift',
      );
    });

    test('Ctrl+Shift+M：内存深度整理', () {
      expect(src, contains('LogicalKeyboardKey.keyM'));
    });

    test('修饰键被真实读取（判别式中必须出现 isShiftPressed）', () {
      // T-23 的判别式里根本没有 Shift，导致 Ctrl+Shift+Q/M 误触发。
      expect(src, contains('isShiftPressed'));
    });

    test('键盘活动会刷新空闲基准（否则纯键盘用户被误判为空闲）', () {
      // 缺这一句 ⇒ 只用键盘操作的用户空闲基准永不刷新 ⇒ 15 分钟后
      // 空闲触发器回收其**正在使用**的前台进程工作集（EmptyWorkingSet）。
      expect(
        src,
        contains('notifyUserActivity()'),
        reason: '键盘事件未喂入空闲基准，纯键盘用户会被触发工作集回收',
      );
    });
  });

  group('UI 文案声明的组合键必须真实存在（死提示防护）', () {
    test('顶栏一键体检 tooltip 声明的 Ctrl+Shift+O 有实现分支', () {
      final String topBar = readUiSource('lib/ui/app_top_bar.dart');
      expect(topBar, contains('Ctrl+Shift+O'));
      // tooltip 的组合键必须在实现里以「要求 Shift」的形态出现。
      expect(
        readShellKeysSource(),
        matches(RegExp(r'key\s*==\s*LogicalKeyboardKey\.keyO\s*&&\s*shift')),
      );
    });

    test('UI 中不存在指向未实现按键的组合键声明', () {
      // 收集实现中真实存在的「(键, 是否要求 Shift)」对。
      final String src = readShellKeysSource();
      final Set<String> impl = <String>{
        ...RegExp(r'key\s*==\s*LogicalKeyboardKey\.key([A-Za-z0-9])\s*&&\s*shift')
            .allMatches(src)
            .map((RegExpMatch m) => 'SHIFT+${m.group(1)!.toUpperCase()}'),
        ...RegExp(r'key\s*==\s*LogicalKeyboardKey\.key([A-Za-z0-9])\s*\)')
            .allMatches(src)
            .map((RegExpMatch m) => m.group(1)!.toUpperCase()),
      };

      // 扫描全库 UI 文案里的 Ctrl+X / Ctrl+Shift+X 声明。
      final List<String> offenders = <String>[];
      for (final String path in <String>[
        'lib/ui/app_top_bar.dart',
        'lib/ui/command_palette.dart',
        'lib/ui/main_shell_keys.dart',
      ]) {
        final String ui = readUiSource(path);
        for (final RegExpMatch m
            in RegExp(r'Ctrl\s*\+\s*(Shift\s*\+\s*)?([A-Za-z0-9])')
                .allMatches(ui)) {
          final bool shift = m.group(1) != null;
          final String combo =
              shift ? 'SHIFT+${m.group(2)!.toUpperCase()}' : m.group(2)!.toUpperCase();
          if (!impl.contains(combo)) {
            offenders.add('$path: Ctrl+${shift ? 'Shift+' : ''}${m.group(2)}');
          }
        }
      }

      expect(
        offenders,
        isEmpty,
        reason: 'UI 声明了不存在的快捷键绑定（死提示）：${offenders.join(', ')}',
      );
    });
  });
}
