import 'dart:async';
import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:uuid/uuid.dart';
import '../../library/domain/entities/reading_progress.dart';
import '../../library/domain/usecases/update_progress_usecase.dart';

class MyAudioHandler extends BaseAudioHandler with SeekHandler {
  final AudioPlayer _player = AudioPlayer();
  final UpdateProgressUseCase _updateProgressUseCase;
  String? _currentMediaId;
  Timer? _sleepTimer;
  Timer? _positionUpdateTimer;
  DateTime? _lastSaveTime;
  List<String> _filePaths = []; // For multi-file audiobooks
  int _currentChapterIndex = 0;

  MyAudioHandler(this._updateProgressUseCase) {
    _init();
  }

  void _init() {
    // Listen to player state changes
    _player.playbackEventStream.listen((event) {
      _broadcastState();
    });

    // Listen to position changes for progress tracking
    _player.positionStream.listen((position) {
      // Save progress periodically
      if (_currentMediaId != null && _player.duration != null) {
        final progress = position.inSeconds / _player.duration!.inSeconds;
        _saveProgress(position.inSeconds, progress);
      }
    });

    // Listen to player completion
    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed) {
        stop();
      }
    });

    // Start periodic position updates for smooth UI
    _startPositionUpdates();
  }

  void _startPositionUpdates() {
    _positionUpdateTimer?.cancel();
    // Update position every 200ms for smooth slider movement
    _positionUpdateTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (_player.playing) {
        _broadcastState();
      }
    });
  }

  void _stopPositionUpdates() {
    _positionUpdateTimer?.cancel();
    _positionUpdateTimer = null;
  }

  Future<void> _broadcastState() async {
    playbackState.add(playbackState.value.copyWith(
      controls: [
        MediaControl.skipToPrevious,
        if (_player.playing) MediaControl.pause else MediaControl.play,
        MediaControl.skipToNext,
        MediaControl.stop,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
      },
      androidCompactActionIndices: const [0, 1, 3],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      playing: _player.playing,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: 0,
    ));
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() async {
    await _player.pause();
    await _saveCurrentProgress();
  }

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() async {
    await _saveCurrentProgress();
    _stopPositionUpdates();
    await _player.stop();
    await super.stop();
  }

  Future<void> loadAudiobook(
    String mediaId,
    String audioUrl, {
    Duration? startPosition,
    List<String>? filePaths,
    int? chapterIndex,
  }) async {
    _currentMediaId = mediaId;
    _filePaths = filePaths ?? [];
    _currentChapterIndex = chapterIndex ?? 0;

    try {
      // If multi-file, load the current chapter
      final urlToLoad = _filePaths.isNotEmpty && _currentChapterIndex < _filePaths.length
          ? _filePaths[_currentChapterIndex]
          : audioUrl;

      // Load audio from file path or URL
      await _loadAudioSource(urlToLoad);

      if (startPosition != null) {
        await _player.seek(startPosition);
      }

      // Update media item
      mediaItem.add(MediaItem(
        id: mediaId,
        title: 'Audiobook',
        duration: _player.duration,
      ));

      _broadcastState();
    } catch (e) {
      debugPrint('Error loading audiobook: $e');
      rethrow; // Rethrow to let the UI handle the error
    }
  }

  /// Load audio source from file path or URL
  Future<void> _loadAudioSource(String source) async {
    if (source.isEmpty) {
      throw Exception('Audio source is empty');
    }

    // Check if it's a URL or file path
    if (source.startsWith('http://') || source.startsWith('https://')) {
      // It's a URL
      await _player.setUrl(source);
    } else {
      // It's a file path - use setFilePath for better compatibility on physical devices
      await _player.setFilePath(source);
    }
  }

  /// Load next chapter (for multi-file audiobooks)
  Future<void> nextChapter() async {
    if (_filePaths.isEmpty || _currentChapterIndex >= _filePaths.length - 1) {
      return;
    }

    _currentChapterIndex++;
    final nextFile = _filePaths[_currentChapterIndex];

    try {
      await _loadAudioSource(nextFile);
      await _player.play();
      _broadcastState();
      debugPrint('Loaded next chapter: $_currentChapterIndex');
    } catch (e) {
      debugPrint('Error loading next chapter: $e');
      rethrow;
    }
  }

  /// Load previous chapter (for multi-file audiobooks)
  Future<void> previousChapter() async {
    if (_filePaths.isEmpty || _currentChapterIndex <= 0) {
      return;
    }

    _currentChapterIndex--;
    final prevFile = _filePaths[_currentChapterIndex];

    try {
      await _loadAudioSource(prevFile);
      await _player.play();
      _broadcastState();
      debugPrint('Loaded previous chapter: $_currentChapterIndex');
    } catch (e) {
      debugPrint('Error loading previous chapter: $e');
      rethrow;
    }
  }

  /// Get current chapter info
  int get currentChapterIndex => _currentChapterIndex;
  int get totalChapters => _filePaths.isEmpty ? 1 : _filePaths.length;
  bool get hasMultipleChapters => _filePaths.length > 1;

  Future<void> _saveProgress(int positionSeconds, double progressPercentage) async {
    // Debounce: only save every 5 seconds
    final now = DateTime.now();
    if (_lastSaveTime != null && now.difference(_lastSaveTime!).inSeconds < 5) {
      return;
    }
    _lastSaveTime = now;
    await _saveCurrentProgress();
  }

  Future<void> _saveCurrentProgress() async {
    if (_currentMediaId == null || _player.duration == null) return;

    final position = _player.position;
    final duration = _player.duration!;
    final progress = position.inSeconds / duration.inSeconds;

    final readingProgress = ReadingProgress(
      id: const Uuid().v4(),
      mediaId: _currentMediaId!,
      position: position.inSeconds.toString(),
      progressPercentage: progress,
      lastUpdated: DateTime.now(),
    );

    await _updateProgressUseCase(readingProgress);
  }

  // Playback speed control
  @override
  Future<void> setSpeed(double speed) async {
    await _player.setSpeed(speed);
    _broadcastState();
  }

  double get currentSpeed => _player.speed;

  // Sleep timer
  void setSleepTimer(Duration duration) {
    _sleepTimer?.cancel();
    _sleepTimer = Timer(duration, () async {
      await pause();
      debugPrint('Sleep timer triggered - pausing playback');
    });
    debugPrint('Sleep timer set for ${duration.inMinutes} minutes');
  }

  void cancelSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTimer = null;
    debugPrint('Sleep timer cancelled');
  }

  bool get hasSleepTimer => _sleepTimer != null && _sleepTimer!.isActive;

  // Get current position and duration
  Duration get currentPosition => _player.position;
  Duration? get totalDuration => _player.duration;

  @override
  Future<void> onTaskRemoved() async {
    await _saveCurrentProgress();
    _sleepTimer?.cancel();
    _positionUpdateTimer?.cancel();
    await stop();
  }

  @override
  Future<void> customAction(String name, [Map<String, dynamic>? extras]) async {
    switch (name) {
      case 'setSpeed':
        final speed = extras?['speed'] as double? ?? 1.0;
        await setSpeed(speed);
        break;
      case 'setSleepTimer':
        final minutes = extras?['minutes'] as int? ?? 30;
        setSleepTimer(Duration(minutes: minutes));
        break;
      case 'cancelSleepTimer':
        cancelSleepTimer();
        break;
    }
  }
}

