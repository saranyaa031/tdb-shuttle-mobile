import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_tokens.dart';

abstract final class AppTheme {
  static ThemeData light() => _build(_lightScheme, Brightness.light);

  static ThemeData dark() => _build(_darkScheme, Brightness.dark);

  static const _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.saffronDeep,
    onPrimary: Color(0xFFFFFBF5),
    primaryContainer: AppColors.saffronSoft,
    onPrimaryContainer: Color(0xFF7C2D12),
    secondary: AppColors.saffron,
    onSecondary: Color(0xFFFFFBF5),
    secondaryContainer: Color(0xFFFDE68A),
    onSecondaryContainer: Color(0xFF78350F),
    tertiary: Color(0xFF0F766E),
    onTertiary: Color(0xFFF0FDFA),
    tertiaryContainer: Color(0xFFCCFBF1),
    onTertiaryContainer: Color(0xFF134E4A),
    error: AppColors.danger,
    onError: Color(0xFFFFFBF5),
    errorContainer: AppColors.dangerSoft,
    onErrorContainer: Color(0xFF7F1D1D),
    surface: AppColors.cream,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.inkMuted,
    outline: Color(0xFFA8A29E),
    outlineVariant: AppColors.stone,
    shadow: Color(0xFF1C1917),
    scrim: Color(0xFF1C1917),
    inverseSurface: AppColors.ink,
    onInverseSurface: AppColors.cream,
    inversePrimary: AppColors.saffronGold,
    surfaceTint: AppColors.saffronDeep,
  );

  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.gold,
    onPrimary: Color(0xFF1A1408),
    primaryContainer: Color(0xFF3D3114),
    onPrimaryContainer: AppColors.goldSoft,
    secondary: AppColors.saffronBright,
    onSecondary: Color(0xFF1A1408),
    secondaryContainer: Color(0xFF3F2A12),
    onSecondaryContainer: Color(0xFFFDE68A),
    tertiary: Color(0xFF7DCEA0),
    onTertiary: Color(0xFF0C1612),
    tertiaryContainer: Color(0xFF1B3A2A),
    onTertiaryContainer: Color(0xFFD1FAE5),
    error: Color(0xFFFCA5A5),
    onError: Color(0xFF7F1D1D),
    errorContainer: Color(0xFF7F1D1D),
    onErrorContainer: Color(0xFFFEE2E2),
    surface: AppColors.forest,
    onSurface: AppColors.darkInk,
    onSurfaceVariant: AppColors.darkMuted,
    outline: Color(0xFF8A7B62),
    outlineVariant: Color(0xFF2A3B32),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: AppColors.cream,
    onInverseSurface: AppColors.ink,
    inversePrimary: AppColors.saffronDeep,
    surfaceTint: AppColors.gold,
  );

  static ThemeData _build(ColorScheme scheme, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      scaffoldBackgroundColor: Colors.transparent,
      visualDensity: VisualDensity.standard,
    );
    final text = _textTheme(base.textTheme, scheme);

    return base.copyWith(
      textTheme: text,
      primaryTextTheme: text,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: isDark ? AppColors.forestBar : scheme.surface,
        foregroundColor: isDark ? AppColors.gold : scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        titleTextStyle: text.titleLarge?.copyWith(
          color: isDark ? AppColors.gold : scheme.onSurface,
          letterSpacing: 0.6,
        ),
        iconTheme: IconThemeData(
          color: isDark ? AppColors.gold : scheme.onSurface,
          size: AppIconSize.lg,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: isDark ? AppColors.forestCard : Colors.white,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
          side: BorderSide(
            color: isDark ? const Color(0xFF2A3B32) : AppColors.stone,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        selectedColor: scheme.primaryContainer,
        backgroundColor: isDark ? AppColors.forestCard : Colors.white,
        disabledColor: scheme.surfaceContainerHighest,
        labelStyle: text.labelLarge,
        secondaryLabelStyle: text.labelLarge?.copyWith(
          color: scheme.onPrimaryContainer,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        side: BorderSide(color: scheme.outlineVariant),
        showCheckmark: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.forestCard : Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        prefixIconColor: scheme.onSurfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? AppColors.forestCard : Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.xl),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        space: 1,
        thickness: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.primaryContainer,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
    );
  }

  static TextTheme _textTheme(TextTheme base, ColorScheme scheme) {
    TextStyle style({
      required double size,
      required double height,
      required FontWeight weight,
      double letterSpacing = 0,
      Color? color,
    }) {
      return TextStyle(
        fontSize: size,
        height: height,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        color: color ?? scheme.onSurface,
      );
    }

    return base.copyWith(
      displaySmall: style(
        size: 32,
        height: 1.2,
        weight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
      headlineMedium: style(
        size: 24,
        height: 1.25,
        weight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      headlineSmall: style(size: 20, height: 1.3, weight: FontWeight.w700),
      titleLarge: style(size: 20, height: 1.3, weight: FontWeight.w700),
      titleMedium: style(size: 16, height: 1.35, weight: FontWeight.w600),
      titleSmall: style(size: 14, height: 1.35, weight: FontWeight.w600),
      bodyLarge: style(size: 16, height: 1.5, weight: FontWeight.w400),
      bodyMedium: style(size: 14, height: 1.45, weight: FontWeight.w400),
      bodySmall: style(
        size: 12,
        height: 1.4,
        weight: FontWeight.w400,
        letterSpacing: 0.1,
        color: scheme.onSurfaceVariant,
      ),
      labelLarge: style(size: 14, height: 1.3, weight: FontWeight.w600),
      labelMedium: style(
        size: 12,
        height: 1.3,
        weight: FontWeight.w600,
        letterSpacing: 0.2,
      ),
      labelSmall: style(
        size: 11,
        height: 1.3,
        weight: FontWeight.w600,
        letterSpacing: 0.3,
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}
