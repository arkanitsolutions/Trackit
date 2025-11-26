import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/media_item.dart';
import '../entities/reading_progress.dart';

abstract class IMediaRepository {
  /// Get all media items from local storage
  Future<Either<Failure, List<MediaItem>>> getAllItems();

  /// Get media items filtered by type
  Future<Either<Failure, List<MediaItem>>> getItemsByType(String type);

  /// Get media items filtered by status
  Future<Either<Failure, List<MediaItem>>> getItemsByStatus(String status);

  /// Get a single media item by ID
  Future<Either<Failure, MediaItem>> getItemById(String id);

  /// Add a new media item
  Future<Either<Failure, MediaItem>> addItem(MediaItem item);

  /// Update an existing media item
  Future<Either<Failure, MediaItem>> updateItem(MediaItem item);

  /// Delete a media item
  Future<Either<Failure, void>> deleteItem(String id);

  /// Search for books by ISBN
  Future<Either<Failure, MediaItem>> searchBookByISBN(String isbn);

  /// Search for books by title
  Future<Either<Failure, List<MediaItem>>> searchBooksByTitle(String title);

  /// Search for movies by title
  Future<Either<Failure, List<MediaItem>>> searchMoviesByTitle(String title);

  /// Get movie details by TMDB ID
  Future<Either<Failure, MediaItem>> getMovieByTmdbId(String tmdbId);

  /// Search for TV series by title
  Future<Either<Failure, List<MediaItem>>> searchTvSeriesByTitle(String title);

  /// Search for video games by title
  Future<Either<Failure, List<MediaItem>>> searchGamesByTitle(String title);

  /// Get video game details by RAWG ID
  Future<Either<Failure, MediaItem>> getGameById(String gameId);

  /// Update reading progress
  Future<Either<Failure, ReadingProgress>> updateProgress(ReadingProgress progress);

  /// Get reading progress for a media item
  Future<Either<Failure, ReadingProgress?>> getProgress(String mediaId);
}

