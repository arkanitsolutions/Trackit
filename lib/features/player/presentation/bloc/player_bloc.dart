import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/services/i_haptic_service.dart';
import '../../../../core/services/audio_service_manager.dart';
import '../../../library/domain/entities/audiobook.dart';
import '../../../library/domain/usecases/get_media_details_usecase.dart';
import 'player_event.dart';
import 'player_state.dart';

@injectable
class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  final IHapticService _hapticService;
  final AudioServiceManager _audioServiceManager;
  final GetMediaDetailsUseCase _getMediaDetailsUseCase;
  StreamSubscription? _playbackSubscription;

  PlayerBloc(
    this._hapticService,
    this._audioServiceManager,
    this._getMediaDetailsUseCase,
  ) : super(const PlayerState()) {
    on<InitializePlayerEvent>(_onInitializePlayer);
    on<PlayEvent>(_onPlay);
    on<PauseEvent>(_onPause);
    on<SeekEvent>(_onSeek);
    on<StopEvent>(_onStop);
    on<UpdatePlaybackStateEvent>(_onUpdatePlaybackState);
    on<SetSpeedEvent>(_onSetSpeed);
    on<SetSleepTimerEvent>(_onSetSleepTimer);
    on<CancelSleepTimerEvent>(_onCancelSleepTimer);
    on<NextChapterEvent>(_onNextChapter);
    on<PreviousChapterEvent>(_onPreviousChapter);
  }

  Future<void> _onInitializePlayer(
    InitializePlayerEvent event,
    Emitter<PlayerState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, audiobookId: event.audiobookId));

    try {
      // Get the audio handler (lazy initialization)
      final audioHandler = await _audioServiceManager.getAudioHandler();

      if (audioHandler == null) {
        emit(state.copyWith(
          isLoading: false,
          error: 'Failed to initialize audio service: ${_audioServiceManager.errorMessage ?? "Unknown error"}',
        ));
        return;
      }

      // Get media details
      final result = await _getMediaDetailsUseCase(event.audiobookId);

      await result.fold(
        (failure) async {
          emit(state.copyWith(
            isLoading: false,
            error: 'Failed to load audiobook: ${failure.message}',
          ));
        },
        (media) async {
          // Check if media is an audiobook
          if (media is! AudioBook) {
            emit(state.copyWith(
              isLoading: false,
              error: 'Media item is not an audiobook',
            ));
            return;
          }

          final audiobook = media;

          // Load the audiobook (single or multi-file)
          final hasFile = (audiobook.filePath != null && audiobook.filePath!.isNotEmpty) ||
              audiobook.filePaths.isNotEmpty;

          if (hasFile) {
            final audioUrl = audiobook.currentFilePath ?? audiobook.filePath ?? '';

            await audioHandler.loadAudiobook(
              audiobook.id,
              audioUrl,
              startPosition: event.startPosition,
              filePaths: audiobook.filePaths.isNotEmpty ? audiobook.filePaths : null,
              chapterIndex: audiobook.currentChapterIndex,
            );

            // Subscribe to playback state
            _playbackSubscription?.cancel();
            _playbackSubscription = audioHandler.playbackState.listen((playbackState) {
              add(UpdatePlaybackStateEvent(
                isPlaying: playbackState.playing,
                position: playbackState.updatePosition,
                duration: audioHandler.mediaItem.value?.duration,
              ));
            });

            emit(state.copyWith(
              isLoading: false,
              audiobookId: event.audiobookId,
              error: null,
              currentChapterIndex: audioHandler.currentChapterIndex,
              totalChapters: audioHandler.totalChapters,
            ));
          } else {
            emit(state.copyWith(
              isLoading: false,
              error: 'No audio file available for this audiobook',
            ));
          }
        },
      );
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: 'Error initializing player: $e',
      ));
    }
  }

  Future<void> _onPlay(
    PlayEvent event,
    Emitter<PlayerState> emit,
  ) async {
    await _hapticService.light();

    try {
      final audioHandler = await _audioServiceManager.getAudioHandler();
      if (audioHandler != null) {
        await audioHandler.play();
      }
    } catch (e) {
      emit(state.copyWith(error: 'Error playing audio: $e'));
    }
  }

  Future<void> _onPause(
    PauseEvent event,
    Emitter<PlayerState> emit,
  ) async {
    await _hapticService.light();

    try {
      final audioHandler = await _audioServiceManager.getAudioHandler();
      if (audioHandler != null) {
        await audioHandler.pause();
      }
    } catch (e) {
      emit(state.copyWith(error: 'Error pausing audio: $e'));
    }
  }

  Future<void> _onSeek(
    SeekEvent event,
    Emitter<PlayerState> emit,
  ) async {
    await _hapticService.selection();

    try {
      final audioHandler = await _audioServiceManager.getAudioHandler();
      if (audioHandler != null) {
        await audioHandler.seek(event.position);
      }
    } catch (e) {
      emit(state.copyWith(error: 'Error seeking: $e'));
    }
  }

  Future<void> _onStop(
    StopEvent event,
    Emitter<PlayerState> emit,
  ) async {
    try {
      final audioHandler = await _audioServiceManager.getAudioHandler();
      if (audioHandler != null) {
        await audioHandler.stop();
      }
      _playbackSubscription?.cancel();
      emit(const PlayerState());
    } catch (e) {
      emit(state.copyWith(error: 'Error stopping audio: $e'));
    }
  }

  void _onUpdatePlaybackState(
    UpdatePlaybackStateEvent event,
    Emitter<PlayerState> emit,
  ) {
    emit(state.copyWith(
      isPlaying: event.isPlaying,
      position: event.position,
      duration: event.duration,
    ));
  }

  Future<void> _onSetSpeed(
    SetSpeedEvent event,
    Emitter<PlayerState> emit,
  ) async {
    await _hapticService.selection();

    try {
      final audioHandler = await _audioServiceManager.getAudioHandler();
      if (audioHandler != null) {
        await audioHandler.setSpeed(event.speed);
        emit(state.copyWith(playbackSpeed: event.speed));
      }
    } catch (e) {
      emit(state.copyWith(error: 'Error setting playback speed: $e'));
    }
  }

  Future<void> _onSetSleepTimer(
    SetSleepTimerEvent event,
    Emitter<PlayerState> emit,
  ) async {
    await _hapticService.light();

    try {
      final audioHandler = await _audioServiceManager.getAudioHandler();
      if (audioHandler != null) {
        audioHandler.setSleepTimer(Duration(minutes: event.minutes));
        emit(state.copyWith(hasSleepTimer: true));
      }
    } catch (e) {
      emit(state.copyWith(error: 'Error setting sleep timer: $e'));
    }
  }

  Future<void> _onCancelSleepTimer(
    CancelSleepTimerEvent event,
    Emitter<PlayerState> emit,
  ) async {
    await _hapticService.light();

    try {
      final audioHandler = await _audioServiceManager.getAudioHandler();
      if (audioHandler != null) {
        audioHandler.cancelSleepTimer();
        emit(state.copyWith(hasSleepTimer: false));
      }
    } catch (e) {
      emit(state.copyWith(error: 'Error cancelling sleep timer: $e'));
    }
  }

  Future<void> _onNextChapter(
    NextChapterEvent event,
    Emitter<PlayerState> emit,
  ) async {
    await _hapticService.medium();

    try {
      final audioHandler = await _audioServiceManager.getAudioHandler();
      if (audioHandler != null) {
        await audioHandler.nextChapter();
        emit(state.copyWith(
          currentChapterIndex: audioHandler.currentChapterIndex,
          position: Duration.zero, // Reset position for new chapter
        ));
      }
    } catch (e) {
      emit(state.copyWith(error: 'Error loading next chapter: $e'));
    }
  }

  Future<void> _onPreviousChapter(
    PreviousChapterEvent event,
    Emitter<PlayerState> emit,
  ) async {
    await _hapticService.medium();

    try {
      final audioHandler = await _audioServiceManager.getAudioHandler();
      if (audioHandler != null) {
        await audioHandler.previousChapter();
        emit(state.copyWith(
          currentChapterIndex: audioHandler.currentChapterIndex,
          position: Duration.zero, // Reset position for new chapter
        ));
      }
    } catch (e) {
      emit(state.copyWith(error: 'Error loading previous chapter: $e'));
    }
  }

  @override
  Future<void> close() {
    _playbackSubscription?.cancel();
    return super.close();
  }
}
