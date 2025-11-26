import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/book.dart';
import '../bloc/library_bloc.dart';
import '../bloc/library_event.dart';

class DebugTestDataPage extends StatefulWidget {
  const DebugTestDataPage({super.key});

  @override
  State<DebugTestDataPage> createState() => _DebugTestDataPageState();
}

class _DebugTestDataPageState extends State<DebugTestDataPage> {
  final _uuid = const Uuid();
  String _statusMessage = '';
  bool _isLoading = false;

  Future<void> _addTestBook() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Creating test book...';
    });

    try {
      // Get the EPUB file path
      const epubPath = '/data/user/0/com.alltracker/app_flutter/pride_and_prejudice.epub';
      
      // Check if we need to copy the file from assets
      final epubFile = File(epubPath);
      if (!await epubFile.exists()) {
        setState(() {
          _statusMessage = 'Copying EPUB file from assets...';
        });
        
        // For now, we'll use a placeholder path
        // In a real scenario, you'd copy from assets to app directory
      }

      final bookId = _uuid.v4();

      // Create the test book
      final testBook = Book(
        id: bookId,
        title: 'Pride and Prejudice',
        author: 'Jane Austen',
        description: 'A classic novel of manners, Pride and Prejudice follows the turbulent relationship between Elizabeth Bennet and Fitzwilliam Darcy. Set in early 19th-century England, this beloved story explores themes of love, reputation, and class through wit and social commentary.',
        coverUrl: 'https://www.gutenberg.org/cache/epub/1342/pg1342.cover.medium.jpg',
        addedDate: DateTime.now(),
        status: 'todo',
        rating: 0.0,
        tags: const ['Classic', 'Romance', 'Literature', 'Test Book'],
        pageCount: 432,
        publisher: 'Project Gutenberg',
        publishedDate: DateTime(1813, 1, 28),
        language: 'en',
        categories: const ['Fiction', 'Romance', 'Classic Literature'],
        filePath: epubPath,
        isbn: '9780141439518',
      );

      // Add the book to the library
      if (mounted) {
        context.read<LibraryBloc>().add(AddMediaItemEvent(testBook));
      }

      setState(() {
        _isLoading = false;
        _statusMessage = '✅ Test book "Pride and Prejudice" added successfully!\n\n'
            '📚 Book Details:\n'
            '   • Title: ${testBook.title}\n'
            '   • Author: ${testBook.author}\n'
            '   • Pages: ${testBook.pageCount}\n'
            '   • Status: ${testBook.status}\n\n'
            '🎉 You can now:\n'
            '   1. Go back to Library\n'
            '   2. Find "Pride and Prejudice"\n'
            '   3. Click to view details\n'
            '   4. Set reading progress\n'
            '   5. Test the EPUB reader';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = '❌ Error: $e';
      });
    }
  }

  Future<void> _addTestBookWithProgress() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Creating test book with progress...';
    });

    try {
      // Copy EPUB from assets to app directory
      final appDir = await getApplicationDocumentsDirectory();
      final epubFile = File('${appDir.path}/pride_and_prejudice.epub');

      // Copy from assets if not already exists
      if (!await epubFile.exists()) {
        final byteData = await rootBundle.load('assets/sample_books/pride_and_prejudice.epub');
        await epubFile.writeAsBytes(byteData.buffer.asUint8List());
      }

      final epubPath = epubFile.path;
      final bookId = _uuid.v4();

      // Create the test book with in_progress status
      final testBook = Book(
        id: bookId,
        title: 'Pride and Prejudice',
        author: 'Jane Austen',
        description: 'A classic novel of manners, Pride and Prejudice follows the turbulent relationship between Elizabeth Bennet and Fitzwilliam Darcy. Set in early 19th-century England, this beloved story explores themes of love, reputation, and class through wit and social commentary.',
        coverUrl: 'https://www.gutenberg.org/cache/epub/1342/pg1342.cover.medium.jpg',
        addedDate: DateTime.now(),
        status: 'in_progress', // Set to in_progress since we're adding progress
        rating: 4.5,
        tags: const ['Classic', 'Romance', 'Literature', 'Test Book'],
        pageCount: 432,
        publisher: 'Project Gutenberg',
        publishedDate: DateTime(1813, 1, 28),
        language: 'en',
        categories: const ['Fiction', 'Romance', 'Classic Literature'],
        filePath: epubPath,
        isbn: '9780141439518',
      );

      // Add the book to the library
      if (mounted) {
        context.read<LibraryBloc>().add(AddMediaItemEvent(testBook));
      }

      // Note: Progress will need to be added separately via the UI
      // since we need the UpdateProgressUseCase which is in MediaDetailsBloc

      setState(() {
        _isLoading = false;
        _statusMessage = '✅ Test book "Pride and Prejudice" added successfully!\n\n'
            '📚 Book Details:\n'
            '   • Title: ${testBook.title}\n'
            '   • Author: ${testBook.author}\n'
            '   • Pages: ${testBook.pageCount}\n'
            '   • Status: ${testBook.status}\n'
            '   • Rating: ${testBook.rating} ⭐\n\n'
            '📝 Next Step:\n'
            '   • Go to the book details\n'
            '   • Click "Set Reading Progress"\n'
            '   • Enter: Page 108 of 432 (25%)\n\n'
            '🎉 Then you can test all progress features!';
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = '❌ Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.surfaceColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.pureWhite),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Debug Test Data',
          style: TextStyle(
            color: AppTheme.pureWhite,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.accentBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.accentBlue.withOpacity(0.3),
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.bug_report,
                          color: AppTheme.accentBlue,
                          size: 24,
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Test Data Generator',
                          style: TextStyle(
                            color: AppTheme.pureWhite,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Add test books to the database for testing progress tracking features.',
                      style: TextStyle(
                        color: AppTheme.lightGray,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Add Test Book Button
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _addTestBook,
                icon: const Icon(Icons.add_circle_outline),
                label: const Text('Add Test Book (No Progress)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentBlue,
                  foregroundColor: AppTheme.pureWhite,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Add Test Book with Progress Button
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _addTestBookWithProgress,
                icon: const Icon(Icons.auto_stories),
                label: const Text('Add Test Book (Ready for Progress)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.successColor,
                  foregroundColor: AppTheme.pureWhite,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Status Message
              if (_statusMessage.isNotEmpty)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.darkGray,
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_isLoading)
                            const Center(
                              child: CircularProgressIndicator(
                                color: AppTheme.accentBlue,
                              ),
                            )
                          else
                            Text(
                              _statusMessage,
                              style: const TextStyle(
                                color: AppTheme.lightGray,
                                fontSize: 14,
                                height: 1.5,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

