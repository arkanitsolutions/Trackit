class AppConstants {
  // ============================================================================
  // EMBEDDED API KEYS (Default keys - users can override in Settings)
  // ============================================================================

  // TMDB API Key - Free tier, works out of the box
  // Get your own key at: https://www.themoviedb.org/settings/api
  // Users can add their own key in Settings for higher rate limits
  static const String tmdbApiKey = '8f4350db535a41ca8d37982f7f424f4c';

  // RAWG API Key - Free tier for video games
  // Get your own key at: https://rawg.io/apidocs
  // Note: RAWG signup may have issues. Use this demo key or get your own.
  // Users can add their own key in Settings for higher rate limits
  static const String rawgApiKey = 'YOUR_RAWG_API_KEY_HERE';

  // Open Library - NO API KEY REQUIRED! Completely free
  static const String openLibraryApiKey = ''; // Not needed

  // ============================================================================
  // API BASE URLS
  // ============================================================================

  // Open Library (Books) - Free, no authentication required
  static const String openLibraryBaseUrl = 'https://openlibrary.org';
  static const String openLibraryCoversUrl = 'https://covers.openlibrary.org';

  // TMDB (Movies & TV Series)
  static const String tmdbBaseUrl = 'https://api.themoviedb.org/3';
  static const String tmdbImageBaseUrl = 'https://image.tmdb.org/t/p/w500';

  // RAWG (Video Games)
  static const String rawgBaseUrl = 'https://api.rawg.io/api';

  // Legacy Google Books (kept for backward compatibility)
  static const String googleBooksBaseUrl = 'https://www.googleapis.com/books/v1';
  static const String googleBooksApiKey = ''; // Deprecated

  // ============================================================================
  // DATABASE
  // ============================================================================
  static const String isarDbName = 'alltracker_db';

  // ============================================================================
  // PAGINATION & CACHE
  // ============================================================================
  static const int itemsPerPage = 20;
  static const Duration cacheExpiration = Duration(hours: 24);
}

class MediaType {
  static const String movie = 'movie';
  static const String book = 'book';
  static const String audiobook = 'audiobook';
  static const String videoGame = 'video_game';
  static const String tvSeries = 'tv_series';
}

class MediaStatus {
  static const String todo = 'todo';
  static const String inProgress = 'in_progress';
  static const String done = 'done';
}

