import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/import_result.dart';

abstract class IImportExportRepository {
  /// Import books from Goodreads CSV file
  Future<Either<Failure, ImportResult>> importFromGoodreadsCsv(String filePath);

  /// Export all books to CSV file
  Future<Either<Failure, String>> exportToCsv();

  /// Export all data to JSON file (backup)
  Future<Either<Failure, String>> exportToJson();

  /// Import all data from JSON file (restore)
  Future<Either<Failure, ImportResult>> importFromJson(String filePath);
}

