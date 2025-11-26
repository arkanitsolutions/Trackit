import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepCharcoal,
      appBar: AppBar(
        backgroundColor: AppTheme.charcoal,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.pureWhite),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Settings',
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
          _buildSectionHeader('API Configuration'),
          _buildSettingsTile(
            context,
            icon: Icons.key,
            title: 'API Keys',
            subtitle: 'Configure TMDB and Google Books API keys',
            onTap: () => context.push('/settings/api-keys'),
          ),
          const SizedBox(height: 24),
          
          _buildSectionHeader('Appearance'),
          _buildSettingsTile(
            context,
            icon: Icons.palette,
            title: 'Theme',
            subtitle: 'Customize app appearance',
            onTap: () => context.push('/settings/theme'),
          ),
          const SizedBox(height: 24),
          
          _buildSectionHeader('Library'),
          _buildSettingsTile(
            context,
            icon: Icons.library_books,
            title: 'Library Preferences',
            subtitle: 'Default status, sorting, and filters',
            onTap: () => context.push('/settings/library'),
          ),
          const SizedBox(height: 24),
          
          _buildSectionHeader('Data'),
          _buildSettingsTile(
            context,
            icon: Icons.import_export,
            title: 'Import & Export',
            subtitle: 'Import from Goodreads, export to CSV/JSON',
            onTap: () => context.push('/import-export'),
          ),
          _buildSettingsTile(
            context,
            icon: Icons.backup,
            title: 'Backup & Restore',
            subtitle: 'Export and import your library',
            onTap: () => context.push('/settings/data-management'),
          ),
          const SizedBox(height: 24),
          
          _buildSectionHeader('Accessibility'),
          _buildSettingsTile(
            context,
            icon: Icons.accessibility,
            title: 'Accessibility',
            subtitle: 'High contrast, font size, and more',
            onTap: () => context.push('/settings/accessibility'),
          ),
          const SizedBox(height: 24),

          _buildSectionHeader('Language'),
          _buildSettingsTile(
            context,
            icon: Icons.language,
            title: 'Language',
            subtitle: 'Change app language',
            onTap: () => context.push('/settings/language'),
          ),
          const SizedBox(height: 24),

          _buildSectionHeader('Content'),
          _buildSettingsTile(
            context,
            icon: Icons.rate_review,
            title: 'My Reviews',
            subtitle: 'View and manage your reviews',
            onTap: () => context.push('/reviews'),
          ),
          _buildSettingsTile(
            context,
            icon: Icons.format_quote,
            title: 'Quotes & Highlights',
            subtitle: 'Save your favorite quotes',
            onTap: () => context.push('/quotes'),
          ),
          _buildSettingsTile(
            context,
            icon: Icons.collections_bookmark,
            title: 'Series Tracking',
            subtitle: 'Organize books into series',
            onTap: () => context.push('/series'),
          ),
          _buildSettingsTile(
            context,
            icon: Icons.auto_awesome,
            title: 'Recommendations',
            subtitle: 'Discover your next favorite book',
            onTap: () => context.push('/recommendations'),
          ),
          const SizedBox(height: 24),

          _buildSectionHeader('Insights'),
          _buildSettingsTile(
            context,
            icon: Icons.bar_chart,
            title: 'Statistics',
            subtitle: 'View your reading and watching stats',
            onTap: () => context.push('/statistics'),
          ),
          const SizedBox(height: 24),

          _buildSectionHeader('About'),
          _buildSettingsTile(
            context,
            icon: Icons.info,
            title: 'About AllTracker',
            subtitle: 'Version, licenses, and more',
            onTap: () => context.push('/settings/about'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: AppTheme.gray9,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        boxShadow: AppTheme.shadowSoft,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.accentBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
                  ),
                  child: Icon(
                    icon,
                    color: AppTheme.accentBlue,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: AppTheme.gray13,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: AppTheme.gray9,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  color: AppTheme.gray8,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

