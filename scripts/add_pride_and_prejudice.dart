import 'dart:io';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:uuid/uuid.dart';

// Import your models
import 'package:alltracker/features/library/data/models/media_item_model.dart';

void main() async {
  print('🚀 Starting to add Pride and Prejudice to the database...');
  
  try {
    // Initialize path provider
    final appDir = await getApplicationDocumentsDirectory();
    final isarPath = '${appDir.path}/alltracker.isar';
    
    print('📂 Opening Isar database at: $isarPath');
    
    // Open Isar database
    final isar = await Isar.open(
      [MediaItemModelSchema],
      directory: appDir.path,
      name: 'alltracker',
    );
    
    print('✅ Database opened successfully');
    
    // Copy EPUB from assets to app directory
    final epubFile = File('${appDir.path}/pride_and_prejudice.epub');
    
    if (!await epubFile.exists()) {
      print('📥 Copying EPUB file from assets...');
      final byteData = await rootBundle.load('assets/sample_books/pride_and_prejudice.epub');
      await epubFile.writeAsBytes(byteData.buffer.asUint8List());
      print('✅ EPUB file copied successfully');
    } else {
      print('✅ EPUB file already exists');
    }
    
    final epubPath = epubFile.path;
    final bookId = const Uuid().v4();
    
    // Create the book
    final book = MediaItemModel()
      ..itemId = bookId
      ..type = 'book'
      ..title = 'Pride and Prejudice'
      ..author = 'Jane Austen'
      ..description = 'A classic novel of manners, marriage, and morality in Georgian England. Follow Elizabeth Bennet as she navigates issues of morality, education, and marriage in the society of the landed gentry of early 19th-century England.'
      ..coverUrl = 'https://www.gutenberg.org/cache/epub/1342/pg1342.cover.medium.jpg'
      ..addedDate = DateTime.now()
      ..status = 'todo'
      ..rating = 4.5
      ..tags = ['Classic', 'Romance', 'Literature', 'Test Book']
      ..pageCount = 432
      ..publisher = 'Project Gutenberg'
      ..publishedDate = DateTime(1813, 1, 28)
      ..language = 'en'
      ..categories = ['Fiction', 'Romance', 'Classic Literature']
      ..filePath = epubPath
      ..isbn = '9780141439518';

    print('📚 Adding book to database...');

    // Write to database
    await isar.writeTxn(() async {
      await isar.mediaItemModels.put(book);
    });
    
    print('✅ Book added successfully!');
    print('');
    print('📖 Book Details:');
    print('   ID: $bookId');
    print('   Title: ${book.title}');
    print('   Author: ${book.author}');
    print('   Pages: ${book.pageCount}');
    print('   EPUB Path: ${book.filePath}');
    print('   Status: ${book.status}');
    print('');
    print('🎉 Done! You can now see "Pride and Prejudice" in your library.');
    print('   Tap on it to test the progress tracking features!');
    
    await isar.close();
    
  } catch (e, stackTrace) {
    print('❌ Error: $e');
    print('Stack trace: $stackTrace');
    exit(1);
  }
}

