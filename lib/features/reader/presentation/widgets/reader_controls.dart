import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/reader_state.dart';

class ReaderControls extends StatelessWidget {
  final double fontSize;
  final double brightness;
  final ReadingMode readingMode;
  final ValueChanged<double> onFontSizeChanged;
  final ValueChanged<double> onBrightnessChanged;
  final VoidCallback onToggleReadingMode;

  const ReaderControls({
    super.key,
    required this.fontSize,
    required this.brightness,
    required this.readingMode,
    required this.onFontSizeChanged,
    required this.onBrightnessChanged,
    required this.onToggleReadingMode,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            Colors.black.withOpacity(0.9),
            Colors.transparent,
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Reading mode toggle
              _buildReadingModeToggle(context),
              const SizedBox(height: 16),
              _buildControlRow(
                context,
                icon: Icons.format_size,
                label: 'Font Size',
                value: fontSize,
                min: 12,
                max: 24,
                onChanged: onFontSizeChanged,
              ),
              const SizedBox(height: 16),
              _buildControlRow(
                context,
                icon: Icons.brightness_6,
                label: 'Brightness',
                value: brightness,
                min: 0.3,
                max: 1.0,
                onChanged: onBrightnessChanged,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Row(
      children: [
        Icon(icon, color: Colors.white),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Slider(
                value: value,
                min: min,
                max: max,
                activeColor: AppTheme.primaryColor,
                inactiveColor: Colors.white.withOpacity(0.3),
                onChanged: onChanged,
              ),
            ],
          ),
        ),
        Text(
          value.toStringAsFixed(1),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildReadingModeToggle(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_stories, color: Colors.white),
          const SizedBox(width: 12),
          const Text(
            'Reading Mode',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildModeButton(
                  label: 'Scroll',
                  icon: Icons.view_day,
                  isSelected: readingMode == ReadingMode.scroll,
                  onTap: readingMode == ReadingMode.scroll ? null : onToggleReadingMode,
                ),
                _buildModeButton(
                  label: 'Page Flip',
                  icon: Icons.auto_stories_outlined,
                  isSelected: readingMode == ReadingMode.pageFlip,
                  onTap: readingMode == ReadingMode.pageFlip ? null : onToggleReadingMode,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeButton({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: Colors.white,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

