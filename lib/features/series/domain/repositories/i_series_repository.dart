import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/series.dart';

abstract class ISeriesRepository {
  Future<Either<Failure, Series>> createSeries(Series series);
  Future<Either<Failure, Series>> updateSeries(Series series);
  Future<Either<Failure, Unit>> deleteSeries(String id);
  Future<Either<Failure, Series>> getSeriesById(String id);
  Future<Either<Failure, List<Series>>> getAllSeries();
  Future<Either<Failure, Series>> addBookToSeries(String seriesId, String bookId);
  Future<Either<Failure, Series>> removeBookFromSeries(String seriesId, String bookId);
  Future<Either<Failure, List<Series>>> searchSeries(String query);
}

