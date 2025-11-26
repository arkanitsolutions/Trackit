import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/utils/constants.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../models/google_books_dto.dart';
import '../models/tmdb_movie_dto.dart';
import '../models/open_library_dto.dart';
import '../models/rawg_game_dto.dart';
import '../../domain/entities/book.dart';
import '../../domain/entities/video_game.dart';

abstract class RemoteDataSource {
  // Books - Open Library (Free, no API key required)
  Future<List<Book>> searchBooksByTitle(String title);
  Future<Book> searchBookByISBN(String isbn);
  Future<OpenLibraryWork> getWorkDetails(String workId);

  // Movies & TV - TMDB (Free API key embedded)
  Future<List<TmdbMovieDto>> searchMoviesByTitle(String title);
  Future<TmdbMovieDetailsDto> getMovieByTmdbId(String tmdbId);
  Future<List<TmdbMovieDto>> searchTvSeriesByTitle(String title);

  // Video Games - RAWG (Free API key embedded)
  Future<List<VideoGame>> searchGamesByTitle(String title);
  Future<VideoGame> getGameById(String gameId);

  // Legacy Google Books (kept for backward compatibility)
  @Deprecated('Use searchBookByISBN() instead - now uses Open Library API')
  Future<GoogleBookItem> searchBookByISBNLegacy(String isbn);
  @Deprecated('Use searchBooksByTitle() instead - now uses Open Library API')
  Future<List<GoogleBookItem>> searchBooksByTitleLegacy(String title);
}

@LazySingleton(as: RemoteDataSource)
class RemoteDataSourceImpl implements RemoteDataSource {
  final Dio _dio;
  final SecureStorageService _secureStorage;

  RemoteDataSourceImpl(this._dio, this._secureStorage);

  // ============================================================================
  // BOOKS - Open Library API (FREE, NO API KEY REQUIRED)
  // ============================================================================

  @override
  Future<List<Book>> searchBooksByTitle(String title) async {
    try {
      final response = await _dio.get(
        '${AppConstants.openLibraryBaseUrl}/search.json',
        queryParameters: {
          'q': title,
          'limit': 20,
          'fields': 'key,title,author_name,author_key,first_publish_year,isbn,cover_i,publisher,language,number_of_pages_median,subject,edition_count',
        },
      );

      final searchResponse = OpenLibrarySearchResponse.fromJson(response.data);
      final docs = searchResponse.docs ?? [];

      return docs.map((doc) => doc.toEntity()).toList();
    } on DioException catch (e) {
      throw NetworkException('Failed to search books: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to search books: $e');
    }
  }

  @override
  Future<Book> searchBookByISBN(String isbn) async {
    try {
      // Clean ISBN (remove hyphens and spaces)
      final cleanIsbn = isbn.replaceAll(RegExp(r'[-\s]'), '');

      final response = await _dio.get(
        '${AppConstants.openLibraryBaseUrl}/isbn/$cleanIsbn.json',
      );

      final edition = OpenLibraryEdition.fromJson(response.data);

      // Get work details if available for better description
      if (edition.works != null && edition.works!.isNotEmpty) {
        final workKey = edition.works!.first.key;
        if (workKey != null) {
          try {
            final work = await getWorkDetails(workKey);
            // Merge edition and work data
            final book = edition.toEntity();
            return book.copyWith(
              description: work.descriptionText,
            );
          } catch (e) {
            // If work fetch fails, just return edition data
            return edition.toEntity();
          }
        }
      }

      return edition.toEntity();
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw NotFoundException('Book not found with ISBN: $isbn');
      }
      throw NetworkException('Failed to search book by ISBN: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to search book by ISBN: $e');
    }
  }

  @override
  Future<OpenLibraryWork> getWorkDetails(String workId) async {
    try {
      // workId can be like "/works/OL45804W" or just "OL45804W"
      final cleanWorkId = workId.startsWith('/works/')
          ? workId.substring(7)
          : workId;

      final response = await _dio.get(
        '${AppConstants.openLibraryBaseUrl}/works/$cleanWorkId.json',
      );

      return OpenLibraryWork.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw NotFoundException('Work not found: $workId');
      }
      throw NetworkException('Failed to get work details: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to get work details: $e');
    }
  }

  // ============================================================================
  // LEGACY GOOGLE BOOKS (Deprecated, kept for backward compatibility)
  // ============================================================================

  @override
  @Deprecated('Use searchBookByISBN() instead - now uses Open Library API')
  Future<GoogleBookItem> searchBookByISBNLegacy(String isbn) async {
    try {
      final apiKey = await _secureStorage.getGoogleBooksApiKey() ??
                     (AppConstants.googleBooksApiKey.isNotEmpty ? AppConstants.googleBooksApiKey : null);

      final response = await _dio.get(
        '${AppConstants.googleBooksBaseUrl}/volumes',
        queryParameters: {
          'q': 'isbn:$isbn',
          if (apiKey != null && apiKey.isNotEmpty)
            'key': apiKey,
        },
      );

      final booksResponse = GoogleBooksResponse.fromJson(response.data);
      if (booksResponse.items == null || booksResponse.items!.isEmpty) {
        throw NotFoundException('Book not found with ISBN: $isbn');
      }

      return booksResponse.items!.first;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw NotFoundException('Book not found with ISBN: $isbn');
      }
      throw NetworkException('Failed to search book: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to search book: $e');
    }
  }

  @override
  @Deprecated('Use searchBooksByTitle() instead - now uses Open Library API')
  Future<List<GoogleBookItem>> searchBooksByTitleLegacy(String title) async {
    try {
      final apiKey = await _secureStorage.getGoogleBooksApiKey() ??
                     (AppConstants.googleBooksApiKey.isNotEmpty ? AppConstants.googleBooksApiKey : null);

      final response = await _dio.get(
        '${AppConstants.googleBooksBaseUrl}/volumes',
        queryParameters: {
          'q': title,
          'maxResults': 20,
          if (apiKey != null && apiKey.isNotEmpty)
            'key': apiKey,
        },
      );

      final booksResponse = GoogleBooksResponse.fromJson(response.data);
      return booksResponse.items ?? [];
    } on DioException catch (e) {
      throw NetworkException('Failed to search books: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to search books: $e');
    }
  }

  // ============================================================================
  // MOVIES & TV SERIES - TMDB API (Free API key embedded)
  // ============================================================================

  /// Get TMDB API key (user's custom key or embedded default)
  Future<String> _getTmdbApiKey() async {
    final userKey = await _secureStorage.getTmdbApiKey();
    if (userKey != null && userKey.isNotEmpty) {
      return userKey;
    }

    // Use embedded default key
    if (AppConstants.tmdbApiKey.isNotEmpty) {
      return AppConstants.tmdbApiKey;
    }

    throw ServerException(
      'TMDB API key not configured. The app should have an embedded key. '
      'You can also add your own key in Settings > API Keys for higher rate limits.'
    );
  }

  @override
  Future<List<TmdbMovieDto>> searchMoviesByTitle(String title) async {
    try {
      final apiKey = await _getTmdbApiKey();

      final response = await _dio.get(
        '${AppConstants.tmdbBaseUrl}/search/movie',
        queryParameters: {
          'api_key': apiKey,
          'query': title,
        },
      );

      final moviesResponse = TmdbMovieSearchResponse.fromJson(response.data);
      return moviesResponse.results ?? [];
    } on DioException catch (e) {
      throw NetworkException('Failed to search movies: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to search movies: $e');
    }
  }

  @override
  Future<TmdbMovieDetailsDto> getMovieByTmdbId(String tmdbId) async {
    try {
      final apiKey = await _getTmdbApiKey();

      final response = await _dio.get(
        '${AppConstants.tmdbBaseUrl}/movie/$tmdbId',
        queryParameters: {
          'api_key': apiKey,
          'append_to_response': 'credits',
        },
      );

      return TmdbMovieDetailsDto.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw NotFoundException('Movie not found with ID: $tmdbId');
      }
      throw NetworkException('Failed to get movie details: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to get movie details: $e');
    }
  }

  @override
  Future<List<TmdbMovieDto>> searchTvSeriesByTitle(String title) async {
    try {
      final apiKey = await _getTmdbApiKey();

      final response = await _dio.get(
        '${AppConstants.tmdbBaseUrl}/search/tv',
        queryParameters: {
          'api_key': apiKey,
          'query': title,
        },
      );

      final tvResponse = TmdbMovieSearchResponse.fromJson(response.data);
      return tvResponse.results ?? [];
    } on DioException catch (e) {
      throw NetworkException('Failed to search TV series: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to search TV series: $e');
    }
  }

  // ============================================================================
  // VIDEO GAMES - RAWG API (Free API key embedded)
  // ============================================================================

  /// Get RAWG API key (user's custom key or embedded default)
  Future<String> _getRawgApiKey() async {
    final userKey = await _secureStorage.getRawgApiKey();
    if (userKey != null && userKey.isNotEmpty) {
      return userKey;
    }

    // Use embedded default key
    if (AppConstants.rawgApiKey.isNotEmpty) {
      return AppConstants.rawgApiKey;
    }

    throw ServerException(
      'RAWG API key not configured. The app should have an embedded key. '
      'You can also add your own key in Settings > API Keys for higher rate limits.'
    );
  }

  @override
  Future<List<VideoGame>> searchGamesByTitle(String title) async {
    try {
      final apiKey = await _getRawgApiKey();

      final response = await _dio.get(
        '${AppConstants.rawgBaseUrl}/games',
        queryParameters: {
          'key': apiKey,
          'search': title,
          'page_size': 20,
        },
      );

      final gamesResponse = RawgGamesSearchResponse.fromJson(response.data);
      final games = gamesResponse.results ?? [];

      return games.map((game) => game.toEntity()).toList();
    } on DioException catch (e) {
      throw NetworkException('Failed to search games: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to search games: $e');
    }
  }

  @override
  Future<VideoGame> getGameById(String gameId) async {
    try {
      final apiKey = await _getRawgApiKey();

      final response = await _dio.get(
        '${AppConstants.rawgBaseUrl}/games/$gameId',
        queryParameters: {
          'key': apiKey,
        },
      );

      final gameDetails = RawgGameDetailsDto.fromJson(response.data);
      return gameDetails.toEntity();
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw NotFoundException('Game not found with ID: $gameId');
      }
      throw NetworkException('Failed to get game details: ${e.message}');
    } catch (e) {
      throw ServerException('Failed to get game details: $e');
    }
  }
}

@module
abstract class NetworkModule {
  @lazySingleton
  Dio get dio {
    final dio = Dio();
    dio.options.connectTimeout = const Duration(seconds: 30);
    dio.options.receiveTimeout = const Duration(seconds: 30);
    return dio;
  }
}

