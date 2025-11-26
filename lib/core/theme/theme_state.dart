import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class ThemeState extends Equatable {
  final bool isDarkMode;
  final bool useSystemTheme;
  final String accentColorKey;
  final bool compactView;
  final bool showCoverImages;
  final bool animationsEnabled;
  final ThemeData themeData;

  const ThemeState({
    required this.isDarkMode,
    required this.useSystemTheme,
    required this.accentColorKey,
    required this.compactView,
    required this.showCoverImages,
    required this.animationsEnabled,
    required this.themeData,
  });

  factory ThemeState.initial() {
    return ThemeState(
      isDarkMode: true,
      useSystemTheme: false,
      accentColorKey: 'blue',
      compactView: false,
      showCoverImages: true,
      animationsEnabled: true,
      themeData: _buildThemeData(
        isDark: true,
        accentColorKey: 'blue',
      ),
    );
  }

  ThemeState copyWith({
    bool? isDarkMode,
    bool? useSystemTheme,
    String? accentColorKey,
    bool? compactView,
    bool? showCoverImages,
    bool? animationsEnabled,
  }) {
    final newIsDark = isDarkMode ?? this.isDarkMode;
    final newAccentKey = accentColorKey ?? this.accentColorKey;

    return ThemeState(
      isDarkMode: newIsDark,
      useSystemTheme: useSystemTheme ?? this.useSystemTheme,
      accentColorKey: newAccentKey,
      compactView: compactView ?? this.compactView,
      showCoverImages: showCoverImages ?? this.showCoverImages,
      animationsEnabled: animationsEnabled ?? this.animationsEnabled,
      themeData: _buildThemeData(
        isDark: newIsDark,
        accentColorKey: newAccentKey,
      ),
    );
  }

  static ThemeData _buildThemeData({
    required bool isDark,
    required String accentColorKey,
  }) {
    // Import AppTheme colors
    const accentColors = {
      'blue': Color(0xFF4A9EFF),
      'purple': Color(0xFF8B7FFF),
      'teal': Color(0xFF4ECDC4),
      'gold': Color(0xFFFFD700),
    };

    final accentColor = accentColors[accentColorKey] ?? accentColors['blue']!;

    if (isDark) {
      return _buildDarkTheme(accentColor);
    } else {
      return _buildLightTheme(accentColor);
    }
  }

  static ThemeData _buildDarkTheme(Color accentColor) {
    // Dark theme colors
    const pureBlack = Color(0xFF000000);
    const richBlack = Color(0xFF0A0A0A);
    const deepCharcoal = Color(0xFF121212);
    const charcoal = Color(0xFF1E1E1E);
    const darkGray = Color(0xFF2A2A2A);
    const slateGray = Color(0xFF3A3A3A);
    const mediumGray = Color(0xFF4A4A4A);
    const lightGray = Color(0xFF6A6A6A);
    const silverGray = Color(0xFF8A8A8A);
    const paleGray = Color(0xFFB0B0B0);
    const pureWhite = Color(0xFFFFFFFF);
    const errorColor = Color(0xFFEF5350);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: accentColor,
        secondary: const Color(0xFF8B7FFF),
        tertiary: const Color(0xFF4ECDC4),
        surface: charcoal,
        surfaceContainerHighest: darkGray,
        error: errorColor,
        onPrimary: pureWhite,
        onSecondary: pureWhite,
        onSurface: pureWhite,
        onError: pureWhite,
        outline: slateGray,
      ),
      scaffoldBackgroundColor: deepCharcoal,
      appBarTheme: const AppBarTheme(
        backgroundColor: richBlack,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: pureWhite,
          letterSpacing: 0.5,
        ),
        iconTheme: IconThemeData(
          color: pureWhite,
          size: 24,
        ),
      ),
      cardTheme: CardTheme(
        color: charcoal,
        elevation: 0,
        shadowColor: pureBlack.withOpacity(0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: slateGray.withOpacity(0.2),
            width: 1,
          ),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentColor,
          foregroundColor: pureWhite,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accentColor,
        foregroundColor: pureWhite,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return pureWhite;
          }
          return lightGray;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return accentColor;
          }
          return mediumGray;
        }),
      ),
    );
  }

  static ThemeData _buildLightTheme(Color accentColor) {
    // Light theme colors
    const pureWhite = Color(0xFFFFFFFF);
    const lightGray = Color(0xFFF5F5F5);
    const mediumGray = Color(0xFFE0E0E0);
    const darkGray = Color(0xFF424242);
    const pureBlack = Color(0xFF000000);
    const errorColor = Color(0xFFEF5350);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        primary: accentColor,
        secondary: const Color(0xFF8B7FFF),
        tertiary: const Color(0xFF4ECDC4),
        surface: pureWhite,
        surfaceContainerHighest: lightGray,
        error: errorColor,
        onPrimary: pureWhite,
        onSecondary: pureWhite,
        onSurface: pureBlack,
        onError: pureWhite,
        outline: mediumGray,
      ),
      scaffoldBackgroundColor: lightGray,
      appBarTheme: AppBarTheme(
        backgroundColor: pureWhite,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: pureBlack,
          letterSpacing: 0.5,
        ),
        iconTheme: const IconThemeData(
          color: pureBlack,
          size: 24,
        ),
      ),
      cardTheme: CardTheme(
        color: pureWhite,
        elevation: 1,
        shadowColor: pureBlack.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: mediumGray.withOpacity(0.3),
            width: 1,
          ),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentColor,
          foregroundColor: pureWhite,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accentColor,
        foregroundColor: pureWhite,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return pureWhite;
          }
          return mediumGray;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return accentColor;
          }
          return mediumGray;
        }),
      ),
    );
  }

  @override
  List<Object?> get props => [
        isDarkMode,
        useSystemTheme,
        accentColorKey,
        compactView,
        showCoverImages,
        animationsEnabled,
      ];
}

