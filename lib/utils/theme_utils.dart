// 文件名: theme_utils.dart
// 版本: 1.0.10
// 更新日期: 2025-12-14
// 作者: Sut
// 描述: SysMaster-Pro 主题工具类，定义应用的配色、文字等格式
import 'package:flutter/material.dart';

// 主题模式枚举
enum AppThemeMode {
  light,
  dark,
}

// 应用主题配置类
class AppTheme {
  // 主色调
  static const Color primaryColor = Color(0xFF3B82F6);
  static const Color primaryColorVariant1 = Color(0xFF2563EB);
  static const Color primaryColorVariant2 = Color(0xFF1D4ED8);
  // 辅助色
  static const Color successColor = Color(0xFF10B981);
  static const Color warningColor = Color(0xFFF59E0B);
  static const Color errorColor = Color(0xFFEF4444);
  static const Color infoColor = Color(0xFF3B82F6);
  // 浅色主题配色
  static const Color lightBackgroundColor = Color(0xFFF3F4F6);
  static const Color lightCardBackgroundColor = Color(0xFFFFFFFF);
  static const Color lightTextColor = Color(0xFF111827);
  static const Color lightSecondaryTextColor = Color(0xFF6B7280);
  static const Color lightBorderColor = Color(0xFFE5E7EB);
  static const Color lightDisabledColor = Color(0xFFD1D5DB);
  // 深色主题配色
  static const Color darkBackgroundColor = Color(0xFF1F2937);
  static const Color darkCardBackgroundColor = Color(0xFF374151);
  static const Color darkTextColor = Color(0xFFF9FAFB);
  static const Color darkSecondaryTextColor = Color(0xFFD1D5DB);
  static const Color darkBorderColor = Color(0xFF4B5563);
  // 字体色
  static const String fontFamily = 'Segoe UI, Arial, sans-serif';

  // 根据主题模式获取对应的主题数据
  static ThemeData getThemeData(AppThemeMode themeMode) {
    final isDark = themeMode == AppThemeMode.dark;
    return ThemeData(
      // 主题亮度
      brightness: isDark ? Brightness.dark : Brightness.light,
      // 主色调
      primaryColor: primaryColor,
      primarySwatch: Colors.blue,
      // 背景色
      scaffoldBackgroundColor:
          isDark ? darkBackgroundColor : lightBackgroundColor,
      // 卡片背景色
      cardColor: isDark ? darkCardBackgroundColor : lightCardBackgroundColor,
      // 文本颜色
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: isDark ? darkTextColor : lightTextColor,
          fontFamily: fontFamily,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w500,
          color: isDark ? darkTextColor : lightTextColor,
          fontFamily: fontFamily,
        ),
        headlineSmall: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: isDark ? darkTextColor : lightTextColor,
          fontFamily: fontFamily,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: isDark ? darkTextColor : lightTextColor,
          fontFamily: fontFamily,
          height: 1.6,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: isDark ? darkSecondaryTextColor : lightSecondaryTextColor,
          fontFamily: fontFamily,
          height: 1.6,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: isDark ? darkSecondaryTextColor : lightSecondaryTextColor,
          fontFamily: fontFamily,
          height: 1.4,
        ),
      ),
      // 按钮样式
      buttonTheme: ButtonThemeData(
        buttonColor: primaryColor,
        textTheme: ButtonTextTheme.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      // 输入框样式
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(
            color: isDark ? darkBorderColor : lightBorderColor,
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(
            color: primaryColor,
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: BorderSide(
            color: isDark ? darkBorderColor : lightBorderColor,
            width: 1,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        hintStyle: TextStyle(
          color: isDark ? darkSecondaryTextColor : lightSecondaryTextColor,
        ),
      ),
      // 分割线颜色
      dividerColor: isDark ? darkBorderColor : lightBorderColor,
      // 应用字体颜色
      fontFamily: fontFamily,
      // 视觉密度
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
  }
}
