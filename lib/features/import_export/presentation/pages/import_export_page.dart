import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/import_export_bloc.dart';
import '../bloc/import_export_event.dart';
import '../bloc/import_export_state.dart';

class ImportExportPage extends StatelessWidget {
  const ImportExportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ImportExportBloc>(),
      child: const _ImportExportPageContent(),
    );
  }
}

class _ImportExportPageContent extends StatelessWidget {
  const _ImportExportPageContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.deepCharcoal,
      appBar: AppBar(
        backgroundColor: AppTheme.deepCharcoal,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.pureWhite),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Import & Export',
          style: TextStyle(
            color: AppTheme.pureWhite,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: BlocConsumer<ImportExportBloc, ImportExportState>(
        listener: (context, state) {
          if (state is ImportSuccess) {
            final result = state.result;
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                backgroundColor: AppTheme.charcoal,
                title: const Text(
                  'Import Complete',
                  style: TextStyle(color: AppTheme.pureWhite),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total records: ${result.totalRecords}',
                      style: const TextStyle(color: AppTheme.gray11),
                    ),
                    Text(
                      'Successful: ${result.successfulImports}',
                      style: const TextStyle(color: AppTheme.successColor),
                    ),
                    Text(
                      'Failed: ${result.failedImports}',
                      style: const TextStyle(color: AppTheme.errorColor),
                    ),
                    if (result.hasErrors) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'Errors:',
                        style: TextStyle(
                          color: AppTheme.pureWhite,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        constraints: const BoxConstraints(maxHeight: 200),
                        child: SingleChildScrollView(
                          child: Text(
                            result.errors.take(10).join('\n'),
                            style: const TextStyle(
                              color: AppTheme.errorColor,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('OK'),
                  ),
                ],
              ),
            );
          } else if (state is ExportSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.successColor,
                action: SnackBarAction(
                  label: 'Share',
                  textColor: AppTheme.pureWhite,
                  onPressed: () {
                    Share.shareXFiles([XFile(state.filePath)]);
                  },
                ),
              ),
            );
          } else if (state is ImportExportError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.errorColor,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is ImportExportLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppTheme.accentBlue,
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Import Section
                _buildSectionTitle('Import'),
                const SizedBox(height: 16),
                _buildImportCard(
                  context,
                  icon: Icons.file_upload,
                  title: 'Import from Goodreads',
                  description: 'Import your books from a Goodreads CSV export',
                  color: AppTheme.accentBlue,
                  onTap: () => _pickAndImportGoodreadsCsv(context),
                ),
                const SizedBox(height: 12),
                _buildImportCard(
                  context,
                  icon: Icons.restore,
                  title: 'Restore from Backup',
                  description: 'Restore all data from a JSON backup file',
                  color: AppTheme.accentPurple,
                  onTap: () => _pickAndImportJson(context),
                ),

                const SizedBox(height: 32),

                // Export Section
                _buildSectionTitle('Export'),
                const SizedBox(height: 16),
                _buildExportCard(
                  context,
                  icon: Icons.file_download,
                  title: 'Export to CSV',
                  description: 'Export all books to a CSV file',
                  color: AppTheme.accentTeal,
                  onTap: () {
                    context.read<ImportExportBloc>().add(const ExportToCsvEvent());
                  },
                ),
                const SizedBox(height: 12),
                _buildExportCard(
                  context,
                  icon: Icons.backup,
                  title: 'Backup to JSON',
                  description: 'Create a complete backup of all your data',
                  color: AppTheme.accentGold,
                  onTap: () {
                    context.read<ImportExportBloc>().add(const ExportToJsonEvent());
                  },
                ),

                const SizedBox(height: 32),

                // Info Section
                _buildInfoSection(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppTheme.pureWhite,
        fontSize: 24,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _buildImportCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.charcoal,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppTheme.pureWhite,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      color: AppTheme.gray11,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: AppTheme.gray11,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExportCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.charcoal,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppTheme.pureWhite,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      color: AppTheme.gray11,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              color: AppTheme.gray11,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.charcoal.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.gray11.withOpacity(0.2)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline, color: AppTheme.accentBlue, size: 20),
              SizedBox(width: 8),
              Text(
                'Information',
                style: TextStyle(
                  color: AppTheme.pureWhite,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            '• Goodreads CSV: Export your library from Goodreads.com and import it here\n'
            '• CSV Export: Creates a CSV file compatible with other apps\n'
            '• JSON Backup: Complete backup including all metadata\n'
            '• JSON Restore: Restores all data from a previous backup',
            style: TextStyle(
              color: AppTheme.gray11,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickAndImportGoodreadsCsv(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );

    if (result != null && result.files.single.path != null) {
      if (context.mounted) {
        context.read<ImportExportBloc>().add(
          ImportGoodreadsCsvEvent(result.files.single.path!),
        );
      }
    }
  }

  Future<void> _pickAndImportJson(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result != null && result.files.single.path != null) {
      if (context.mounted) {
        context.read<ImportExportBloc>().add(
          ImportFromJsonEvent(result.files.single.path!),
        );
      }
    }
  }
}

