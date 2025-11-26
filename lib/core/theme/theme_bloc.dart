import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../services/preferences_service.dart';
import 'theme_event.dart';
import 'theme_state.dart';

@singleton
class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  final PreferencesService _preferencesService;

  ThemeBloc(this._preferencesService) : super(ThemeState.initial()) {
    on<LoadTheme>(_onLoadTheme);
    on<ToggleDarkMode>(_onToggleDarkMode);
    on<ToggleSystemTheme>(_onToggleSystemTheme);
    on<ChangeAccentColor>(_onChangeAccentColor);
    on<ToggleCompactView>(_onToggleCompactView);
    on<ToggleShowCoverImages>(_onToggleShowCoverImages);
    on<ToggleAnimations>(_onToggleAnimations);
  }

  Future<void> _onLoadTheme(LoadTheme event, Emitter<ThemeState> emit) async {
    try {
      final settings = await _preferencesService.getThemeSettings();
      
      emit(state.copyWith(
        isDarkMode: settings['darkMode'] ?? true,
        useSystemTheme: settings['useSystemTheme'] ?? false,
        accentColorKey: settings['accentColor'] ?? 'blue',
        compactView: settings['compactView'] ?? false,
        showCoverImages: settings['showCoverImages'] ?? true,
        animationsEnabled: settings['animationsEnabled'] ?? true,
      ));
    } catch (e) {
      // If loading fails, keep the initial state
      print('Error loading theme: $e');
    }
  }

  Future<void> _onToggleDarkMode(
    ToggleDarkMode event,
    Emitter<ThemeState> emit,
  ) async {
    emit(state.copyWith(isDarkMode: event.isDark));
    await _preferencesService.setThemeSettings({
      'darkMode': event.isDark,
      'useSystemTheme': state.useSystemTheme,
      'accentColor': state.accentColorKey,
      'compactView': state.compactView,
      'showCoverImages': state.showCoverImages,
      'animationsEnabled': state.animationsEnabled,
    });
  }

  Future<void> _onToggleSystemTheme(
    ToggleSystemTheme event,
    Emitter<ThemeState> emit,
  ) async {
    emit(state.copyWith(useSystemTheme: event.useSystem));
    await _preferencesService.setThemeSettings({
      'darkMode': state.isDarkMode,
      'useSystemTheme': event.useSystem,
      'accentColor': state.accentColorKey,
      'compactView': state.compactView,
      'showCoverImages': state.showCoverImages,
      'animationsEnabled': state.animationsEnabled,
    });
  }

  Future<void> _onChangeAccentColor(
    ChangeAccentColor event,
    Emitter<ThemeState> emit,
  ) async {
    emit(state.copyWith(accentColorKey: event.colorKey));
    await _preferencesService.setThemeSettings({
      'darkMode': state.isDarkMode,
      'useSystemTheme': state.useSystemTheme,
      'accentColor': event.colorKey,
      'compactView': state.compactView,
      'showCoverImages': state.showCoverImages,
      'animationsEnabled': state.animationsEnabled,
    });
  }

  Future<void> _onToggleCompactView(
    ToggleCompactView event,
    Emitter<ThemeState> emit,
  ) async {
    emit(state.copyWith(compactView: event.isCompact));
    await _preferencesService.setThemeSettings({
      'darkMode': state.isDarkMode,
      'useSystemTheme': state.useSystemTheme,
      'accentColor': state.accentColorKey,
      'compactView': event.isCompact,
      'showCoverImages': state.showCoverImages,
      'animationsEnabled': state.animationsEnabled,
    });
  }

  Future<void> _onToggleShowCoverImages(
    ToggleShowCoverImages event,
    Emitter<ThemeState> emit,
  ) async {
    emit(state.copyWith(showCoverImages: event.showCovers));
    await _preferencesService.setThemeSettings({
      'darkMode': state.isDarkMode,
      'useSystemTheme': state.useSystemTheme,
      'accentColor': state.accentColorKey,
      'compactView': state.compactView,
      'showCoverImages': event.showCovers,
      'animationsEnabled': state.animationsEnabled,
    });
  }

  Future<void> _onToggleAnimations(
    ToggleAnimations event,
    Emitter<ThemeState> emit,
  ) async {
    emit(state.copyWith(animationsEnabled: event.enabled));
    await _preferencesService.setThemeSettings({
      'darkMode': state.isDarkMode,
      'useSystemTheme': state.useSystemTheme,
      'accentColor': state.accentColorKey,
      'compactView': state.compactView,
      'showCoverImages': state.showCoverImages,
      'animationsEnabled': event.enabled,
    });
  }
}

