import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/series.dart';
import '../repositories/i_series_repository.dart';

@injectable
class CreateSeriesUseCase {
  final ISeriesRepository repository;

  CreateSeriesUseCase(this.repository);

  Future<Either<Failure, Series>> call(Series series) {
    return repository.createSeries(series);
  }
}

