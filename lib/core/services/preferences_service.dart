import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for managing app preferences and settings
@lazySingleton
class PreferencesService {
  SharedPreferences? _prefs;

  /// Initialize the preferences service
  Future<void> initialize() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Ensure preferences are initialized
  Future<void> _ensureInitialized() async {
    if (_prefs == null) {
      await initialize();
    }
  }

  // Theme Settings
  static const String _accentColorKey = 'accent_color';
  static const String _useSystemThemeKey = 'use_system_theme';

  /// Get accent color (as hex string)
  Future<String?> getAccentColor() async {
    await _ensureInitialized();
    return _prefs!.getString(_accentColorKey);
  }

  /// Set accent color (as hex string)
  Future<void> setAccentColor(String colorHex) async {
    await _ensureInitialized();
    await _prefs!.setString(_accentColorKey, colorHex);
  }

  /// Get use system theme setting
  Future<bool> getUseSystemTheme() async {
    await _ensureInitialized();
    return _prefs!.getBool(_useSystemThemeKey) ?? false;
  }

  /// Set use system theme setting
  Future<void> setUseSystemTheme(bool value) async {
    await _ensureInitialized();
    await _prefs!.setBool(_useSystemThemeKey, value);
  }

  // Library Settings
  static const String _defaultMediaStatusKey = 'default_media_status';
  static const String _showCompletedKey = 'show_completed';
  static const String _sortOrderKey = 'sort_order';

  /// Get default media status
  Future<String> getDefaultMediaStatus() async {
    await _ensureInitialized();
    return _prefs!.getString(_defaultMediaStatusKey) ?? 'To Watch';
  }

  /// Set default media status
  Future<void> setDefaultMediaStatus(String status) async {
    await _ensureInitialized();
    await _prefs!.setString(_defaultMediaStatusKey, status);
  }

  /// Get show completed setting
  Future<bool> getShowCompleted() async {
    await _ensureInitialized();
    return _prefs!.getBool(_showCompletedKey) ?? true;
  }

  /// Set show completed setting
  Future<void> setShowCompleted(bool value) async {
    await _ensureInitialized();
    await _prefs!.setBool(_showCompletedKey, value);
  }

  /// Get sort order
  Future<String> getSortOrder() async {
    await _ensureInitialized();
    return _prefs!.getString(_sortOrderKey) ?? 'date_added';
  }

  /// Set sort order
  Future<void> setSortOrder(String order) async {
    await _ensureInitialized();
    await _prefs!.setString(_sortOrderKey, order);
  }

  // Notification Settings
  static const String _enableNotificationsKey = 'enable_notifications';
  static const String _notificationTimeKey = 'notification_time';

  /// Get enable notifications setting
  Future<bool> getEnableNotifications() async {
    await _ensureInitialized();
    return _prefs!.getBool(_enableNotificationsKey) ?? false;
  }

  /// Set enable notifications setting
  Future<void> setEnableNotifications(bool value) async {
    await _ensureInitialized();
    await _prefs!.setBool(_enableNotificationsKey, value);
  }

  /// Get notification time (as hour of day)
  Future<int> getNotificationTime() async {
    await _ensureInitialized();
    return _prefs!.getInt(_notificationTimeKey) ?? 20; // Default 8 PM
  }

  /// Set notification time (as hour of day)
  Future<void> setNotificationTime(int hour) async {
    await _ensureInitialized();
    await _prefs!.setInt(_notificationTimeKey, hour);
  }

  // Language Settings
  static const String _languageCodeKey = 'language_code';

  /// Get language code
  Future<String?> getLanguageCode() async {
    await _ensureInitialized();
    return _prefs!.getString(_languageCodeKey);
  }

  /// Set language code
  Future<void> setLanguageCode(String code) async {
    await _ensureInitialized();
    await _prefs!.setString(_languageCodeKey, code);
  }

  // Accessibility Settings
  static const String _highContrastModeKey = 'high_contrast_mode';
  static const String _fontScaleKey = 'font_scale';

  /// Get high contrast mode setting
  Future<bool> getHighContrastMode() async {
    await _ensureInitialized();
    return _prefs!.getBool(_highContrastModeKey) ?? false;
  }

  /// Set high contrast mode setting
  Future<void> setHighContrastMode(bool value) async {
    await _ensureInitialized();
    await _prefs!.setBool(_highContrastModeKey, value);
  }

  /// Get font scale
  Future<double> getFontScale() async {
    await _ensureInitialized();
    return _prefs!.getDouble(_fontScaleKey) ?? 1.0;
  }

  /// Set font scale
  Future<void> setFontScale(double scale) async {
    await _ensureInitialized();
    await _prefs!.setDouble(_fontScaleKey, scale);
  }

  // Data Management
  static const String _lastBackupDateKey = 'last_backup_date';
  static const String _autoBackupKey = 'auto_backup';

  /// Get last backup date
  Future<DateTime?> getLastBackupDate() async {
    await _ensureInitialized();
    final timestamp = _prefs!.getInt(_lastBackupDateKey);
    return timestamp != null ? DateTime.fromMillisecondsSinceEpoch(timestamp) : null;
  }

  /// Set last backup date
  Future<void> setLastBackupDate(DateTime date) async {
    await _ensureInitialized();
    await _prefs!.setInt(_lastBackupDateKey, date.millisecondsSinceEpoch);
  }

  /// Get auto backup setting
  Future<bool> getAutoBackup() async {
    await _ensureInitialized();
    return _prefs!.getBool(_autoBackupKey) ?? false;
  }

  /// Set auto backup setting
  Future<void> setAutoBackup(bool value) async {
    await _ensureInitialized();
    await _prefs!.setBool(_autoBackupKey, value);
  }

  /// Clear all preferences
  Future<void> clearAll() async {
    await _ensureInitialized();
    await _prefs!.clear();
  }

  // Grouped Settings Methods

  /// Get all theme settings as a map
  Future<Map<String, dynamic>> getThemeSettings() async {
    await _ensureInitialized();
    return {
      'darkMode': _prefs!.getBool('theme_dark_mode') ?? true,
      'useSystemTheme': _prefs!.getBool(_useSystemThemeKey) ?? false,
      'accentColor': _prefs!.getString(_accentColorKey) ?? 'blue',
      'compactView': _prefs!.getBool('theme_compact_view') ?? false,
      'showCoverImages': _prefs!.getBool('theme_show_covers') ?? true,
      'animationsEnabled': _prefs!.getBool('theme_animations') ?? true,
    };
  }

  /// Set all theme settings from a map
  Future<void> setThemeSettings(Map<String, dynamic> settings) async {
    await _ensureInitialized();
    if (settings.containsKey('darkMode')) {
      await _prefs!.setBool('theme_dark_mode', settings['darkMode']);
    }
    if (settings.containsKey('useSystemTheme')) {
      await _prefs!.setBool(_useSystemThemeKey, settings['useSystemTheme']);
    }
    if (settings.containsKey('accentColor')) {
      await _prefs!.setString(_accentColorKey, settings['accentColor']);
    }
    if (settings.containsKey('compactView')) {
      await _prefs!.setBool('theme_compact_view', settings['compactView']);
    }
    if (settings.containsKey('showCoverImages')) {
      await _prefs!.setBool('theme_show_covers', settings['showCoverImages']);
    }
    if (settings.containsKey('animationsEnabled')) {
      await _prefs!.setBool('theme_animations', settings['animationsEnabled']);
    }
  }

  /// Get all library settings as a map
  Future<Map<String, dynamic>> getLibrarySettings() async {
    await _ensureInitialized();
    return {
      'defaultView': _prefs!.getString('library_default_view') ?? 'all',
      'sortBy': _prefs!.getString(_sortOrderKey) ?? 'dateAdded',
      'sortAscending': _prefs!.getBool('library_sort_ascending') ?? false,
      'showProgress': _prefs!.getBool('library_show_progress') ?? true,
      'autoMarkCompleted': _prefs!.getBool('library_auto_complete') ?? true,
      'confirmDelete': _prefs!.getBool('library_confirm_delete') ?? true,
    };
  }

  /// Set all library settings from a map
  Future<void> setLibrarySettings(Map<String, dynamic> settings) async {
    await _ensureInitialized();
    if (settings.containsKey('defaultView')) {
      await _prefs!.setString('library_default_view', settings['defaultView']);
    }
    if (settings.containsKey('sortBy')) {
      await _prefs!.setString(_sortOrderKey, settings['sortBy']);
    }
    if (settings.containsKey('sortAscending')) {
      await _prefs!.setBool('library_sort_ascending', settings['sortAscending']);
    }
    if (settings.containsKey('showProgress')) {
      await _prefs!.setBool('library_show_progress', settings['showProgress']);
    }
    if (settings.containsKey('autoMarkCompleted')) {
      await _prefs!.setBool('library_auto_complete', settings['autoMarkCompleted']);
    }
    if (settings.containsKey('confirmDelete')) {
      await _prefs!.setBool('library_confirm_delete', settings['confirmDelete']);
    }
  }

  /// Get all accessibility settings as a map
  Future<Map<String, dynamic>> getAccessibilitySettings() async {
    await _ensureInitialized();
    return {
      'textScale': _prefs!.getDouble(_fontScaleKey) ?? 1.0,
      'highContrast': _prefs!.getBool(_highContrastModeKey) ?? false,
      'reduceMotion': _prefs!.getBool('accessibility_reduce_motion') ?? false,
      'screenReaderOptimized': _prefs!.getBool('accessibility_screen_reader') ?? false,
      'largeButtons': _prefs!.getBool('accessibility_large_buttons') ?? false,
      'hapticFeedback': _prefs!.getBool('accessibility_haptic') ?? true,
    };
  }

  /// Set all accessibility settings from a map
  Future<void> setAccessibilitySettings(Map<String, dynamic> settings) async {
    await _ensureInitialized();
    if (settings.containsKey('textScale')) {
      await _prefs!.setDouble(_fontScaleKey, settings['textScale']);
    }
    if (settings.containsKey('highContrast')) {
      await _prefs!.setBool(_highContrastModeKey, settings['highContrast']);
    }
    if (settings.containsKey('reduceMotion')) {
      await _prefs!.setBool('accessibility_reduce_motion', settings['reduceMotion']);
    }
    if (settings.containsKey('screenReaderOptimized')) {
      await _prefs!.setBool('accessibility_screen_reader', settings['screenReaderOptimized']);
    }
    if (settings.containsKey('largeButtons')) {
      await _prefs!.setBool('accessibility_large_buttons', settings['largeButtons']);
    }
    if (settings.containsKey('hapticFeedback')) {
      await _prefs!.setBool('accessibility_haptic', settings['hapticFeedback']);
    }
  }

  /// Get all language settings as a map
  Future<Map<String, dynamic>> getLanguageSettings() async {
    await _ensureInitialized();
    return {
      'language': _prefs!.getString(_languageCodeKey) ?? 'en',
      'dateFormat': _prefs!.getString('language_date_format') ?? 'MM/dd/yyyy',
      'timeFormat': _prefs!.getString('language_time_format') ?? '12h',
    };
  }

  /// Set all language settings from a map
  Future<void> setLanguageSettings(Map<String, dynamic> settings) async {
    await _ensureInitialized();
    if (settings.containsKey('language')) {
      await _prefs!.setString(_languageCodeKey, settings['language']);
    }
    if (settings.containsKey('dateFormat')) {
      await _prefs!.setString('language_date_format', settings['dateFormat']);
    }
    if (settings.containsKey('timeFormat')) {
      await _prefs!.setString('language_time_format', settings['timeFormat']);
    }
  }
}

