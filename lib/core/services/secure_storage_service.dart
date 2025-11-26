import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';

/// Service for securely storing sensitive data like API keys
@lazySingleton
class SecureStorageService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  // API Keys
  static const String _tmdbApiKeyKey = 'tmdb_api_key';
  static const String _googleBooksApiKeyKey = 'google_books_api_key';
  static const String _rawgApiKeyKey = 'rawg_api_key';

  /// Get TMDB API Key
  Future<String?> getTmdbApiKey() async {
    try {
      return await _storage.read(key: _tmdbApiKeyKey);
    } catch (e) {
      debugPrint('Error reading TMDB API key: $e');
      return null;
    }
  }

  /// Set TMDB API Key
  Future<void> setTmdbApiKey(String apiKey) async {
    try {
      await _storage.write(key: _tmdbApiKeyKey, value: apiKey);
    } catch (e) {
      debugPrint('Error writing TMDB API key: $e');
      rethrow;
    }
  }

  /// Get Google Books API Key
  Future<String?> getGoogleBooksApiKey() async {
    try {
      return await _storage.read(key: _googleBooksApiKeyKey);
    } catch (e) {
      debugPrint('Error reading Google Books API key: $e');
      return null;
    }
  }

  /// Set Google Books API Key
  Future<void> setGoogleBooksApiKey(String apiKey) async {
    try {
      await _storage.write(key: _googleBooksApiKeyKey, value: apiKey);
    } catch (e) {
      debugPrint('Error writing Google Books API key: $e');
      rethrow;
    }
  }

  /// Delete TMDB API Key
  Future<void> deleteTmdbApiKey() async {
    try {
      await _storage.delete(key: _tmdbApiKeyKey);
    } catch (e) {
      debugPrint('Error deleting TMDB API key: $e');
    }
  }

  /// Delete Google Books API Key
  Future<void> deleteGoogleBooksApiKey() async {
    try {
      await _storage.delete(key: _googleBooksApiKeyKey);
    } catch (e) {
      debugPrint('Error deleting Google Books API key: $e');
    }
  }

  /// Get RAWG API Key
  Future<String?> getRawgApiKey() async {
    try {
      return await _storage.read(key: _rawgApiKeyKey);
    } catch (e) {
      debugPrint('Error reading RAWG API key: $e');
      return null;
    }
  }

  /// Set RAWG API Key
  Future<void> setRawgApiKey(String apiKey) async {
    try {
      await _storage.write(key: _rawgApiKeyKey, value: apiKey);
    } catch (e) {
      debugPrint('Error writing RAWG API key: $e');
      rethrow;
    }
  }

  /// Delete RAWG API Key
  Future<void> deleteRawgApiKey() async {
    try {
      await _storage.delete(key: _rawgApiKeyKey);
    } catch (e) {
      debugPrint('Error deleting RAWG API key: $e');
    }
  }

  /// Clear all stored data
  Future<void> clearAll() async {
    try {
      await _storage.deleteAll();
    } catch (e) {
      debugPrint('Error clearing secure storage: $e');
    }
  }
}

