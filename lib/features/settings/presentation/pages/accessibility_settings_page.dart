import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/accessibility_service.dart';
import '../../../../core/di/injection.dart';

class AccessibilitySettingsPage extends StatefulWidget {
  const AccessibilitySettingsPage({super.key});

  @override
  State<AccessibilitySettingsPage> createState() => _AccessibilitySettingsPageState();
}

class _AccessibilitySettingsPageState extends State<AccessibilitySettingsPage> {
  final _accessibilityService = getIt<AccessibilityService>();

  bool _highContrast = false;
  bool _largeText = false;
  bool _reduceMotion = false;
  bool _screenReaderOptimized = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  void _loadSettings() {
    setState(() {
      _highContrast = _accessibilityService.isHighContrastEnabled;
      _largeText = _accessibilityService.isLargeTextEnabled;
      _reduceMotion = _accessibilityService.isReducedMotionEnabled;
      _screenReaderOptimized = _accessibilityService.isScreenReaderOptimized;
    });
  }

  Future<void> _saveHighContrast(bool value) async {
    await _accessibilityService.setHighContrast(value);
    setState(() => _highContrast = value);
  }

  Future<void> _saveLargeText(bool value) async {
    await _accessibilityService.setLargeText(value);
    setState(() => _largeText = value);
  }

  Future<void> _saveReduceMotion(bool value) async {
    await _accessibilityService.setReducedMotion(value);
    setState(() => _reduceMotion = value);
  }

  Future<void> _saveScreenReaderOptimized(bool value) async {
    await _accessibilityService.setScreenReaderOptimized(value);
    setState(() => _screenReaderOptimized = value);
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
          'Accessibility',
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
            'Visual',
            [
              _buildSwitchTile(
                'High Contrast Mode',
                'Use pure black and white for better visibility',
                _highContrast,
                _saveHighContrast,
              ),
              _buildSwitchTile(
                'Large Text',
                'Increase text size throughout the app',
                _largeText,
                _saveLargeText,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            'Motion',
            [
              _buildSwitchTile(
                'Reduce Motion',
                'Minimize animations and transitions',
                _reduceMotion,
                _saveReduceMotion,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            'Screen Reader',
            [
              _buildSwitchTile(
                'Screen Reader Optimization',
                'Optimize for TalkBack and VoiceOver',
                _screenReaderOptimized,
                _saveScreenReaderOptimized,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildInfoCard(),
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

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          color: AppTheme.pureWhite,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          color: AppTheme.lightGray,
          fontSize: 14,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppTheme.accentBlue,
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        boxShadow: AppTheme.shadowSoft,
      ),
      child: const Row(
        children: [
          Icon(
            Icons.info_outline,
            color: AppTheme.accentBlue,
            size: 24,
          ),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              'These settings help make AllTracker more accessible. Changes take effect immediately.',
              style: TextStyle(
                color: AppTheme.lightGray,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

