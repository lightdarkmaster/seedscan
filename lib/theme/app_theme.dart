import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // Brand
  static const Color seedGreen = Color(0xFF7ED957);
  static const Color leafGreen = Color(0xFF3FA34D);
  static const Color deepForest = Color(0xFF163A24);
  static const Color mint = Color(0xFFDFF5D8);
  static const Color warmSoil = Color(0xFF8B6A4F);

  // Light surfaces
  static const Color lightBackground = Color(0xFFF3F8F1);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFF7FBF5);

  // Dark surfaces
  static const Color darkBackground = Color(0xFF0F1712);
  static const Color darkSurface = Color(0xFF18221B);
  static const Color darkSurfaceAlt = Color(0xFF1F2C23);

  static const Color textPrimary = Color(0xFF1E2B22);
  static const Color textSecondary = Color(0xFF5F6F65);
  static const Color textOnDark = Color(0xFFF2F7F3);
  static const Color textOnDarkMuted = Color(0xFFB7C6BB);

  static const Color success = Color(0xFF3FA34D);
  static const Color warning = Color(0xFFF2A93B);
  static const Color danger = Color(0xFFE05A5A);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF9BE15D), Color(0xFF4CAF50)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradientLight = LinearGradient(
    colors: [Color(0xFFF6FBF3), Color(0xFFEAF5E4), Color(0xFFF8FCF7)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient backgroundGradientDark = LinearGradient(
    colors: [Color(0xFF0F1712), Color(0xFF16211A), Color(0xFF101A14)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

class AppSpacing {
  AppSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

class AppRadii {
  AppRadii._();
  static const double sm = 12;
  static const double md = 18;
  static const double lg = 24;
  static const double xl = 32;
}

ThemeData buildAppTheme({required Brightness brightness}) {
  final isDark = brightness == Brightness.dark;
  final colorScheme = ColorScheme(
    brightness: brightness,
    primary: AppColors.leafGreen,
    onPrimary: Colors.white,
    secondary: AppColors.seedGreen,
    onSecondary: AppColors.deepForest,
    error: AppColors.danger,
    onError: Colors.white,
    surface: isDark ? AppColors.darkSurface : AppColors.lightSurface,
    onSurface: isDark ? AppColors.textOnDark : AppColors.textPrimary,
  );

  final textTheme = (isDark ? ThemeData.dark() : ThemeData.light())
      .textTheme
      .copyWith(
        headlineSmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
          letterSpacing: -0.2,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          height: 1.45,
          color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          height: 1.45,
          color: isDark ? AppColors.textOnDarkMuted : AppColors.textSecondary,
        ),
        labelLarge: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor:
        isDark ? AppColors.darkBackground : AppColors.lightBackground,
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      foregroundColor: isDark ? AppColors.textOnDark : AppColors.textPrimary,
      titleTextStyle: textTheme.titleLarge,
      iconTheme: IconThemeData(
        color: isDark ? AppColors.textOnDark : AppColors.textPrimary,
      ),
    ),
    cardTheme: CardThemeData(
      color: (isDark ? AppColors.darkSurface : Colors.white)
          .withValues(alpha: isDark ? 0.72 : 0.82),
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        side: BorderSide(
          color: (isDark ? Colors.white : AppColors.leafGreen)
              .withValues(alpha: isDark ? 0.10 : 0.12),
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: AppColors.leafGreen,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark
          ? Colors.white.withValues(alpha: 0.06)
          : Colors.white.withValues(alpha: 0.85),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide:
            BorderSide(color: AppColors.leafGreen.withValues(alpha: 0.18)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide:
            BorderSide(color: AppColors.leafGreen.withValues(alpha: 0.18)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.leafGreen, width: 1.4),
      ),
      labelStyle: TextStyle(
          color: isDark ? AppColors.textOnDarkMuted : AppColors.textSecondary),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      titleTextStyle: textTheme.titleLarge,
      contentTextStyle: textTheme.bodyMedium,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: isDark ? const Color(0xFF243329) : AppColors.deepForest,
      contentTextStyle: const TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dividerColor: isDark ? Colors.white12 : Colors.black12,
  );
}
