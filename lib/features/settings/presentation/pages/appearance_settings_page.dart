import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_bloc.dart';
import '../../../../core/theme/theme_event.dart';
import '../../../../core/theme/theme_state.dart';

class AppearanceSettingsPage extends StatelessWidget {
  const AppearanceSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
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
              'Appearance',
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
                context,
                'Theme',
                [
                  _buildSwitchTile(
                    context,
                    'Dark Mode',
                    'Use dark theme',
                    themeState.isDarkMode,
                    (value) {
                      context.read<ThemeBloc>().add(ToggleDarkMode(value));
                    },
                    enabled: !themeState.useSystemTheme,
                  ),
                  _buildSwitchTile(
                    context,
                    'Use System Theme',
                    'Follow system theme settings',
                    themeState.useSystemTheme,
                    (value) {
                      context.read<ThemeBloc>().add(ToggleSystemTheme(value));
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildSection(
                context,
                'Accent Color',
                [
                  _buildAccentColorPicker(context, themeState.accentColorKey),
                ],
              ),
              const SizedBox(height: 24),
              _buildSection(
                context,
                'Display',
                [
                  _buildSwitchTile(
                    context,
                    'Compact View',
                    'Show more items on screen',
                    themeState.compactView,
                    (value) {
                      context.read<ThemeBloc>().add(ToggleCompactView(value));
                    },
                  ),
                  _buildSwitchTile(
                    context,
                    'Show Cover Images',
                    'Display book and movie covers',
                    themeState.showCoverImages,
                    (value) {
                      context.read<ThemeBloc>().add(ToggleShowCoverImages(value));
                    },
                  ),
                  _buildSwitchTile(
                    context,
                    'Animations',
                    'Enable smooth animations',
                    themeState.animationsEnabled,
                    (value) {
                      context.read<ThemeBloc>().add(ToggleAnimations(value));
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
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
    BuildContext context,
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged, {
    bool enabled = true,
  }) {
    return ListTile(
      title: Text(
        title,
        style: TextStyle(
          color: enabled ? AppTheme.pureWhite : AppTheme.mediumGray,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: enabled ? AppTheme.lightGray : AppTheme.darkGray,
          fontSize: 14,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: enabled ? onChanged : null,
        activeColor: AppTheme.accentBlue,
      ),
    );
  }

  Widget _buildAccentColorPicker(BuildContext context, String currentAccentColor) {
    final colors = {
      'blue': AppTheme.accentBlue,
      'purple': AppTheme.accentPurple,
      'teal': AppTheme.accentTeal,
      'gold': AppTheme.accentGold,
    };

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: colors.entries.map((entry) {
          final isSelected = currentAccentColor == entry.key;
          return GestureDetector(
            onTap: () {
              context.read<ThemeBloc>().add(ChangeAccentColor(entry.key));
            },
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: entry.value,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppTheme.pureWhite : Colors.transparent,
                  width: 3,
                ),
                boxShadow: isSelected ? AppTheme.glowShadow : null,
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: AppTheme.pureWhite, size: 30)
                  : null,
            ),
          );
        }).toList(),
      ),
    );
  }
}

