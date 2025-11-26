import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import '../../features/player/data/audio_handler.dart';
import '../../features/library/domain/usecases/update_progress_usecase.dart';

/// Manages lazy initialization of the audio service
/// This prevents boot loop issues by only initializing when needed
@lazySingleton
class AudioServiceManager {
  final UpdateProgressUseCase _updateProgressUseCase;
  MyAudioHandler? _audioHandler;
  bool _isInitializing = false;
  bool _initializationFailed = false;
  String? _initializationError;

  AudioServiceManager(this._updateProgressUseCase);

  /// Check if audio service is initialized
  bool get isInitialized => _audioHandler != null;

  /// Check if initialization failed
  bool get hasFailed => _initializationFailed;

  /// Get initialization error message
  String? get errorMessage => _initializationError;

  /// Get the audio handler (initializes if needed)
  Future<MyAudioHandler?> getAudioHandler() async {
    if (_audioHandler != null) {
      return _audioHandler;
    }

    if (_initializationFailed) {
      return null;
    }

    if (_isInitializing) {
      // Wait for initialization to complete
      await Future.delayed(const Duration(milliseconds: 100));
      return getAudioHandler();
    }

    return await _initialize();
  }

  /// Initialize the audio service
  Future<MyAudioHandler?> _initialize() async {
    if (_isInitializing || _audioHandler != null) {
      return _audioHandler;
    }

    _isInitializing = true;

    try {
      // Initialize audio service
      _audioHandler = await AudioService.init(
        builder: () => MyAudioHandler(_updateProgressUseCase),
        config: const AudioServiceConfig(
          androidNotificationChannelId: 'com.alltracker.audio',
          androidNotificationChannelName: 'AllTracker Audio',
          androidNotificationOngoing: true,
          androidStopForegroundOnPause: true,
          androidNotificationIcon: 'mipmap/ic_launcher',
        ),
      );

      _initializationFailed = false;
      _initializationError = null;
      return _audioHandler;
    } catch (e, stackTrace) {
      debugPrint('Failed to initialize audio service: $e');
      debugPrint('Stack trace: $stackTrace');
      _initializationFailed = true;
      _initializationError = e.toString();
      return null;
    } finally {
      _isInitializing = false;
    }
  }

  /// Dispose the audio service
  Future<void> dispose() async {
    if (_audioHandler != null) {
      try {
        await _audioHandler!.stop();
      } catch (e) {
        debugPrint('Error stopping audio handler: $e');
      }
      _audioHandler = null;
    }
  }

  /// Reset initialization state (for retry)
  void reset() {
    _initializationFailed = false;
    _initializationError = null;
  }
}

