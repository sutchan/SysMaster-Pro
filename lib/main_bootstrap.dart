// 应用启动引导：全局错误捕获、窗口管理器初始化与窗口状态监听。
// 从 main.dart 按职责拆出（part 同库，见仓库拆分惯例），无独立导入。
part of 'main.dart';

// 全局错误捕获（代码审查 §12）：框架错误与孤立 async 错误统一脱敏后写入日志，
// 并提供 release 模式下的友好错误界面，避免红屏暴露内部信息。
void _installErrorHandlers() {
  FlutterError.onError = (details) {
    // 框架层（build/layout/paint）错误
    LogManager().logError(
      ErrorMessageSanitizer.sanitize(details.exceptionAsString()),
      'FlutterError',
    );
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    // 未被 Flutter 捕获的孤立 async 错误
    LogManager().logError(
      ErrorMessageSanitizer.sanitize(error.toString()),
      'PlatformDispatcher',
      stack,
    );
    return true;
  };

  // release 模式用友好错误界面替换默认红屏（§12），详细错误已脱敏入日志。
  // 必须在此处（runApp 前）设置一次：写在 MyApp.build() 中属于全局副作用，
  // 每次重建都会重复赋值。
  ErrorWidget.builder = (details) {
    if (kDebugMode) return Center(child: Text(details.exceptionAsString()));
    return const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            '发生未知错误，应用已记录该问题。请重启后重试。',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  };
}

// 窗口管理器初始化：恢复上次保存的窗口位置/尺寸/最大化状态。
// 任何失败都不能阻塞应用启动（回退到原生默认窗口参数，原生模板
// 首帧后自行 Show 窗口，因此插件初始化失败时窗口仍正常显示）。
Future<void> _initWindow() async {
  try {
    await windowManager.ensureInitialized();
    final state = await WindowStateService().loadWindowState();
    const nativeDefaults = Size(1280, 720);
    final options = WindowOptions(
      title: 'SysMaster-Pro',
      size: state == null ? nativeDefaults : null,
      minimumSize: const Size(
        WindowStateData.minWidth,
        WindowStateData.minHeight,
      ),
    );
    // 官方用法：不 await，回调在窗口就绪时触发后再显示，
    // 避免默认尺寸窗口在启动瞬间闪现后跳位
    windowManager.waitUntilReadyToShow(options, () async {
      try {
        if (state != null) {
          await windowManager.setBounds(
            Rect.fromLTWH(state.x, state.y, state.width, state.height),
          );
          if (state.isMaximized) await windowManager.maximize();
        }
        await windowManager.show();
        await windowManager.focus();
      } on Object catch (e) {
        await LogManager().logError('恢复窗口状态失败: $e', 'MainApp');
        await windowManager.show();
      }
    });
    // 拦截系统关闭事件，先持久化窗口状态再销毁窗口
    await windowManager.setPreventClose(true);
    windowManager.addListener(_AppWindowListener());
  } on Object catch (e) {
    await LogManager().logError('窗口管理初始化失败: $e', 'MainApp');
  }
}

/// 窗口事件监听器：移动/缩放/最大化切换时防抖保存，关闭时立即保存后销毁。
class _AppWindowListener with WindowListener {
  // 防抖定时器：拖动/缩放事件密集，延迟合并为一次磁盘写入
  Timer? _debounce;
  bool _closing = false;

  // 停顿 800ms 后保存一次最终状态
  void _scheduleSave() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 800), _saveState);
  }

  @override
  void onWindowMove() => _scheduleSave();

  @override
  void onWindowResize() => _scheduleSave();

  @override
  void onWindowMaximize() => _scheduleSave();

  @override
  void onWindowUnmaximize() => _scheduleSave();

  @override
  Future<void> onWindowClose() async {
    if (_closing) return;
    _closing = true;
    _debounce?.cancel();
    await windowManager.hide();
    await _saveState();
    await windowManager.destroy();
  }

  // 读取当前窗口边界并持久化；最大化时保留正常态边界，
  // 以便下次还原（取消最大化）时回到正确布局
  Future<void> _saveState() async {
    try {
      // 最小化时 Windows 返回图标化边界（约 -32000），保存会导致下次启动窗口跑出屏幕
      if (await windowManager.isMinimized()) return;
      final WindowStateData next;
      if (await windowManager.isMaximized()) {
        final previous = await WindowStateService().loadWindowState();
        next =
            (previous ??
                    const WindowStateData(
                      x: 10,
                      y: 10,
                      width: 1280,
                      height: 720,
                    ))
                .withMaximized(true);
      } else {
        final bounds = await windowManager.getBounds();
        next = WindowStateData(
          x: bounds.left,
          y: bounds.top,
          width: bounds.width,
          height: bounds.height,
        );
      }
      await WindowStateService().saveWindowState(next);
    } on Object catch (e) {
      await LogManager().logError('保存窗口状态失败: $e', 'MainApp');
    }
  }
}
