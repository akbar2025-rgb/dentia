import 'package:flutter/material.dart';

abstract final class AppColors {
  static const cream = Color(0xFFEAF1F8);
  static const surface = Color(0xFFFAFCFF);
  static const surfaceMuted = Color(0xFFE3EBF4);
  static const ink = Color(0xFF1C2A26);
  static const inkMuted = Color(0xFF55625D);
  static const teal = Color(0xFF0E5E54);
  static const tealDeep = Color(0xFF0A423B);
  static const tealTint = Color(0xFFDCEAE5);
  static const tealSoft = Color(0xFFE8F1EE);
  static const terracotta = Color(0xFFA34725);
  static const terracottaTint = Color(0xFFF3DFD5);
  static const amber = Color(0xFF7A4F00);
  static const amberTint = Color(0xFFF3E3BF);
  static const amberSoft = Color(0xFFFAF2DF);
  static const neutral = Color(0xFF5E5A52);
  static const neutralTint = Color(0xFFDFE7F1);
  static const outline = Color(0xFF727D89);
  static const divider = Color(0xFFD4DFEC);
  static const danger = Color(0xFF9B2C1F);
  static const dangerTint = Color(0xFFF6E0DC);
}

const List<FontFeature> tabularFigures = [FontFeature.tabularFigures()];

ThemeData buildAppTheme() {
  final base = ThemeData(useMaterial3: true, fontFamily: 'PlusJakartaSans');

  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.teal,
        brightness: Brightness.light,
      ).copyWith(
        primary: AppColors.teal,
        onPrimary: Colors.white,
        primaryContainer: AppColors.tealTint,
        onPrimaryContainer: AppColors.tealDeep,
        secondary: AppColors.terracotta,
        onSecondary: Colors.white,
        secondaryContainer: AppColors.terracottaTint,
        onSecondaryContainer: AppColors.terracotta,
        surface: AppColors.surface,
        onSurface: AppColors.ink,
        surfaceContainerHighest: AppColors.neutralTint,
        onSurfaceVariant: AppColors.inkMuted,
        outline: AppColors.outline,
        outlineVariant: AppColors.divider,
        error: AppColors.danger,
        onError: Colors.white,
        errorContainer: AppColors.dangerTint,
        onErrorContainer: AppColors.danger,
      );

  final textTheme = base.textTheme.copyWith(
    displaySmall: base.textTheme.displaySmall?.copyWith(
      fontSize: 31,
      height: 1.15,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.8,
      color: AppColors.ink,
    ),
    headlineMedium: base.textTheme.headlineMedium?.copyWith(
      fontSize: 26,
      height: 1.18,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      color: AppColors.ink,
    ),
    headlineSmall: base.textTheme.headlineSmall?.copyWith(
      fontSize: 22,
      height: 1.25,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      color: AppColors.ink,
    ),
    titleLarge: base.textTheme.titleLarge?.copyWith(
      fontSize: 18,
      height: 1.3,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
    ),
    titleMedium: base.textTheme.titleMedium?.copyWith(
      fontSize: 16,
      height: 1.35,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
    ),
    titleSmall: base.textTheme.titleSmall?.copyWith(
      fontSize: 14,
      height: 1.4,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
    ),
    bodyLarge: base.textTheme.bodyLarge?.copyWith(
      fontSize: 15.5,
      height: 1.55,
      fontWeight: FontWeight.w400,
      color: AppColors.ink,
    ),
    bodyMedium: base.textTheme.bodyMedium?.copyWith(
      fontSize: 14.5,
      height: 1.55,
      fontWeight: FontWeight.w400,
      color: AppColors.ink,
    ),
    bodySmall: base.textTheme.bodySmall?.copyWith(
      fontSize: 13,
      height: 1.5,
      fontWeight: FontWeight.w400,
      color: AppColors.inkMuted,
    ),
    labelLarge: base.textTheme.labelLarge?.copyWith(
      fontSize: 15,
      height: 1.2,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
    ),
    labelMedium: base.textTheme.labelMedium?.copyWith(
      fontSize: 13,
      height: 1.3,
      fontWeight: FontWeight.w600,
      color: AppColors.ink,
    ),
    labelSmall: base.textTheme.labelSmall?.copyWith(
      fontSize: 12,
      height: 1.3,
      fontWeight: FontWeight.w500,
      color: AppColors.inkMuted,
    ),
  );

  return base.copyWith(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.cream,
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.cream,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: textTheme.titleLarge?.copyWith(fontSize: 18),
      iconTheme: const IconThemeData(color: AppColors.ink, size: 22),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.teal,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFFE0D9CB),
        disabledForegroundColor: const Color(0xFF6B6458),
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.teal,
        minimumSize: const Size(64, 48),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        side: const BorderSide(color: AppColors.outline, width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: textTheme.labelLarge?.copyWith(color: AppColors.teal),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.teal,
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: textTheme.labelLarge?.copyWith(color: AppColors.teal),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: AppColors.ink,
        highlightColor: AppColors.tealTint,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.inkMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.outline, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.outline, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.teal, width: 2),
      ),
      prefixIconColor: AppColors.inkMuted,
      suffixIconColor: AppColors.inkMuted,
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      side: const BorderSide(color: AppColors.outline, width: 1.5),
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.teal
            : Colors.transparent,
      ),
      checkColor: const WidgetStatePropertyAll(Colors.white),
      visualDensity: VisualDensity.compact,
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.divider,
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.ink,
      contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.teal,
    ),
  );
}
