import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const Color pine = Color(0xFF0E5C50);
  static const Color paper = Color(0xFFF5F0E6);
  static const Color night = Color(0xFF11100E);
}

class AppRadii {
  const AppRadii._();

  static const double small = 8;
  static const double medium = 12;
  static const double card = 20;
  static const double sheet = 28;
}

class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    final scheme = _lightScheme();
    return _build(
      scheme: scheme,
      background: AppColors.paper,
      snackAction: const Color(0xFFFFD9C2),
    );
  }

  static ThemeData dark() {
    final scheme = _darkScheme();
    return _build(
      scheme: scheme,
      background: AppColors.night,
      snackAction: const Color(0xFF0A4C42),
    );
  }

  static ColorScheme _lightScheme() {
    final base = ColorScheme.fromSeed(
      seedColor: AppColors.pine,
      brightness: Brightness.light,
    );
    return base.copyWith(
      primary: const Color(0xFF0E5C50),
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFCDEDE4),
      onPrimaryContainer: const Color(0xFF063B32),
      secondary: const Color(0xFFA84A16),
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFFFDBC8),
      onSecondaryContainer: const Color(0xFF3A1500),
      tertiary: const Color(0xFF4F5AA8),
      onTertiary: Colors.white,
      error: const Color(0xFFB3261E),
      onError: Colors.white,
      errorContainer: const Color(0xFFFFDAD6),
      onErrorContainer: const Color(0xFF410002),
      surface: const Color(0xFFFFFCF6),
      onSurface: const Color(0xFF26221C),
      onSurfaceVariant: const Color(0xFF6A6156),
      surfaceDim: const Color(0xFFE5DDCE),
      surfaceBright: const Color(0xFFFFFCF6),
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFFBF7EF),
      surfaceContainer: const Color(0xFFF3EDE2),
      surfaceContainerHigh: const Color(0xFFECE5D8),
      surfaceContainerHighest: const Color(0xFFE5DDCE),
      outline: const Color(0xFF877D70),
      outlineVariant: const Color(0xFFE3D9C9),
      inverseSurface: const Color(0xFF322E28),
      onInverseSurface: const Color(0xFFF7EFE4),
      inversePrimary: const Color(0xFF7ADBCB),
      surfaceTint: Colors.transparent,
      shadow: Colors.black,
      scrim: Colors.black,
    );
  }

  static ColorScheme _darkScheme() {
    final base = ColorScheme.fromSeed(
      seedColor: AppColors.pine,
      brightness: Brightness.dark,
    );
    return base.copyWith(
      primary: const Color(0xFF7DDCCB),
      onPrimary: const Color(0xFF003730),
      primaryContainer: const Color(0xFF0A4C42),
      onPrimaryContainer: const Color(0xFFB4F3E8),
      secondary: const Color(0xFFF3B06A),
      onSecondary: const Color(0xFF472000),
      secondaryContainer: const Color(0xFF5C3314),
      onSecondaryContainer: const Color(0xFFFFDCBF),
      tertiary: const Color(0xFFB9C3FF),
      onTertiary: const Color(0xFF1E2A6B),
      error: const Color(0xFFFFB4AB),
      onError: const Color(0xFF690005),
      errorContainer: const Color(0xFF93000A),
      onErrorContainer: const Color(0xFFFFDAD6),
      surface: const Color(0xFF1B1916),
      onSurface: const Color(0xFFF3ECE1),
      onSurfaceVariant: const Color(0xFFC4B8A7),
      surfaceDim: const Color(0xFF11100E),
      surfaceBright: const Color(0xFF39342D),
      surfaceContainerLowest: const Color(0xFF0D0C0A),
      surfaceContainerLow: const Color(0xFF211F1B),
      surfaceContainer: const Color(0xFF26231F),
      surfaceContainerHigh: const Color(0xFF2E2A25),
      surfaceContainerHighest: const Color(0xFF39342D),
      outline: const Color(0xFF918678),
      outlineVariant: const Color(0xFF403A32),
      inverseSurface: const Color(0xFFF3ECE1),
      onInverseSurface: const Color(0xFF322E28),
      inversePrimary: const Color(0xFF0E5C50),
      surfaceTint: Colors.transparent,
      shadow: Colors.black,
      scrim: Colors.black,
    );
  }

  static ThemeData _build({
    required ColorScheme scheme,
    required Color background,
    required Color snackAction,
  }) {
    final isDark = scheme.brightness == Brightness.dark;

    final textTheme = TextTheme(
      displaySmall: TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.w800,
        height: 1.25,
        color: scheme.onSurface,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        height: 1.28,
        color: scheme.onSurface,
      ),
      headlineSmall: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.32,
        color: scheme.onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.38,
        color: scheme.onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: scheme.onSurface,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.4,
        color: scheme.onSurface,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.55,
        color: scheme.onSurface,
      ),
      bodyMedium: TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w400,
        height: 1.55,
        color: scheme.onSurface,
      ),
      bodySmall: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: scheme.onSurfaceVariant,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: scheme.onSurface,
      ),
      labelMedium: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: scheme.onSurface,
      ),
      labelSmall: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w500,
        height: 1.3,
        color: scheme.onSurfaceVariant,
      ),
    );

    final stadium = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(28),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      textTheme: textTheme,
      iconTheme: IconThemeData(color: scheme.onSurface, size: 24),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        modalBackgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 3,
        showDragHandle: false,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.sheet),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 3,
        focusElevation: 3,
        hoverElevation: 3,
        highlightElevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        extendedTextStyle: textTheme.labelLarge?.copyWith(
          fontSize: 15,
          color: scheme.onPrimary,
        ),
        extendedSizeConstraints: const BoxConstraints(minHeight: 56),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: stadium,
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.12),
          disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.38),
          elevation: 0,
          textStyle: textTheme.labelLarge?.copyWith(fontSize: 15),
          iconSize: 20,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          shape: stadium,
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outline),
          textStyle: textTheme.labelLarge,
          iconSize: 20,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: stadium,
          foregroundColor: scheme.primary,
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.all(12),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
          fontWeight: FontWeight.w600,
          height: 1.4,
        ),
        actionTextColor: snackAction,
        elevation: 3,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.sheet),
        ),
        titleTextStyle: textTheme.headlineSmall?.copyWith(fontSize: 19),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        isDense: false,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.82),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
        errorMaxLines: 3,
        errorStyle: TextStyle(
          color: scheme.error,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          height: 1.4,
        ),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 450),
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(AppRadii.small),
        ),
        textStyle: TextStyle(
          color: scheme.onInverseSurface,
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          height: 1.3,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      highlightColor: scheme.primary.withValues(alpha: isDark ? 0.10 : 0.06),
      splashColor: scheme.primary.withValues(alpha: isDark ? 0.14 : 0.08),
    );
  }
}
