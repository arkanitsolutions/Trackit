import 'dart:io';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:alltracker/features/library/data/models/media_item_model.dart';
import 'package:alltracker/features/library/data/models/reading_progress_model.dart';

Future<void> main() async {
  print('🚀 Adding test book to database...\n');

  // Get the app directory
  final dir = await getApplicationDocumentsDirectory();
  final isar = await Isar.open(
    [MediaItemModelSchema, ReadingProgressModelSchema],
    directory: dir.path,
  );

  const uuid = Uuid();
  final bookId = uuid.v4();
  final progressId = uuid.v4();

  // Get the absolute path to the EPUB file
  final currentDir = Directory.current.path;
  final epubPath = '$currentDir/assets/sample_books/pride_and_prejudice.epub';

  // Verify the EPUB file exists
  final epubFile = File(epubPath);
  if (!await epubFile.exists()) {
    print('❌ Error: EPUB file not found at: $epubPath');
    print('Please ensure the file exists before running this script.');
    await isar.close();
    exit(1);
  }

  print('✅ Found EPUB file at: $epubPath');
  print('📖 File size: ${await epubFile.length()} bytes\n');

  // Create the test book
  final testBook = MediaItemModel()
    ..itemId = bookId
    ..type = 'book'
    ..title = 'Pride and Prejudice'
    ..author = 'Jane Austen'
    ..description = 'A classic novel of manners, Pride and Prejudice follows the turbulent relationship between Elizabeth Bennet and Fitzwilliam Darcy. Set in early 19th-century England, this beloved story explores themes of love, reputation, and class through wit and social commentary.'
    ..coverUrl = 'https://www.gutenberg.org/cache/epub/1342/pg1342.cover.medium.jpg'
    ..addedDate = DateTime.now()
    ..status = 'todo'
    ..rating = 0.0
    ..tags = ['Classic', 'Romance', 'Literature', 'Test Book']
    ..pageCount = 432 // Approximate page count for Pride and Prejudice
    ..publisher = 'Project Gutenberg'
    ..publishedDate = DateTime(1813, 1, 28)
    ..language = 'en'
    ..categories = ['Fiction', 'Romance', 'Classic Literature']
    ..filePath = epubPath
    ..isbn = '9780141439518';

  // Create initial reading progress (25% complete, page 108 of 432)
  final testProgress = ReadingProgressModel()
    ..progressId = progressId
    ..mediaId = bookId
    ..position = 'page 108'
    ..progressPercentage = 0.25
    ..lastUpdated = DateTime.now().subtract(const Duration(hours: 2));

  // Save to database
  await isar.writeTxn(() async {
    await isar.mediaItemModels.put(testBook);
    await isar.readingProgressModels.put(testProgress);
  });

  print('✅ Test book added successfully!\n');
  print('📚 Book Details:');
  print('   ID: $bookId');
  print('   Title: ${testBook.title}');
  print('   Author: ${testBook.author}');
  print('   Pages: ${testBook.pageCount}');
  print('   Status: ${testBook.status}');
  print('   EPUB Path: ${testBook.filePath}');
  print('\n📊 Initial Progress:');
  print('   Position: ${testProgress.position}');
  print('   Percentage: ${(testProgress.progressPercentage * 100).toStringAsFixed(1)}%');
  print('   Last Updated: ${testProgress.lastUpdated}');
  print('\n🎉 You can now test the progress tracking features in the app!');
  print('   1. Open the app and navigate to the Library');
  print('   2. Find "Pride and Prejudice" in your book list');
  print('   3. Click on it to view details and see the progress section');
  print('   4. Click "Set Reading Progress" to update progress');
  print('   5. Click "Read Book" to open the EPUB reader');

  await isar.close();
}

