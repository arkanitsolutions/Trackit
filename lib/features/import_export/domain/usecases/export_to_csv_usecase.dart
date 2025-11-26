import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../repositories/i_import_export_repository.dart';

@injectable
class ExportToCsvUseCase {
  final IImportExportRepository repository;

  ExportToCsvUseCase(this.repository);

  Future<Either<Failure, String>> call() {
    return repository.exportToCsv();
  }
}

