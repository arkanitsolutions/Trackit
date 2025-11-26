import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../repositories/i_import_export_repository.dart';

@injectable
class ExportToJsonUseCase {
  final IImportExportRepository repository;

  ExportToJsonUseCase(this.repository);

  Future<Either<Failure, String>> call() {
    return repository.exportToJson();
  }
}

