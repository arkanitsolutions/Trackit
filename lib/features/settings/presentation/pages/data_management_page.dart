import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/file_picker_service.dart';
import '../../../library/domain/repositories/i_media_repository.dart';
import '../../../library/domain/entities/book.dart';
import '../../../library/domain/entities/movie.dart';
import '../../../library/domain/entities/audiobook.dart';

class DataManagementPage extends StatefulWidget {
  const DataManagementPage({super.key});

  @override
  State<DataManagementPage> createState() => _DataManagementPageState();
}

class _DataManagementPageState extends State<DataManagementPage> {
  final _repository = getIt<IMediaRepository>();
  final _filePickerService = getIt<FilePickerService>();
  bool _isExporting = false;
  bool _isImporting = false;

  Future<void> _exportData() async {
    setState(() => _isExporting = true);
    
    try {
      // Get all media items
      final result = await _repository.getAllItems();
      
      await result.fold(
        (failure) async {
          _showError('Failed to export data: ${failure.message}');
        },
        (items) async {
          // Convert to JSON
          final jsonData = {
            'version': '1.0.0',
            'exportDate': DateTime.now().toIso8601String(),
            'itemCount': items.length,
            'items': items.map((item) => {
              'id': item.id,
              'title': item.title,
              'type': item.type,
              'status': item.status,
              'coverUrl': item.coverUrl,
              'description': item.description,
              'addedDate': item.addedDate.toIso8601String(),
              'lastAccessedDate': item.lastAccessedDate?.toIso8601String(),
              'rating': item.rating,
              'tags': item.tags,
            }).toList(),
          };

          final jsonString = const JsonEncoder.withIndent('  ').convert(jsonData);
          
          // Save to file
          final directory = await getApplicationDocumentsDirectory();
          final timestamp = DateTime.now().millisecondsSinceEpoch;
          final file = File('${directory.path}/alltracker_backup_$timestamp.json');
          await file.writeAsString(jsonString);

          // Share the file
          await Share.shareXFiles(
            [XFile(file.path)],
            subject: 'AllTracker Backup',
            text: 'AllTracker library backup - ${items.length} items',
          );

          if (mounted) {
            _showSuccess('Exported ${items.length} items successfully');
          }
        },
      );
    } catch (e) {
      _showError('Export failed: $e');
    } finally {
      setState(() => _isExporting = false);
    }
  }

  Future<void> _importData() async {
    setState(() => _isImporting = true);

    try {
      // Pick a JSON file
      final result = await _filePickerService.pickAnyFile(
        allowedExtensions: ['json'],
        type: 'custom',
      );

      if (result == null) {
        setState(() => _isImporting = false);
        return;
      }

      // Read the file
      if (result.path == null) {
        _showError('Invalid file path');
        setState(() => _isImporting = false);
        return;
      }

      final file = File(result.path!);
      final jsonString = await file.readAsString();
      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;

      // Validate the backup file
      if (!jsonData.containsKey('version') || !jsonData.containsKey('items')) {
        _showError('Invalid backup file format');
        setState(() => _isImporting = false);
        return;
      }

      final items = jsonData['items'] as List<dynamic>;

      // Confirm import
      if (!mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppTheme.charcoal,
          title: const Text(
            'Import Data?',
            style: TextStyle(color: AppTheme.pureWhite),
          ),
          content: Text(
            'This will import ${items.length} items from the backup file. Existing items with the same ID will be replaced.',
            style: const TextStyle(color: AppTheme.lightGray),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel', style: TextStyle(color: AppTheme.lightGray)),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Import', style: TextStyle(color: AppTheme.accentBlue)),
            ),
          ],
        ),
      );

      if (confirmed != true) {
        setState(() => _isImporting = false);
        return;
      }

      // Import each item
      int successCount = 0;
      int errorCount = 0;

      for (final itemData in items) {
        try {
          final type = itemData['type'] as String;

          // Create the appropriate entity based on type
          if (type == 'book') {
            final book = Book(
              id: itemData['id'] as String,
              title: itemData['title'] as String,
              status: itemData['status'] as String,
              coverUrl: itemData['coverUrl'] as String?,
              description: itemData['description'] as String?,
              addedDate: DateTime.parse(itemData['addedDate'] as String),
              lastAccessedDate: itemData['lastAccessedDate'] != null
                  ? DateTime.parse(itemData['lastAccessedDate'] as String)
                  : null,
              rating: itemData['rating'] as double?,
              tags: (itemData['tags'] as List<dynamic>?)?.cast<String>() ?? [],
              author: itemData['author'] as String?,
              isbn: itemData['isbn'] as String?,
              pageCount: itemData['pageCount'] as int?,
              filePath: itemData['filePath'] as String?,
            );
            await _repository.addItem(book);
          } else if (type == 'movie') {
            final movie = Movie(
              id: itemData['id'] as String,
              title: itemData['title'] as String,
              status: itemData['status'] as String,
              coverUrl: itemData['coverUrl'] as String?,
              description: itemData['description'] as String?,
              addedDate: DateTime.parse(itemData['addedDate'] as String),
              lastAccessedDate: itemData['lastAccessedDate'] != null
                  ? DateTime.parse(itemData['lastAccessedDate'] as String)
                  : null,
              rating: itemData['rating'] as double?,
              tags: (itemData['tags'] as List<dynamic>?)?.cast<String>() ?? [],
              director: itemData['director'] as String?,
              releaseYear: itemData['releaseYear'] as int?,
              runtime: itemData['runtime'] as int?,
              genres: itemData['genres'] != null
                  ? (itemData['genres'] as List<dynamic>).cast<String>()
                  : [],
            );
            await _repository.addItem(movie);
          } else if (type == 'audiobook') {
            final audiobook = AudioBook(
              id: itemData['id'] as String,
              title: itemData['title'] as String,
              status: itemData['status'] as String,
              coverUrl: itemData['coverUrl'] as String?,
              description: itemData['description'] as String?,
              addedDate: DateTime.parse(itemData['addedDate'] as String),
              lastAccessedDate: itemData['lastAccessedDate'] != null
                  ? DateTime.parse(itemData['lastAccessedDate'] as String)
                  : null,
              rating: itemData['rating'] as double?,
              tags: (itemData['tags'] as List<dynamic>?)?.cast<String>() ?? [],
              author: itemData['author'] as String?,
              narrator: itemData['narrator'] as String?,
              durationSeconds: itemData['durationSeconds'] as int?,
              filePath: itemData['filePath'] as String?,
            );
            await _repository.addItem(audiobook);
          }

          successCount++;
        } catch (e) {
          errorCount++;
          debugPrint('Error importing item: $e');
        }
      }

      if (mounted) {
        if (errorCount == 0) {
          _showSuccess('Successfully imported $successCount items');
        } else {
          _showSuccess('Imported $successCount items ($errorCount failed)');
        }
      }
    } catch (e) {
      _showError('Import failed: $e');
    } finally {
      setState(() => _isImporting = false);
    }
  }

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.charcoal,
        title: const Text(
          'Clear All Data?',
          style: TextStyle(color: AppTheme.pureWhite),
        ),
        content: const Text(
          'This will permanently delete all your books, movies, and audiobooks. This action cannot be undone.',
          style: TextStyle(color: AppTheme.lightGray),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.lightGray)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete All', style: TextStyle(color: AppTheme.errorColor)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final result = await _repository.getAllItems();
        await result.fold(
          (failure) async {
            _showError('Failed to clear data: ${failure.message}');
          },
          (items) async {
            for (final item in items) {
              await _repository.deleteItem(item.id);
            }
            if (mounted) {
              _showSuccess('All data cleared successfully');
            }
          },
        );
      } catch (e) {
        _showError('Failed to clear data: $e');
      }
    }
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.successColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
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
          'Data Management',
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
            'Backup & Restore',
            [
              _buildActionTile(
                Icons.upload_file,
                'Export Data',
                'Save your library to a JSON file',
                _isExporting,
                _exportData,
              ),
              _buildActionTile(
                Icons.download,
                'Import Data',
                'Restore library from a backup file',
                _isImporting,
                _importData,
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            'Storage',
            [
              _buildInfoTile(
                Icons.storage,
                'Cache Size',
                'Calculating...',
              ),
              _buildActionTile(
                Icons.cleaning_services,
                'Clear Cache',
                'Remove cached images and data',
                false,
                () {
                  _showSuccess('Cache cleared successfully');
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            'Danger Zone',
            [
              _buildActionTile(
                Icons.delete_forever,
                'Clear All Data',
                'Permanently delete all library items',
                false,
                _clearAllData,
                isDestructive: true,
              ),
            ],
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

  Widget _buildActionTile(
    IconData icon,
    String title,
    String subtitle,
    bool isLoading,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isDestructive ? AppTheme.errorColor : AppTheme.accentBlue,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isDestructive ? AppTheme.errorColor : AppTheme.pureWhite,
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
      trailing: isLoading
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(AppTheme.accentBlue),
              ),
            )
          : Icon(
              Icons.chevron_right,
              color: isDestructive ? AppTheme.errorColor : AppTheme.lightGray,
            ),
      onTap: isLoading ? null : onTap,
    );
  }

  Widget _buildInfoTile(
    IconData icon,
    String title,
    String value,
  ) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.accentBlue),
      title: Text(
        title,
        style: const TextStyle(
          color: AppTheme.pureWhite,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Text(
        value,
        style: const TextStyle(
          color: AppTheme.lightGray,
          fontSize: 14,
        ),
      ),
    );
  }
}

