import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/import_result.dart';
import '../repositories/i_import_export_repository.dart';

@injectable
class ImportGoodreadsCsvUseCase {
  final IImportExportRepository repository;

  ImportGoodreadsCsvUseCase(this.repository);

  Future<Either<Failure, ImportResult>> call(String filePath) {
    return repository.importFromGoodreadsCsv(filePath);
  }
}

