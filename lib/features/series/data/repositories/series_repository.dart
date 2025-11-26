import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:isar/isar.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/series.dart';
import '../../domain/repositories/i_series_repository.dart';
import '../models/series_model.dart';

@LazySingleton(as: ISeriesRepository)
class SeriesRepository implements ISeriesRepository {
  final Isar isar;

  SeriesRepository(this.isar);

  @override
  Future<Either<Failure, Series>> createSeries(Series series) async {
    try {
      final model = SeriesModel.fromEntity(series);
      await isar.writeTxn(() async {
        await isar.seriesModels.put(model);
      });
      return Right(model.toEntity());
    } catch (e) {
      return Left(CacheFailure('Failed to create series: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Series>> updateSeries(Series series) async {
    try {
      final existingModel = await isar.seriesModels
          .filter()
          .seriesIdEqualTo(series.id)
          .findFirst();

      if (existingModel == null) {
        return const Left(CacheFailure('Series not found'));
      }

      final updatedModel = SeriesModel.fromEntity(series)..id = existingModel.id;
      await isar.writeTxn(() async {
        await isar.seriesModels.put(updatedModel);
      });
      return Right(updatedModel.toEntity());
    } catch (e) {
      return Left(CacheFailure('Failed to update series: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteSeries(String id) async {
    try {
      final model = await isar.seriesModels
          .filter()
          .seriesIdEqualTo(id)
          .findFirst();

      if (model == null) {
        return const Left(CacheFailure('Series not found'));
      }

      await isar.writeTxn(() async {
        await isar.seriesModels.delete(model.id);
      });
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure('Failed to delete series: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Series>> getSeriesById(String id) async {
    try {
      final model = await isar.seriesModels
          .filter()
          .seriesIdEqualTo(id)
          .findFirst();

      if (model == null) {
        return const Left(NotFoundFailure('Series not found'));
      }

      return Right(model.toEntity());
    } catch (e) {
      return Left(CacheFailure('Failed to get series: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Series>>> getAllSeries() async {
    try {
      final models = await isar.seriesModels.where().sortByCreatedAtDesc().findAll();
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure('Failed to get all series: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Series>> addBookToSeries(String seriesId, String bookId) async {
    try {
      final model = await isar.seriesModels
          .filter()
          .seriesIdEqualTo(seriesId)
          .findFirst();

      if (model == null) {
        return const Left(NotFoundFailure('Series not found'));
      }

      if (!model.mediaItemIds.contains(bookId)) {
        model.mediaItemIds.add(bookId);
        model.updatedAt = DateTime.now();

        await isar.writeTxn(() async {
          await isar.seriesModels.put(model);
        });
      }

      return Right(model.toEntity());
    } catch (e) {
      return Left(CacheFailure('Failed to add book to series: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Series>> removeBookFromSeries(String seriesId, String bookId) async {
    try {
      final model = await isar.seriesModels
          .filter()
          .seriesIdEqualTo(seriesId)
          .findFirst();

      if (model == null) {
        return const Left(NotFoundFailure('Series not found'));
      }

      model.mediaItemIds.remove(bookId);
      model.updatedAt = DateTime.now();

      await isar.writeTxn(() async {
        await isar.seriesModels.put(model);
      });

      return Right(model.toEntity());
    } catch (e) {
      return Left(CacheFailure('Failed to remove book from series: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Series>>> searchSeries(String query) async {
    try {
      final lowerQuery = query.toLowerCase();
      final models = await isar.seriesModels.where().findAll();
      final filtered = models.where((m) =>
          m.name.toLowerCase().contains(lowerQuery) ||
          (m.author?.toLowerCase().contains(lowerQuery) ?? false) ||
          (m.description?.toLowerCase().contains(lowerQuery) ?? false)).toList();
      return Right(filtered.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure('Failed to search series: ${e.toString()}'));
    }
  }
}

