// 鏂囦欢鍚? theme_utils.dart
// 鐗堟湰: 1.0.10
// 鏇存柊鏃ユ湡: 2025-12-14
// 浣滆€? Sut
// 鎻忚堪: SysMaster-Pro 涓婚宸ュ叿绫伙紝瀹氫箟搴旂敤鐨勯厤鑹层€佹枃瀛楃瓑鏍煎紡
import 'package:flutter/material.dart';

// 涓婚妯″紡鏋氫妇
enum AppThemeMode {
  light,
  dark,
}

// 搴旂敤涓婚閰嶇疆绫?
class AppTheme {
  // 涓昏壊璋?
  static const Color primaryColor = Color(0xFF3B82F6);
  static const Color primaryColorVariant1 = Color(0xFF2563EB);
  static const Color primaryColorVariant2 = Color(0xFF1D4ED8);
  // 杈呭姪鑹?
  static const Color successColor = Color(0xFF10B981);
  static const Color warningColor = Color(0xFFF59E0B);
  static const Color errorColor = Color(0xFFEF4444);
  static const Color infoColor = Color(0xFF3B82F6);
  // 娴呰壊涓婚閰嶈壊
  static const Color lightBackgroundColor = Color(0xFFF3F4F6);
  static const Color lightCardBackgroundColor = Color(0xFFFFFFFF);
  static const Color lightTextColor = Color(0xFF111827);
  static const Color lightSecondaryTextColor = Color(0xFF6B7280);
  static const Color lightBorderColor = Color(0xFFE5E7EB);
  static const Color lightDisabledColor = Color(0xFFD1D5DB);
  // 娣辫壊涓婚閰嶈壊
  static const Color darkBackgroundColor = Color(0xFF1F2937);
  static const Color darkCardBackgroundColor = Color(0xFF374151);
  static const Color darkTextColor = Color(0xFFF9FAFB);
  static const Color darkSecondaryTextColor = Color(0xFFD1D5DB);
  static const Color darkBorderColor = Color(0xFF4B5563);
  // 瀛椾綋鑹?
  static const String fontFamily = 'Segoe UI, Arial, sans-serif';

  // 鏍规嵁涓婚妯″紡鑾峰彇瀵瑰簲鐨勪富棰樻暟鎹?
  static ThemeData getThemeData(AppThemeMode themeMode) {
    final isDark = themeMode == AppThemeMode.dark;
    return ThemeData(
      // 涓婚浜害
      brightness: isDark ? Brightness.dark : Brightness.light,
      // 涓昏壊璋?
      primaryColor: primaryColor,
      primarySwatch: Colors.blue,
      // 鑳屾櫙鑹?
      scaffoldBackgroundColor:
          isDark ? darkBackgroundColor : lightBackgroundColor,
      // 鍗＄墖鑳屾櫙鑹?
      cardColor: isDark ? darkCardBackgroundColor : lightCardBackgroundColor,
      // 鏂囨湰棰滆壊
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
      // 鎸夐挳鏍峰紡
      buttonTheme: ButtonThemeData(
        buttonColor: primaryColor,
        textTheme: ButtonTextTheme.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      // 杈撳叆妗嗘牱寮?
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
      // 鍒嗗壊绾块鑹?
      dividerColor: isDark ? darkBorderColor : lightBorderColor,
      // 搴旂敤瀛椾綋棰滆壊
      fontFamily: fontFamily,
      // 瑙嗚瀵嗗害
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
  }
}

