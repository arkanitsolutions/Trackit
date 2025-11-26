import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class QuickStatsWidget extends StatelessWidget {
  final int totalBooks;
  final int booksRead;
  final int totalPages;
  final int currentStreak;

  const QuickStatsWidget({
    super.key,
    required this.totalBooks,
    required this.booksRead,
    required this.totalPages,
    this.currentStreak = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.charcoal,
            AppTheme.charcoal.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.accentBlue.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            icon: Icons.library_books,
            label: 'Total',
            value: totalBooks.toString(),
            color: AppTheme.accentBlue,
          ),
          _buildDivider(),
          _buildStatItem(
            icon: Icons.check_circle,
            label: 'Read',
            value: booksRead.toString(),
            color: AppTheme.successColor,
          ),
          _buildDivider(),
          _buildStatItem(
            icon: Icons.auto_stories,
            label: 'Pages',
            value: _formatNumber(totalPages),
            color: AppTheme.accentPurple,
          ),
          if (currentStreak > 0) ...[
            _buildDivider(),
            _buildStatItem(
              icon: Icons.local_fire_department,
              label: 'Streak',
              value: '$currentStreak',
              color: AppTheme.accentGold,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: AppTheme.pureWhite,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: AppTheme.pureWhite.withOpacity(0.6),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 40,
      width: 1,
      color: AppTheme.pureWhite.withOpacity(0.1),
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}k';
    }
    return number.toString();
  }
}

