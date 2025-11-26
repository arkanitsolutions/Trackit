import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTheme {
  // Private constructor to prevent instantiation
  AppTheme._();

  // Premium Gray/Black Color Palette
  static const Color pureBlack = Color(0xFF000000);
  static const Color richBlack = Color(0xFF0A0A0A);
  static const Color deepCharcoal = Color(0xFF121212);
  static const Color charcoal = Color(0xFF1A1A1A);
  static const Color darkGray = Color(0xFF242424);
  static const Color mediumGray = Color(0xFF2E2E2E);
  static const Color slateGray = Color(0xFF3A3A3A);
  static const Color lightSlate = Color(0xFF4A4A4A);
  static const Color silverGray = Color(0xFF6A6A6A);
  static const Color lightGray = Color(0xFF8A8A8A);
  static const Color paleGray = Color(0xFFB0B0B0);
  static const Color softWhite = Color(0xFFE0E0E0);
  static const Color pureWhite = Color(0xFFFFFFFF);

  // Accent Colors
  static const Color accentBlue = Color(0xFF4A9EFF);
  static const Color accentPurple = Color(0xFF8B7FFF);
  static const Color accentTeal = Color(0xFF4ECDC4);
  static const Color accentGold = Color(0xFFFFD700);
  static const Color accentPink = Color(0xFFFF6B9D);

  // Semantic Colors
  static const Color successColor = Color(0xFF4CAF50);
  static const Color warningColor = Color(0xFFFFA726);
  static const Color errorColor = Color(0xFFEF5350);
  static const Color infoColor = Color(0xFF42A5F5);

  // Text Colors
  static const Color textPrimaryColor = pureWhite;
  static const Color textSecondaryColor = paleGray;
  static const Color textTertiaryColor = silverGray;
  static const Color textDisabledColor = lightSlate;

  // Legacy color names for compatibility
  static const Color primaryColor = accentBlue;
  static const Color secondaryColor = accentPurple;
  static const Color backgroundColor = deepCharcoal;
  static const Color surfaceColor = charcoal;
  static const Color cardColor = darkGray;

  // Numbered gray scale for settings pages
  static const Color gray1 = deepCharcoal;
  static const Color gray2 = charcoal;
  static const Color gray3 = darkGray;
  static const Color gray4 = mediumGray;
  static const Color gray5 = slateGray;
  static const Color gray6 = lightSlate;
  static const Color gray7 = lightSlate;
  static const Color gray8 = silverGray;
  static const Color gray9 = lightGray;
  static const Color gray10 = paleGray;
  static const Color gray11 = softWhite;
  static const Color gray12 = softWhite;
  static const Color gray13 = pureWhite;

  // Semantic color aliases
  static const Color success = successColor;
  static const Color error = errorColor;
  static const Color warning = warningColor;
  static const Color info = infoColor;

  // Border radius constants
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;
  static const double borderRadiusExtraLarge = 24.0;

  // Shadow aliases
  static List<BoxShadow> get shadowSoft => softShadow;
  static List<BoxShadow> get shadowMedium => mediumShadow;
  static List<BoxShadow> get shadowStrong => strongShadow;

  // Gradients
  static const LinearGradient premiumGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [charcoal, deepCharcoal],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentBlue, accentPurple],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [darkGray, charcoal],
  );

  // Shadows
  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: pureBlack.withOpacity(0.3),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get mediumShadow => [
    BoxShadow(
      color: pureBlack.withOpacity(0.4),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> get strongShadow => [
    BoxShadow(
      color: pureBlack.withOpacity(0.5),
      blurRadius: 30,
      offset: const Offset(0, 12),
    ),
  ];

  static List<BoxShadow> get glowShadow => [
    BoxShadow(
      color: accentBlue.withOpacity(0.3),
      blurRadius: 20,
      offset: const Offset(0, 0),
    ),
  ];

  // Border Radius
  static const BorderRadius smallRadius = BorderRadius.all(Radius.circular(8));
  static const BorderRadius mediumRadius = BorderRadius.all(Radius.circular(12));
  static const BorderRadius largeRadius = BorderRadius.all(Radius.circular(16));
  static const BorderRadius extraLargeRadius = BorderRadius.all(Radius.circular(24));

  // Premium Dark Theme
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,

      // Color Scheme
      colorScheme: const ColorScheme.dark(
        primary: accentBlue,
        secondary: accentPurple,
        tertiary: accentTeal,
        surface: charcoal,
        surfaceContainerHighest: darkGray,
        error: errorColor,
        onPrimary: pureWhite,
        onSecondary: pureWhite,
        onSurface: textPrimaryColor,
        onError: pureWhite,
        outline: slateGray,
      ),

      // Scaffold
      scaffoldBackgroundColor: deepCharcoal,

      // App Bar
      appBarTheme: const AppBarTheme(
        backgroundColor: richBlack,
        elevation: 0,
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimaryColor,
          letterSpacing: 0.5,
        ),
        iconTheme: IconThemeData(
          color: textPrimaryColor,
          size: 24,
        ),
      ),

      // Card
      cardTheme: CardTheme(
        color: charcoal,
        elevation: 0,
        shadowColor: pureBlack.withOpacity(0.3),
        shape: RoundedRectangleBorder(
          borderRadius: mediumRadius,
          side: BorderSide(
            color: slateGray.withOpacity(0.2),
            width: 1,
          ),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      
      // Text Theme - Premium Typography
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.bold,
          color: textPrimaryColor,
          letterSpacing: -0.5,
          height: 1.2,
        ),
        displayMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: textPrimaryColor,
          letterSpacing: -0.3,
          height: 1.2,
        ),
        displaySmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: textPrimaryColor,
          letterSpacing: 0,
          height: 1.3,
        ),
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimaryColor,
          letterSpacing: 0.15,
          height: 1.3,
        ),
        headlineSmall: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: textPrimaryColor,
          letterSpacing: 0.15,
          height: 1.4,
        ),
        titleLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: textPrimaryColor,
          letterSpacing: 0.15,
          height: 1.4,
        ),
        titleMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: textPrimaryColor,
          letterSpacing: 0.1,
          height: 1.4,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.normal,
          color: textPrimaryColor,
          letterSpacing: 0.5,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.normal,
          color: textSecondaryColor,
          letterSpacing: 0.25,
          height: 1.5,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.normal,
          color: textTertiaryColor,
          letterSpacing: 0.4,
          height: 1.5,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: textPrimaryColor,
          letterSpacing: 0.1,
          height: 1.4,
        ),
        labelMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: textSecondaryColor,
          letterSpacing: 0.5,
          height: 1.4,
        ),
      ),
      
      // Input Decoration - Premium Style
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkGray,
        border: OutlineInputBorder(
          borderRadius: mediumRadius,
          borderSide: BorderSide(color: slateGray.withOpacity(0.3), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: mediumRadius,
          borderSide: BorderSide(color: slateGray.withOpacity(0.3), width: 1),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: mediumRadius,
          borderSide: BorderSide(color: accentBlue, width: 2),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: mediumRadius,
          borderSide: BorderSide(color: errorColor, width: 1),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: mediumRadius,
          borderSide: BorderSide(color: errorColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        hintStyle: const TextStyle(
          color: textTertiaryColor,
          fontSize: 14,
          fontWeight: FontWeight.normal,
        ),
        labelStyle: const TextStyle(
          color: textSecondaryColor,
          fontSize: 14,
        ),
        floatingLabelStyle: const TextStyle(
          color: accentBlue,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),

      // Elevated Button - Premium Style
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentBlue,
          foregroundColor: pureWhite,
          elevation: 0,
          shadowColor: pureBlack.withOpacity(0.3),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: const RoundedRectangleBorder(borderRadius: mediumRadius),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ).copyWith(
          overlayColor: WidgetStateProperty.resolveWith<Color?>(
            (Set<WidgetState> states) {
              if (states.contains(WidgetState.pressed)) {
                return pureWhite.withOpacity(0.1);
              }
              if (states.contains(WidgetState.hovered)) {
                return pureWhite.withOpacity(0.05);
              }
              return null;
            },
          ),
        ),
      ),

      // Outlined Button - Premium Style
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accentBlue,
          side: const BorderSide(color: accentBlue, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: const RoundedRectangleBorder(borderRadius: mediumRadius),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),

      // Text Button - Premium Style
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accentBlue,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),

      // Floating Action Button
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: accentBlue,
        foregroundColor: pureWhite,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: largeRadius),
      ),

      // Icon Theme
      iconTheme: const IconThemeData(
        color: textPrimaryColor,
        size: 24,
      ),

      // Divider
      dividerTheme: DividerThemeData(
        color: slateGray.withOpacity(0.3),
        thickness: 1,
        space: 1,
      ),

      // Bottom Navigation Bar - Premium Style
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: richBlack,
        selectedItemColor: accentBlue,
        unselectedItemColor: textTertiaryColor,
        type: BottomNavigationBarType.fixed,
        elevation: 16,
        selectedLabelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.normal,
          letterSpacing: 0.5,
        ),
      ),

      // Chip Theme
      chipTheme: ChipThemeData(
        backgroundColor: darkGray,
        selectedColor: accentBlue.withOpacity(0.2),
        disabledColor: slateGray,
        labelStyle: const TextStyle(
          color: textPrimaryColor,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: const TextStyle(
          color: textSecondaryColor,
          fontSize: 12,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: const RoundedRectangleBorder(borderRadius: smallRadius),
        side: BorderSide(color: slateGray.withOpacity(0.3), width: 1),
      ),

      // Dialog Theme
      dialogTheme: const DialogTheme(
        backgroundColor: charcoal,
        elevation: 24,
        shape: RoundedRectangleBorder(borderRadius: largeRadius),
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textPrimaryColor,
          letterSpacing: 0.15,
        ),
        contentTextStyle: TextStyle(
          fontSize: 14,
          color: textSecondaryColor,
          height: 1.5,
        ),
      ),

      // Snackbar Theme
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: darkGray,
        contentTextStyle: TextStyle(
          fontSize: 14,
          color: textPrimaryColor,
        ),
        shape: RoundedRectangleBorder(borderRadius: smallRadius),
        behavior: SnackBarBehavior.floating,
        elevation: 8,
      ),

      // Progress Indicator Theme
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: accentBlue,
        linearTrackColor: slateGray,
        circularTrackColor: slateGray,
      ),
    );
  }
}

