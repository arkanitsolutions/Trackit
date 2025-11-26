import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/entities/reading_progress.dart';
import '../../domain/repositories/i_media_repository.dart';
import '../datasources/local_data_source.dart';
import '../datasources/remote_data_source.dart';
import '../models/media_item_model.dart';
import '../models/reading_progress_model.dart';

@LazySingleton(as: IMediaRepository)
class MediaRepositoryImpl implements IMediaRepository {
  final LocalDataSource _localDataSource;
  final RemoteDataSource _remoteDataSource;

  MediaRepositoryImpl(
    this._localDataSource,
    this._remoteDataSource,
  );

  @override
  Future<Either<Failure, List<MediaItem>>> getAllItems() async {
    try {
      final models = await _localDataSource.getAllItems();
      final entities = models.map((m) => m.toEntity()).toList();
      return Right(entities);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to get all items: $e'));
    }
  }

  @override
  Future<Either<Failure, List<MediaItem>>> getItemsByType(String type) async {
    try {
      final models = await _localDataSource.getItemsByType(type);
      final entities = models.map((m) => m.toEntity()).toList();
      return Right(entities);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to get items by type: $e'));
    }
  }

  @override
  Future<Either<Failure, List<MediaItem>>> getItemsByStatus(String status) async {
    try {
      final models = await _localDataSource.getItemsByStatus(status);
      final entities = models.map((m) => m.toEntity()).toList();
      return Right(entities);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to get items by status: $e'));
    }
  }

  @override
  Future<Either<Failure, MediaItem>> getItemById(String id) async {
    try {
      final model = await _localDataSource.getItemById(id);
      if (model == null) {
        return const Left(NotFoundFailure('Media item not found'));
      }
      return Right(model.toEntity());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to get item by id: $e'));
    }
  }

  @override
  Future<Either<Failure, MediaItem>> addItem(MediaItem item) async {
    try {
      final model = MediaItemModel.fromEntity(item);
      await _localDataSource.saveItem(model);
      return Right(item);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to add item: $e'));
    }
  }

  @override
  Future<Either<Failure, MediaItem>> updateItem(MediaItem item) async {
    try {
      final model = MediaItemModel.fromEntity(item);
      await _localDataSource.saveItem(model);
      return Right(item);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to update item: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteItem(String id) async {
    try {
      await _localDataSource.deleteItem(id);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to delete item: $e'));
    }
  }

  @override
  Future<Either<Failure, MediaItem>> searchBookByISBN(String isbn) async {
    try {
      // Remote data source now returns Book entity directly (Open Library API)
      final book = await _remoteDataSource.searchBookByISBN(isbn);
      return Right(book);
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to search book by ISBN: $e'));
    }
  }

  @override
  Future<Either<Failure, List<MediaItem>>> searchBooksByTitle(String title) async {
    try {
      // Remote data source now returns Book entities directly (Open Library API)
      final books = await _remoteDataSource.searchBooksByTitle(title);
      return Right(books);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to search books by title: $e'));
    }
  }

  @override
  Future<Either<Failure, List<MediaItem>>> searchMoviesByTitle(String title) async {
    try {
      final dtos = await _remoteDataSource.searchMoviesByTitle(title);
      final entities = dtos.map((dto) => dto.toEntity()).toList();
      return Right(entities);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to search movies by title: $e'));
    }
  }

  @override
  Future<Either<Failure, MediaItem>> getMovieByTmdbId(String tmdbId) async {
    try {
      final dto = await _remoteDataSource.getMovieByTmdbId(tmdbId);
      final entity = dto.toEntity();
      return Right(entity);
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to get movie by TMDB ID: $e'));
    }
  }

  @override
  Future<Either<Failure, List<MediaItem>>> searchTvSeriesByTitle(String title) async {
    try {
      final dtos = await _remoteDataSource.searchTvSeriesByTitle(title);
      final entities = dtos.map((dto) => dto.toEntity()).toList();
      return Right(entities);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to search TV series by title: $e'));
    }
  }

  @override
  Future<Either<Failure, List<MediaItem>>> searchGamesByTitle(String title) async {
    try {
      // Remote data source now returns VideoGame entities directly (RAWG API)
      final games = await _remoteDataSource.searchGamesByTitle(title);
      return Right(games);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to search games by title: $e'));
    }
  }

  @override
  Future<Either<Failure, MediaItem>> getGameById(String gameId) async {
    try {
      // Remote data source now returns VideoGame entity directly (RAWG API)
      final game = await _remoteDataSource.getGameById(gameId);
      return Right(game);
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure('Failed to get game by ID: $e'));
    }
  }

  @override
  Future<Either<Failure, ReadingProgress>> updateProgress(
      ReadingProgress progress) async {
    try {
      final model = ReadingProgressModel.fromEntity(progress);
      await _localDataSource.saveProgress(model);
      return Right(progress);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to update progress: $e'));
    }
  }

  @override
  Future<Either<Failure, ReadingProgress?>> getProgress(String mediaId) async {
    try {
      final model = await _localDataSource.getProgress(mediaId);
      if (model == null) {
        return const Right(null);
      }
      return Right(model.toEntity());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    } catch (e) {
      return Left(CacheFailure('Failed to get progress: $e'));
    }
  }
}

