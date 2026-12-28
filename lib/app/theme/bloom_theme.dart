import 'package:flutter/material.dart';

abstract final class BloomColors {
  static const skyTop = Color(0xFF79D8F2);
  static const skyBottom = Color(0xFFD7D0FF);
  static const ink = Color(0xFF27305F);
  static const cream = Color(0xFFFFF9E8);
  static const mint = Color(0xFF52D6A4);
  static const aqua = Color(0xFF48CBE2);
  static const coral = Color(0xFFFF7183);
  static const lemon = Color(0xFFFFD65B);
  static const lavender = Color(0xFFA78AF1);
  static const deepMint = Color(0xFF169F7E);
}

abstract final class BloomTheme {
  static const _fontFallbacks = <String>[
    'NotoSansArabic',
    'NotoSansDevanagari',
    'Noto Sans JP',
    'Noto Sans SC',
    'Noto Sans TC',
    'Noto Sans KR',
    'Noto Sans Symbols 2',
  ];

  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: 'NotoSans',
    // Also covers plain text styles that only inherit the family.
    fontFamilyFallback: _fontFallbacks,
    colorScheme: ColorScheme.fromSeed(
      seedColor: BloomColors.mint,
      primary: BloomColors.deepMint,
      secondary: BloomColors.coral,
      surface: BloomColors.cream,
    ),
    scaffoldBackgroundColor: BloomColors.skyTop,
    textTheme: const TextTheme(
      displayLarge: TextStyle(
        fontSize: 52,
        fontWeight: FontWeight.w900,
        letterSpacing: -2.5,
        height: .92,
        color: BloomColors.ink,
        fontFamilyFallback: _fontFallbacks,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w900,
        color: BloomColors.ink,
        fontFamilyFallback: _fontFallbacks,
      ),
      titleLarge: TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.w800,
        color: BloomColors.ink,
        fontFamilyFallback: _fontFallbacks,
      ),
      bodyLarge: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        color: BloomColors.ink,
        fontFamilyFallback: _fontFallbacks,
      ),
      labelLarge: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w900,
        color: Colors.white,
        fontFamilyFallback: _fontFallbacks,
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.transparent,
      modalBackgroundColor: Colors.transparent,
    ),
  );
}
