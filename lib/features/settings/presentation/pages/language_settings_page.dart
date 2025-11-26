import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/preferences_service.dart';
import '../../../../core/di/injection.dart';

class LanguageSettingsPage extends StatefulWidget {
  const LanguageSettingsPage({super.key});

  @override
  State<LanguageSettingsPage> createState() => _LanguageSettingsPageState();
}

class _LanguageSettingsPageState extends State<LanguageSettingsPage> {
  final _preferencesService = getIt<PreferencesService>();
  
  String _selectedLanguage = 'en';
  String _dateFormat = 'MM/dd/yyyy';
  String _timeFormat = '12h';

  final Map<String, String> _languages = {
    'en': 'English',
    'es': 'Español',
    'fr': 'Français',
    'de': 'Deutsch',
    'it': 'Italiano',
    'pt': 'Português',
    'ja': '日本語',
    'ko': '한국어',
    'zh': '中文',
  };

  final Map<String, String> _dateFormats = {
    'MM/dd/yyyy': 'MM/DD/YYYY (US)',
    'dd/MM/yyyy': 'DD/MM/YYYY (EU)',
    'yyyy-MM-dd': 'YYYY-MM-DD (ISO)',
    'dd MMM yyyy': 'DD MMM YYYY',
  };

  final Map<String, String> _timeFormats = {
    '12h': '12-hour (AM/PM)',
    '24h': '24-hour',
  };

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await _preferencesService.getLanguageSettings();
    setState(() {
      _selectedLanguage = settings['language'] ?? 'en';
      _dateFormat = settings['dateFormat'] ?? 'MM/dd/yyyy';
      _timeFormat = settings['timeFormat'] ?? '12h';
    });
  }

  Future<void> _saveSettings() async {
    await _preferencesService.setLanguageSettings({
      'language': _selectedLanguage,
      'dateFormat': _dateFormat,
      'timeFormat': _timeFormat,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.pureBlack,
      appBar: AppBar(
        backgroundColor: AppTheme.richBlack,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.pureWhite),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Language & Region',
          style: TextStyle(
            color: AppTheme.pureWhite,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection(
            'Language',
            [
              ..._languages.entries.map((entry) {
                return _buildRadioTile(
                  entry.value,
                  entry.key,
                  _selectedLanguage,
                  (value) {
                    setState(() => _selectedLanguage = value!);
                    _saveSettings();
                  },
                );
              }),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            'Date Format',
            [
              ..._dateFormats.entries.map((entry) {
                return _buildRadioTile(
                  entry.value,
                  entry.key,
                  _dateFormat,
                  (value) {
                    setState(() => _dateFormat = value!);
                    _saveSettings();
                  },
                );
              }),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            'Time Format',
            [
              ..._timeFormats.entries.map((entry) {
                return _buildRadioTile(
                  entry.value,
                  entry.key,
                  _timeFormat,
                  (value) {
                    setState(() => _timeFormat = value!);
                    _saveSettings();
                  },
                );
              }),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.deepCharcoal.withOpacity(0.5),
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
              border: Border.all(color: AppTheme.accentBlue.withOpacity(0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: AppTheme.accentBlue, size: 20),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Language changes will take effect after restarting the app',
                    style: TextStyle(
                      color: AppTheme.lightGray,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            title,
            style: const TextStyle(
              color: AppTheme.lightGray,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            gradient: AppTheme.cardGradient,
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
            boxShadow: AppTheme.shadowSoft,
          ),
          child: Column(
            children: children,
          ),
        ),
      ],
    );
  }

  Widget _buildRadioTile<T>(
    String title,
    T value,
    T groupValue,
    ValueChanged<T?> onChanged,
  ) {
    return RadioListTile<T>(
      title: Text(
        title,
        style: const TextStyle(
          color: AppTheme.pureWhite,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      value: value,
      groupValue: groupValue,
      onChanged: onChanged,
      activeColor: AppTheme.accentBlue,
    );
  }
}

