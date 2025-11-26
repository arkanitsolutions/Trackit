import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/series.dart';
import '../repositories/i_series_repository.dart';

@injectable
class UpdateSeriesUseCase {
  final ISeriesRepository repository;

  UpdateSeriesUseCase(this.repository);

  Future<Either<Failure, Series>> call(Series series) {
    return repository.updateSeries(series);
  }
}

