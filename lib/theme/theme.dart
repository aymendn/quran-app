import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quran_app/assets/fonts.gen.dart';
import 'package:quran_app/theme/colors.dart';
import 'package:quran_app/theme/theme_controller.dart';

abstract final class AppTheme {
  const AppTheme();

  static String get fontFamily => FontFamily.googleSans;

  static BorderRadius get buttonBorderRadius => BorderRadius.circular(8);

  static ThemeData build(
    AppThemeOption option,
    AccentColors accent, {
    double warmth = AppColors.defaultWarmth,
  }) {
    final brightness = option.brightness;
    final isDark = brightness == Brightness.dark;
    final base = option.colorsWith(warmth: warmth);
    final colors = base.copyWith(
      primary: isDark ? null : accent.light,
      accent: isDark ? accent.dark : accent.light,
      quranPageAccent: base.invertsQuranPage ? accent.dark : accent.light,
    );
    final iconBrightness = isDark ? Brightness.light : Brightness.dark;
    final defaultButtonTextStyle = TextStyle(
      fontFamily: fontFamily,
      fontSize: 15,
      fontWeight: FontWeight.w400,
      height: 1.4,
    );

    return ThemeData(
      fontFamily: fontFamily,
      useMaterial3: true,
      brightness: brightness,
      extensions: [colors],
      colorScheme: ColorScheme.fromSeed(
        brightness: brightness,
        seedColor: AppColors.emerald,
        dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
      ).copyWith(
        primary: colors.primary,
        onPrimary: colors.onPrimary,
        primaryContainer: colors.surfaceContainer,
        onPrimaryContainer: colors.textPrimary,
        secondaryContainer: colors.surfaceContainer,
        onSecondaryContainer: colors.textPrimary,
        surface: colors.surface,
        onSurface: colors.textPrimary,
        onSurfaceVariant: colors.textSecondary,
        surfaceContainerLow: colors.surfaceContainer,
        surfaceContainer: colors.surfaceContainer,
        surfaceContainerHigh: colors.surfaceContainer,
        outline: colors.strokeDarker,
        outlineVariant: colors.stroke,
        error: colors.error,
      ),
      iconTheme: IconThemeData(
        color: colors.textPrimary,
        fill: 0,
        weight: 400,
        grade: 200,
        opticalSize: 48,
        size: 22,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.textPrimary,
          textStyle: defaultButtonTextStyle,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          textStyle: defaultButtonTextStyle,
          shape: RoundedRectangleBorder(
            borderRadius: buttonBorderRadius,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: colors.strokeDarker),
          textStyle: defaultButtonTextStyle,
          shape: RoundedRectangleBorder(
            borderRadius: buttonBorderRadius,
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: colors.textPrimary,
        ),
        titleSpacing: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          // iOS takes the brightness of the bar, Android that of its icons
          statusBarBrightness: brightness,
          statusBarIconBrightness: iconBrightness,
          systemNavigationBarColor: colors.surface,
          systemNavigationBarIconBrightness: iconBrightness,
        ),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        shadowColor: Colors.black45,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: colors.textPrimary,
        ),
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 16,
          color: colors.textSecondary,
          height: 1.4,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.menu,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black54,
        dragHandleColor: colors.strokeDarker,
        dragHandleSize: const Size(36, 4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        shadowColor: Colors.black45,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.primary;
          }
          return null;
        }),
        checkColor: WidgetStateProperty.all(Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(3),
        ),
        visualDensity: VisualDensity.comfortable,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        side: BorderSide(
          color: colors.strokeDarker,
        ),
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: TextStyle(
          color: colors.textPrimary,
          fontFamily: fontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w400,
          height: 1.2,
        ),
        subtitleTextStyle: TextStyle(
          color: colors.label,
          fontFamily: fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.normal,
          height: 1.5,
        ),
        leadingAndTrailingTextStyle: TextStyle(
          color: colors.label,
          fontFamily: fontFamily,
          fontSize: 12,
          fontWeight: FontWeight.normal,
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16),
        horizontalTitleGap: 8,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.accent,
        linearTrackColor: colors.stroke,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colors.textPrimary,
        unselectedLabelColor: colors.label,
        indicatorColor: colors.textPrimary,
        dividerColor: colors.stroke,
        labelStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        unselectedLabelStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 15,
          fontWeight: FontWeight.w400,
        ),
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontSize: 45,
          fontWeight: FontWeight.w500,
          color: colors.textPrimary,
        ),
        headlineMedium: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w500,
          color: colors.textPrimary,
        ),
        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w500,
          color: colors.textPrimary,
          height: 1.6,
        ),
        titleMedium: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w500,
          color: colors.textPrimary,
          height: 1.4,
        ),
        titleSmall: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: colors.textPrimary,
          height: 1.4,
        ),
        bodyLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w400,
          color: colors.textPrimary,
          height: 1.4,
        ),
        bodyMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: colors.textPrimary,
          height: 1.4,
        ),
        bodySmall: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: colors.textPrimary,
          height: 1.4,
        ),
        labelLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: colors.textSecondary,
          height: 1.4,
        ),
        labelMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: colors.textSecondary,
          height: 1.4,
        ),
        labelSmall: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: colors.textSecondary,
          height: 1.4,
        ),
      ),
    );
  }
}
