import 'package:flutter/material.dart';

import '../constants/app_sizes.dart';

abstract final class LightTheme {
  static const Color primary = Color(0xFF2E7D6B);
  static const Color background = Color(0xFFFAF7F2);
  static const Color surface = Colors.white;
  static const Color textDark = Color(0xFF1E2B28);

  static final ThemeData theme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Cairo',
    fontFamilyFallback: const ['NotoSansArabic'],
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
    ).copyWith(surface: surface),
    scaffoldBackgroundColor: background,
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: background,
      foregroundColor: textDark,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(
          vertical: AppSizes.gap14,
          horizontal: AppSizes.paddingLarge,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
        side: BorderSide(color: Colors.grey.shade200),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        borderSide: const BorderSide(color: primary, width: 1.6),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

abstract final class DarkTheme {
  static const Color primary = Color(0xFF7FC8B4);
  static const Color background = Color(0xFF121816);
  static const Color surface = Color(0xFF1C2422);

  static final ThemeData theme = ThemeData(
    useMaterial3: true,
    fontFamily: 'Cairo',
    fontFamilyFallback: const ['NotoSansArabic'],
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: Brightness.dark,
    ).copyWith(surface: surface),
    scaffoldBackgroundColor: background,
    appBarTheme: const AppBarTheme(
      centerTitle: true,
      elevation: 0,
      backgroundColor: background,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: const Color(0xFF10201B),
        padding: const EdgeInsets.symmetric(
          vertical: AppSizes.gap14,
          horizontal: AppSizes.paddingLarge,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        ),
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
        side: BorderSide(color: Colors.grey.shade800),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        borderSide: BorderSide(color: Colors.grey.shade700),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        borderSide: BorderSide(color: Colors.grey.shade700),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        borderSide: const BorderSide(color: primary, width: 1.6),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

abstract final class ContrastTheme {
  static ThemeData apply(ThemeData base, {required bool enabled}) {
    if (!enabled) return base;
    final dark = base.brightness == Brightness.dark;
    final foreground = dark ? Colors.white : Colors.black;
    final background = dark ? Colors.black : Colors.white;
    final scheme = base.colorScheme.copyWith(
      surface: background,
      onSurface: foreground,
      onSurfaceVariant: foreground,
      outline: foreground,
      outlineVariant: foreground,
      primary: dark ? const Color(0xFF9FF0D8) : const Color(0xFF004D3E),
      onPrimary: background,
      primaryContainer: background,
      onPrimaryContainer: foreground,
      tertiaryContainer: const Color(0xFFFFD600),
      onTertiaryContainer: Colors.black,
    );
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      borderSide: BorderSide(color: foreground, width: 1.6),
    );
    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: background,
        foregroundColor: foreground,
      ),
      cardTheme: base.cardTheme.copyWith(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
          side: BorderSide(color: foreground, width: 1.4),
        ),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        fillColor: background,
        border: border,
        enabledBorder: border,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: foreground,
          foregroundColor: background,
          padding: const EdgeInsets.symmetric(
            vertical: AppSizes.gap14,
            horizontal: AppSizes.paddingLarge,
          ),
        ),
      ),
    );
  }
}

abstract final class AppTextStyles {
  static TextStyle title(BuildContext context) => TextStyle(
    fontFamily: 'Cairo',
    fontFamilyFallback: const ['NotoSansArabic'],
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: Theme.of(context).colorScheme.onSurface,
  );

  static TextStyle body(BuildContext context) => TextStyle(
    fontFamily: 'Cairo',
    fontFamilyFallback: const ['NotoSansArabic'],
    fontSize: 15,
    height: 1.75,
    color: Theme.of(context).colorScheme.onSurface,
  );

  static TextStyle hint(BuildContext context) => TextStyle(
    fontFamily: 'Cairo',
    fontFamilyFallback: const ['NotoSansArabic'],
    fontSize: 13,
    color: Theme.of(context).colorScheme.onSurfaceVariant,
  );
}
