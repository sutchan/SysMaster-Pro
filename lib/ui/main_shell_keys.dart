// lib/ui/main_shell_keys.dart v1.8.163
// 主壳键盘快捷键处理（T-23）：从 _MainShellState._handleKeyEvent 抽出，
// 便于 Shell 文件控制在 200 行内。
//
// ⚠️ v1.8.163 审查修复：**快捷键契约在 T-23 重构中被静默改写**。
// 重构前的 `main.dart::_handleKeyEvent` 绑定的是
// `Ctrl+K` / `Ctrl+Shift+O` / `Ctrl+Shift+C` / `Ctrl+Shift+M`
// （后者三个**均要求 Shift**），重构后被换成 `Ctrl+K` / `Ctrl+Q` / `Ctrl+M`
// —— 判别式里**根本没有 isShiftPressed**，且 `Ctrl+Shift+C`（秒级跳清理页）
// 的功能被整体删除、无任何替代入口。后果有三：
//   ① 顶栏一键体检按钮的 tooltip 仍写「Ctrl+Shift+O」，而该组合键已无效
//      —— **UI 断言了一个不存在的绑定**（本项目「虚假成功提示」家族的
//      第 5 个形态：死提示）；
//   ② `Ctrl+Shift+Q/M` 因未判别 Shift 也会误触发；
//   ③ `docs/tasks.md` §3 的 T-11 验证清单与实际实现双向不符。
// 现恢复**已文档化**的契约（K / Shift+O / Shift+C / Shift+M），
// 并保留 v1.8.162 起可用的 Ctrl+Q / Ctrl+M 作为别名，两者同时生效。
//
// 另：**键盘活动必须刷新空闲基准**（T-13）。
// 重构时 `handleShellKeyEvent` 漏掉了 `_idleTrigger.notifyUserActivity()`，
// 只剩指针事件（main_shell_layout.dart 的 Listener）在喂。
// 后果不是「少了个功能」而是**反效果**：只用键盘操作（命令面板里打字、
// 各页搜索框输入）而完全不碰鼠标的用户，空闲基准永不刷新 ⇒ 15 分钟后
// 被判为「空闲」⇒ 空闲触发器回收**正在使用的前台进程工作集**
// （kernel32!EmptyWorkingSet），用户正在用着的东西被强行换出物理内存。

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/app_controller.dart';

/// 处理主壳全局快捷键。
///
/// | 组合键 | 动作 |
///| :-- | :-- |
///| `Ctrl/Cmd + K` | 打开命令面板 |
///| `Ctrl/Cmd + Shift + O` | 一键体检（`Ctrl+Q` 为别名） |
///| `Ctrl/Cmd + Shift + C` | 跳转到 C 盘清理页 |
///| `Ctrl/Cmd + Shift + M` | 内存深度整理（`Ctrl+M` 为别名） |
///
/// ⚠️ **任何 UI 上声明的快捷键都必须在此实现，且反之亦然。**
/// 二者不一致即为「UI 断言了不存在的行为」——`build/shortcut_contract_scan.cjs`
/// 会对全库做交叉校验（从本文件提取绑定、从 tooltip/文案提取声明）。
KeyEventResult handleShellKeyEvent({
  required FocusNode node,
  required KeyEvent event,
  required AppController controller,
  required VoidCallback openCommandPalette,
  required VoidCallback quickOptimize,
  required VoidCallback navigateCleaner,
}) {
  if (event is! KeyDownEvent) return KeyEventResult.ignored;

  final HardwareKeyboard kb = HardwareKeyboard.instance;
  if (!kb.isControlPressed && !kb.isMetaPressed) return KeyEventResult.ignored;

  // T-13：**键盘活动同样刷新空闲基准**。必须放在修饰键判定之前——
  // 用户在搜索框里打字时不按 Ctrl，若只在命中快捷键时才刷新，
  // 则纯键盘输入永远不会被识别为「活动」。
  controller.notifyUserActivity();

  final bool shift = kb.isShiftPressed;
  final LogicalKeyboardKey key = event.logicalKey;

  if (key == LogicalKeyboardKey.keyK) {
    openCommandPalette();
    return KeyEventResult.handled;
  }
  // Shift+O / Q 均为「一键体检」。
  if (key == LogicalKeyboardKey.keyO && shift) {
    quickOptimize();
    return KeyEventResult.handled;
  }
  if (key == LogicalKeyboardKey.keyQ && !shift) {
    quickOptimize();
    return KeyEventResult.handled;
  }
  // Shift+C：秒级跳转到 C 盘清理页（重构时丢失，此处恢复）。
  if (key == LogicalKeyboardKey.keyC && shift) {
    navigateCleaner();
    return KeyEventResult.handled;
  }
  // Shift+M / M 均为「内存深度整理」。
  if (key == LogicalKeyboardKey.keyM) {
    unawaited(controller.trimMemory());
    return KeyEventResult.handled;
  }
  return KeyEventResult.ignored;
}
