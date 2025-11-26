import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  String _version = 'Loading...';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        _version = '${packageInfo.version} (${packageInfo.buildNumber})';
      });
    } catch (e) {
      setState(() {
        _version = '1.0.0';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.gray1,
      appBar: AppBar(
        backgroundColor: AppTheme.gray2,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.gray13),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'About',
          style: TextStyle(
            color: AppTheme.gray13,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.accentBlue, AppTheme.accentPurple],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(
                    Icons.track_changes_rounded,
                    size: 64,
                    color: AppTheme.gray13,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'AllTracker',
                  style: TextStyle(
                    color: AppTheme.gray13,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Version $_version',
                  style: const TextStyle(
                    color: AppTheme.gray9,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _buildInfoCard(
            'Description',
            'A premium media tracker for books, movies, audiobooks, and more. Track your progress, organize your library, and never lose track of what you\'re reading or watching.',
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            'Features',
            '• Track books, movies, and audiobooks\n'
            '• EPUB reader with customization\n'
            '• Audio player with background playback\n'
            '• Cloud sync with Google Drive\n'
            '• Statistics and analytics\n'
            '• Custom collections\n'
            '• Multi-language support',
          ),
          const SizedBox(height: 16),
          _buildInfoCard(
            'Developer',
            'Built with Flutter\n'
            'Clean Architecture\n'
            'BLoC State Management',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, String content) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        boxShadow: AppTheme.shadowSoft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppTheme.gray13,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: const TextStyle(
              color: AppTheme.gray10,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

