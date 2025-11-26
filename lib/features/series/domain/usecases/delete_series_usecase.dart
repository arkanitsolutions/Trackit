import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../repositories/i_series_repository.dart';

@injectable
class DeleteSeriesUseCase {
  final ISeriesRepository repository;

  DeleteSeriesUseCase(this.repository);

  Future<Either<Failure, Unit>> call(String id) {
    return repository.deleteSeries(id);
  }
}

