import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/media_item.dart';
import '../repositories/i_media_repository.dart';

@injectable
class SearchMediaUseCase {
  final IMediaRepository _repository;

  SearchMediaUseCase(this._repository);

  /// Search for books by ISBN
  Future<Either<Failure, MediaItem>> searchBookByISBN(String isbn) async {
    return await _repository.searchBookByISBN(isbn);
  }

  /// Search for books by title
  Future<Either<Failure, List<MediaItem>>> searchBooksByTitle(String title) async {
    return await _repository.searchBooksByTitle(title);
  }

  /// Search for movies by title
  Future<Either<Failure, List<MediaItem>>> searchMoviesByTitle(String title) async {
    return await _repository.searchMoviesByTitle(title);
  }

  /// Search for TV series by title
  Future<Either<Failure, List<MediaItem>>> searchTvSeriesByTitle(String title) async {
    return await _repository.searchTvSeriesByTitle(title);
  }

  /// Search for video games by title
  Future<Either<Failure, List<MediaItem>>> searchGamesByTitle(String title) async {
    return await _repository.searchGamesByTitle(title);
  }
}

