import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

@singleton
class SearchHistoryService {
  static const String _searchHistoryKey = 'search_history';
  static const int _maxHistoryItems = 10;

  final SharedPreferences _prefs;

  SearchHistoryService(this._prefs);

  /// Get search history
  Future<List<String>> getSearchHistory() async {
    final history = _prefs.getStringList(_searchHistoryKey) ?? [];
    return history;
  }

  /// Add search query to history
  Future<void> addSearchQuery(String query) async {
    if (query.trim().isEmpty) return;

    final history = await getSearchHistory();
    
    // Remove if already exists
    history.remove(query);
    
    // Add to beginning
    history.insert(0, query);
    
    // Keep only max items
    if (history.length > _maxHistoryItems) {
      history.removeRange(_maxHistoryItems, history.length);
    }
    
    await _prefs.setStringList(_searchHistoryKey, history);
  }

  /// Remove specific query from history
  Future<void> removeSearchQuery(String query) async {
    final history = await getSearchHistory();
    history.remove(query);
    await _prefs.setStringList(_searchHistoryKey, history);
  }

  /// Clear all search history
  Future<void> clearSearchHistory() async {
    await _prefs.remove(_searchHistoryKey);
  }
}

