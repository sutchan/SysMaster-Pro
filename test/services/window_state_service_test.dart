import 'package:flutter_test/flutter_test.dart';
import 'package:sysmaster_pro/services/system/window_state_service.dart';

void main() {
  test('testWindowStateRoundtripKeepsAllFields', () {
    const state = WindowStateData(
      x: -1920,
      y: 120,
      width: 1280,
      height: 720,
      isMaximized: false,
    );
    final restored = WindowStateData.fromJson(state.toJson());
    expect(restored, isNotNull);
    expect(restored!.x, -1920);
    expect(restored.y, 120);
    expect(restored.width, 1280);
    expect(restored.height, 720);
    expect(restored.isMaximized, false);
  });

  test('testWindowStateFromJsonRejectsNonMapAndMissingFields', () {
    expect(WindowStateData.fromJson('not-a-map'), isNull);
    expect(WindowStateData.fromJson(<String, dynamic>{}), isNull);
    expect(WindowStateData.fromJson(const {'x': 1.0, 'y': 2.0}), isNull);
    expect(
      WindowStateData.fromJson(const {
        'x': 'left',
        'y': 2.0,
        'width': 100.0,
        'height': 100.0,
      }),
      isNull,
    );
  });

  test('testWindowStateFromJsonClampsTooSmallSize', () {
    final restored = WindowStateData.fromJson(const {
      'x': 50.0,
      'y': 60.0,
      'width': 1.0,
      'height': 2.0,
    });
    expect(restored!.width, WindowStateData.minWidth);
    expect(restored.height, WindowStateData.minHeight);
  });

  test('testWindowStateFromJsonRejectsNonFiniteValues', () {
    expect(
      WindowStateData.fromJson(<String, dynamic>{
        'x': double.nan,
        'y': 0.0,
        'width': 1280.0,
        'height': 720.0,
      }),
      isNull,
    );
  });

  test('testWindowStateIsMaximizedDefaultsFalse', () {
    final restored = WindowStateData.fromJson(const {
      'x': 0.0,
      'y': 0.0,
      'width': 800.0,
      'height': 600.0,
    });
    expect(restored!.isMaximized, false);
  });

  test('testWindowStateWithMaximizedPreservesNormalBounds', () {
    const state = WindowStateData(x: 10, y: 20, width: 900, height: 650);
    final maximized = state.withMaximized(true);
    expect(maximized.isMaximized, true);
    expect(maximized.x, 10);
    expect(maximized.y, 20);
    expect(maximized.width, 900);
    expect(maximized.height, 650);
  });
}
