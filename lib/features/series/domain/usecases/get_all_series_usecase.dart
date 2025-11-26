import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/series.dart';
import '../repositories/i_series_repository.dart';

@injectable
class GetAllSeriesUseCase {
  final ISeriesRepository repository;

  GetAllSeriesUseCase(this.repository);

  Future<Either<Failure, List<Series>>> call() {
    return repository.getAllSeries();
  }
}

