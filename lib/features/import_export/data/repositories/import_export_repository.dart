import 'dart:convert';
import 'dart:io';
import 'package:csv/csv.dart';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../../../../core/error/failures.dart';
import '../../../library/data/datasources/local_data_source.dart';
import '../../../library/data/models/media_item_model.dart';
import '../../../library/domain/entities/book.dart';
import '../../domain/entities/import_result.dart';
import '../../domain/repositories/i_import_export_repository.dart';

@Injectable(as: IImportExportRepository)
class ImportExportRepository implements IImportExportRepository {
  final LocalDataSource localDataSource;

  ImportExportRepository(this.localDataSource);

  @override
  Future<Either<Failure, ImportResult>> importFromGoodreadsCsv(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return const Left(CacheFailure('File not found'));
      }

      final csvString = await file.readAsString();
      final List<List<dynamic>> csvData = const CsvToListConverter().convert(csvString);

      if (csvData.isEmpty) {
        return const Left(CacheFailure('CSV file is empty'));
      }

      // First row is headers
      final headers = csvData[0].map((e) => e.toString().toLowerCase()).toList();
      final rows = csvData.sublist(1);

      int successCount = 0;
      int failCount = 0;
      List<String> errors = [];

      for (int i = 0; i < rows.length; i++) {
        try {
          final row = rows[i];
          final book = _parseGoodreadsRow(headers, row);
          if (book != null) {
            await localDataSource.saveItem(book);
            successCount++;
          } else {
            failCount++;
            errors.add('Row ${i + 2}: Could not parse book data');
          }
        } catch (e) {
          failCount++;
          errors.add('Row ${i + 2}: ${e.toString()}');
        }
      }

      return Right(ImportResult(
        totalRecords: rows.length,
        successfulImports: successCount,
        failedImports: failCount,
        errors: errors,
      ));
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  MediaItemModel? _parseGoodreadsRow(List<String> headers, List<dynamic> row) {
    try {
      // Map headers to row values
      final Map<String, dynamic> data = {};
      for (int i = 0; i < headers.length && i < row.length; i++) {
        data[headers[i]] = row[i];
      }

      // Extract fields (Goodreads CSV format)
      final title = data['title']?.toString() ?? '';
      final author = data['author']?.toString() ?? data['author l-f']?.toString() ?? '';
      final isbn = data['isbn']?.toString() ?? data['isbn13']?.toString() ?? '';
      final publisher = data['publisher']?.toString() ?? '';
      final yearStr = data['year published']?.toString() ?? data['original publication year']?.toString() ?? '';
      final pagesStr = data['number of pages']?.toString() ?? '';
      final ratingStr = data['my rating']?.toString() ?? data['average rating']?.toString() ?? '';
      final dateReadStr = data['date read']?.toString() ?? '';
      final dateAddedStr = data['date added']?.toString() ?? '';
      // final review = data['my review']?.toString() ?? '';
      final shelf = data['exclusive shelf']?.toString() ?? data['bookshelves']?.toString() ?? '';

      if (title.isEmpty) {
        return null;
      }

      // Parse year
      int? year;
      if (yearStr.isNotEmpty) {
        year = int.tryParse(yearStr.replaceAll(RegExp(r'[^\d]'), ''));
      }

      // Parse pages
      int? pages;
      if (pagesStr.isNotEmpty) {
        pages = int.tryParse(pagesStr.replaceAll(RegExp(r'[^\d]'), ''));
      }

      // Parse rating
      double? rating;
      if (ratingStr.isNotEmpty && ratingStr != '0') {
        rating = double.tryParse(ratingStr);
      }

      // Determine status from shelf
      String status = 'todo';
      if (shelf.contains('currently-reading') || shelf.contains('reading')) {
        status = 'in_progress';
      } else if (shelf.contains('read') || dateReadStr.isNotEmpty) {
        status = 'done';
      }

      // Parse dates
      // DateTime? dateRead;
      // if (dateReadStr.isNotEmpty) {
      //   dateRead = _parseDate(dateReadStr);
      // }

      DateTime dateAdded = DateTime.now();
      if (dateAddedStr.isNotEmpty) {
        dateAdded = _parseDate(dateAddedStr) ?? DateTime.now();
      }

      return MediaItemModel.fromEntity(
        Book(
          id: DateTime.now().millisecondsSinceEpoch.toString() + row.hashCode.toString(),
          title: title,
          status: status,
          rating: rating,
          addedDate: dateAdded,
          author: author.isNotEmpty ? author : null,
          isbn: isbn.isNotEmpty ? isbn : null,
          publisher: publisher.isNotEmpty ? publisher : null,
          publishedDate: year != null ? DateTime(year) : null,
          pageCount: pages,
        ),
      );
    } catch (e) {
      return null;
    }
  }

  DateTime? _parseDate(String dateStr) {
    try {
      // Try common date formats
      final formats = [
        'yyyy/MM/dd',
        'yyyy-MM-dd',
        'MM/dd/yyyy',
        'dd/MM/yyyy',
        'MMM dd, yyyy',
        'MMMM dd, yyyy',
      ];

      for (final format in formats) {
        try {
          return DateFormat(format).parse(dateStr);
        } catch (_) {
          continue;
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<Either<Failure, String>> exportToCsv() async {
    try {
      final items = await localDataSource.getAllItems();
      final books = items.where((item) => item.type == 'book').toList();

      if (books.isEmpty) {
        return const Left(CacheFailure('No books to export'));
      }

      // Create CSV headers
      final List<List<dynamic>> csvData = [
        [
          'Title',
          'Author',
          'ISBN',
          'Publisher',
          'Year Published',
          'Number of Pages',
          'My Rating',
          'Date Read',
          'Date Added',
          'My Review',
          'Exclusive Shelf',
        ],
      ];

      // Add book data
      for (final book in books) {
        csvData.add([
          book.title,
          book.author ?? '',
          book.isbn ?? '',
          book.publisher ?? '',
          book.publishedDate != null ? book.publishedDate!.year.toString() : '',
          book.pageCount?.toString() ?? '',
          book.rating?.toString() ?? '',
          '', // Date read - not tracked in current model
          DateFormat('yyyy-MM-dd').format(book.addedDate),
          '', // Review - not tracked in current model
          book.status == 'done' ? 'read' : (book.status == 'in_progress' ? 'currently-reading' : 'to-read'),
        ]);
      }

      // Convert to CSV string
      final csvString = const ListToCsvConverter().convert(csvData);

      // Save to file
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final filePath = '${directory.path}/alltracker_export_$timestamp.csv';
      final file = File(filePath);
      await file.writeAsString(csvString);

      return Right(filePath);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> exportToJson() async {
    try {
      final items = await localDataSource.getAllItems();

      if (items.isEmpty) {
        return const Left(CacheFailure('No items to export'));
      }

      // Convert to JSON
      final jsonData = {
        'version': '1.0',
        'exportDate': DateTime.now().toIso8601String(),
        'itemCount': items.length,
        'items': items.map((item) => {
          'itemId': item.itemId,
          'title': item.title,
          'type': item.type,
          'status': item.status,
          'rating': item.rating,
          'coverUrl': item.coverUrl,
          'description': item.description,
          'addedDate': item.addedDate.toIso8601String(),
          'lastAccessedDate': item.lastAccessedDate?.toIso8601String(),
          'tags': item.tags,
          'author': item.author,
          'isbn': item.isbn,
          'publisher': item.publisher,
          'publishedDate': item.publishedDate?.toIso8601String(),
          'pageCount': item.pageCount,
          'language': item.language,
          'categories': item.categories,
          'filePath': item.filePath,
        }).toList(),
      };

      final jsonString = const JsonEncoder.withIndent('  ').convert(jsonData);

      // Save to file
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final filePath = '${directory.path}/alltracker_backup_$timestamp.json';
      final file = File(filePath);
      await file.writeAsString(jsonString);

      return Right(filePath);
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ImportResult>> importFromJson(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return const Left(CacheFailure('File not found'));
      }

      final jsonString = await file.readAsString();
      final jsonData = jsonDecode(jsonString) as Map<String, dynamic>;

      final items = jsonData['items'] as List<dynamic>;
      int successCount = 0;
      int failCount = 0;
      List<String> errors = [];

      for (int i = 0; i < items.length; i++) {
        try {
          final itemData = items[i] as Map<String, dynamic>;
          final item = MediaItemModel.fromEntity(
            Book(
              id: itemData['itemId'] as String,
              title: itemData['title'] as String,
              status: itemData['status'] as String,
              rating: itemData['rating'] as double?,
              coverUrl: itemData['coverUrl'] as String?,
              description: itemData['description'] as String?,
              addedDate: DateTime.parse(itemData['addedDate'] as String),
              lastAccessedDate: itemData['lastAccessedDate'] != null
                  ? DateTime.parse(itemData['lastAccessedDate'] as String)
                  : null,
              tags: (itemData['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
              author: itemData['author'] as String?,
              isbn: itemData['isbn'] as String?,
              publisher: itemData['publisher'] as String?,
              publishedDate: itemData['publishedDate'] != null
                  ? DateTime.parse(itemData['publishedDate'] as String)
                  : null,
              pageCount: itemData['pageCount'] as int?,
              language: itemData['language'] as String?,
              categories: (itemData['categories'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
              filePath: itemData['filePath'] as String?,
            ),
          );
          await localDataSource.saveItem(item);
          successCount++;
        } catch (e) {
          failCount++;
          errors.add('Item ${i + 1}: ${e.toString()}');
        }
      }

      return Right(ImportResult(
        totalRecords: items.length,
        successfulImports: successCount,
        failedImports: failCount,
        errors: errors,
      ));
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}

