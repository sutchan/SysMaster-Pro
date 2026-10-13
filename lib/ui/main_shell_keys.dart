// lib/ui/main_shell_keys.dart v1.8.162
// 主壳键盘快捷键处理（T-23）：从 _MainShellState._handleKeyEvent 抽出，
// 便于 Shell 文件控制在 200 行内。语义与原实现一致：Ctrl/Cmd + K/Q/M。

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controllers/app_controller.dart';

/// 处理主壳全局快捷键。
///
/// - Ctrl/Cmd+K：打开命令面板
/// - Ctrl/Cmd+Q：一键体检
/// - Ctrl/Cmd+M：内存深度整理
KeyEventResult handleShellKeyEvent({
  required FocusNode node,
  required KeyEvent event,
  required AppController controller,
  required VoidCallback openCommandPalette,
  required VoidCallback quickOptimize,
}) {
  if (HardwareKeyboard.instance.isControlPressed ||
      HardwareKeyboard.instance.isMetaPressed) {
    if (event is KeyDownEvent) {
      if (event.logicalKey == LogicalKeyboardKey.keyK) {
        openCommandPalette();
        return KeyEventResult.handled;
      } else if (event.logicalKey == LogicalKeyboardKey.keyQ) {
        quickOptimize();
        return KeyEventResult.handled;
      } else if (event.logicalKey == LogicalKeyboardKey.keyM) {
        unawaited(controller.trimMemory());
        return KeyEventResult.handled;
      }
    }
  }
  return KeyEventResult.ignored;
}
