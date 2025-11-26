import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/series.dart';
import '../repositories/i_series_repository.dart';

@injectable
class AddBookToSeriesUseCase {
  final ISeriesRepository repository;

  AddBookToSeriesUseCase(this.repository);

  Future<Either<Failure, Series>> call(String seriesId, String bookId) {
    return repository.addBookToSeries(seriesId, bookId);
  }
}

