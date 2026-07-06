import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_text_styles.dart';

abstract final class AppTheme {
  static const String fontFamily = 'Cairo';

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;

    final Color surface = isLight ? Colors.white : AppColors.darkSurface;
    final Color onSurface = isLight ? Colors.black : Colors.white;
    final Color onSurfaceVariant =
        isLight ? const Color(0xFF757575) : const Color(0xFF9E9E9E);
    final Color scaffoldBg =
        isLight ? AppColors.offWhite : AppColors.darkScaffold;
    final Color dividerColor =
        isLight ? const Color(0xFFF0F0F0) : const Color(0xFF2C2C2C);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: fontFamily,
      colorScheme: (isLight ? ColorScheme.light() : ColorScheme.dark()).copyWith(
        primary: isLight ? AppColors.neonBlue : AppColors.neonCyan,
        secondary: isLight ? AppColors.neonPink : AppColors.neonPink,
        surface: surface,
        onSurface: onSurface,
        onSurfaceVariant: onSurfaceVariant,
        outline: dividerColor,
      ),
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: AppTextStyles.headline(color: onSurface),
        systemOverlayStyle: isLight
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light,
        shape: Border(
          bottom: BorderSide(
            color: isLight
                ? AppColors.lightCardBorder.withValues(alpha: 0.5)
                : AppColors.neonCyan.withValues(alpha: 0.3),
            width: isLight ? 0.5 : 1,
          ),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: AppColors.neonCyan,
        unselectedItemColor: onSurfaceVariant,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      textTheme: TextTheme(
        displaySmall: AppTextStyles.title(color: onSurface),
        titleLarge: AppTextStyles.title2(color: onSurface),
        titleMedium: AppTextStyles.headline(color: onSurface),
        bodyLarge: AppTextStyles.body(color: onSurface),
        bodyMedium: AppTextStyles.subheadline(color: onSurface),
        bodySmall: AppTextStyles.footnote(color: onSurfaceVariant),
        labelSmall: AppTextStyles.caption(color: onSurfaceVariant),
      ),
      dividerTheme: DividerThemeData(
        color: dividerColor,
        thickness: 1,
      ),
      splashColor: (isLight ? AppColors.neonBlue : AppColors.neonCyan).withValues(alpha: 0.12),
      highlightColor: (isLight ? AppColors.neonBlue : AppColors.neonCyan).withValues(alpha: 0.08),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isLight ? const Color(0xFF333333) : const Color(0xFFE0E0E0),
        contentTextStyle: AppTextStyles.subheadline(
          color: isLight ? Colors.white : Colors.black,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: isLight
                ? AppColors.lightCardBorder
                : dividerColor,
            width: 1,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isLight
            ? AppColors.systemGray6
            : AppColors.darkSurfaceContainer,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide(
            color: isLight ? AppColors.neonBlue : AppColors.neonCyan,
            width: 1.5,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        hintStyle: AppTextStyles.subheadline(color: onSurfaceVariant),
      ),
    );
  }

  static BoxDecoration gradientBorderDecoration({
    double borderRadius = 16,
    double borderWidth = 1.5,
    bool isLight = false,
  }) {
    if (isLight) {
      return BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: Colors.white,
        border: Border.all(color: AppColors.lightCardBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      );
    }
    return BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      gradient: const LinearGradient(
        colors: AppColors.neonGradient,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    );
  }

  static BoxDecoration gradientBorderInnerDecoration({
    double borderRadius = 16,
    double borderWidth = 1.5,
    bool isLight = false,
  }) {
    if (isLight) {
      return BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: Colors.white,
      );
    }
    return BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius - borderWidth),
      color: AppColors.darkCard,
    );
  }
}
