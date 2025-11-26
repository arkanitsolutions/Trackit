import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@singleton
class AccessibilityService {
  final SharedPreferences _prefs;

  AccessibilityService(this._prefs);

  // Keys for preferences
  static const String _highContrastKey = 'accessibility_high_contrast';
  static const String _largeTextKey = 'accessibility_large_text';
  static const String _reducedMotionKey = 'accessibility_reduced_motion';
  static const String _screenReaderKey = 'accessibility_screen_reader';

  // High Contrast Mode
  bool get isHighContrastEnabled => _prefs.getBool(_highContrastKey) ?? false;

  Future<void> setHighContrast(bool enabled) async {
    await _prefs.setBool(_highContrastKey, enabled);
  }

  // Large Text Mode
  bool get isLargeTextEnabled => _prefs.getBool(_largeTextKey) ?? false;

  Future<void> setLargeText(bool enabled) async {
    await _prefs.setBool(_largeTextKey, enabled);
  }

  // Reduced Motion
  bool get isReducedMotionEnabled => _prefs.getBool(_reducedMotionKey) ?? false;

  Future<void> setReducedMotion(bool enabled) async {
    await _prefs.setBool(_reducedMotionKey, enabled);
  }

  // Screen Reader Optimizations
  bool get isScreenReaderOptimized => _prefs.getBool(_screenReaderKey) ?? false;

  Future<void> setScreenReaderOptimized(bool enabled) async {
    await _prefs.setBool(_screenReaderKey, enabled);
  }

  // Get text scale factor based on settings
  double getTextScaleFactor() {
    if (isLargeTextEnabled) {
      return 1.3;
    }
    return 1.0;
  }

  // Get animation duration based on settings
  Duration getAnimationDuration(Duration defaultDuration) {
    if (isReducedMotionEnabled) {
      return Duration.zero;
    }
    return defaultDuration;
  }

  // Check if device has screen reader enabled
  static bool isScreenReaderActive(BuildContext context) {
    return MediaQuery.of(context).accessibleNavigation;
  }

  // Announce message to screen reader
  static void announce(BuildContext context, String message, {TextDirection? textDirection}) {
    SemanticsService.announce(
      message,
      textDirection ?? Directionality.of(context),
    );
  }

  // Create semantic label for rating
  static String ratingLabel(double rating) {
    return '$rating out of 5 stars';
  }

  // Create semantic label for progress
  static String progressLabel(double progress) {
    final percentage = (progress * 100).toStringAsFixed(0);
    return '$percentage percent complete';
  }

  // Create semantic label for status
  static String statusLabel(String status) {
    switch (status.toLowerCase()) {
      case 'todo':
        return 'Status: To Do';
      case 'in_progress':
        return 'Status: In Progress';
      case 'done':
        return 'Status: Done';
      default:
        return 'Status: $status';
    }
  }

  // Create semantic label for media type
  static String mediaTypeLabel(String type) {
    switch (type.toLowerCase()) {
      case 'book':
        return 'Book';
      case 'movie':
        return 'Movie';
      case 'audiobook':
        return 'Audiobook';
      default:
        return type;
    }
  }

  // Ensure minimum touch target size (48x48 dp as per Material Design)
  static const double minTouchTargetSize = 48.0;

  // Check if touch target is large enough
  static bool isTouchTargetSizeValid(double width, double height) {
    return width >= minTouchTargetSize && height >= minTouchTargetSize;
  }

  // Get high contrast colors
  Color getHighContrastColor(Color defaultColor, {bool isBackground = false}) {
    if (!isHighContrastEnabled) return defaultColor;

    if (isBackground) {
      // Use pure black for backgrounds in high contrast mode
      return Colors.black;
    } else {
      // Use pure white for foreground in high contrast mode
      return Colors.white;
    }
  }

  // Get high contrast border
  Border? getHighContrastBorder() {
    if (!isHighContrastEnabled) return null;
    return Border.all(color: Colors.white, width: 2);
  }

  // Create accessible button
  static Widget accessibleButton({
    required Widget child,
    required VoidCallback onPressed,
    required String semanticLabel,
    String? semanticHint,
    bool excludeSemantics = false,
  }) {
    return Semantics(
      label: semanticLabel,
      hint: semanticHint,
      button: true,
      enabled: true,
      excludeSemantics: excludeSemantics,
      child: child,
    );
  }

  // Create accessible icon
  static Widget accessibleIcon({
    required IconData icon,
    required String semanticLabel,
    Color? color,
    double? size,
  }) {
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Icon(icon, color: color, size: size),
      ),
    );
  }

  // Create accessible image
  static Widget accessibleImage({
    required Widget image,
    required String semanticLabel,
  }) {
    return Semantics(
      label: semanticLabel,
      image: true,
      child: ExcludeSemantics(child: image),
    );
  }

  // Create accessible text field
  static InputDecoration accessibleInputDecoration({
    required String label,
    String? hint,
    String? error,
    Widget? prefixIcon,
    Widget? suffixIcon,
    InputDecoration? baseDecoration,
  }) {
    return (baseDecoration ?? const InputDecoration()).copyWith(
      labelText: label,
      hintText: hint,
      errorText: error,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
    );
  }

  // Create accessible card
  static Widget accessibleCard({
    required Widget child,
    required String semanticLabel,
    VoidCallback? onTap,
    String? semanticHint,
  }) {
    return Semantics(
      label: semanticLabel,
      hint: semanticHint,
      button: onTap != null,
      child: child,
    );
  }

  // Focus management helpers
  static void requestFocus(BuildContext context, FocusNode focusNode) {
    FocusScope.of(context).requestFocus(focusNode);
  }

  static void unfocus(BuildContext context) {
    FocusScope.of(context).unfocus();
  }

  // Keyboard navigation helpers
  static Widget keyboardNavigable({
    required Widget child,
    required VoidCallback onActivate,
    FocusNode? focusNode,
  }) {
    return Focus(
      focusNode: focusNode,
      onKeyEvent: (node, event) {
        if (event.logicalKey.keyLabel == 'Enter' ||
            event.logicalKey.keyLabel == 'Space') {
          onActivate();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: child,
    );
  }

  // Create accessible list
  static Widget accessibleList({
    required List<Widget> children,
    required String semanticLabel,
    int? itemCount,
  }) {
    return Semantics(
      label: semanticLabel,
      hint: itemCount != null ? '$itemCount items' : null,
      child: Column(children: children),
    );
  }

  // Create accessible grid
  static Widget accessibleGrid({
    required List<Widget> children,
    required String semanticLabel,
    int? itemCount,
  }) {
    return Semantics(
      label: semanticLabel,
      hint: itemCount != null ? '$itemCount items' : null,
      child: Wrap(children: children),
    );
  }

  // Validate accessibility
  static Future<void> validateAccessibility(BuildContext context) async {
    // This would run accessibility checks
    // In production, you'd use tools like:
    // - flutter_accessibility_service
    // - accessibility_tools
    debugPrint('Running accessibility validation...');
  }

  // Get recommended font size
  double getRecommendedFontSize(double baseFontSize) {
    return baseFontSize * getTextScaleFactor();
  }

  // Get recommended spacing
  double getRecommendedSpacing(double baseSpacing) {
    if (isLargeTextEnabled) {
      return baseSpacing * 1.2;
    }
    return baseSpacing;
  }

  // Create accessible tooltip
  static Widget accessibleTooltip({
    required String message,
    required Widget child,
  }) {
    return Tooltip(
      message: message,
      child: Semantics(
        tooltip: message,
        child: child,
      ),
    );
  }
}

