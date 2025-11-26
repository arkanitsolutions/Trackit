import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/services/download_service.dart';
import '../../domain/entities/book.dart';
import '../../domain/entities/reading_progress.dart';
import '../../domain/usecases/add_media_item_usecase.dart';
import '../../domain/usecases/get_media_details_usecase.dart';
import '../../domain/usecases/get_progress_usecase.dart';
import '../../domain/usecases/update_progress_usecase.dart';
import 'media_details_event.dart';
import 'media_details_state.dart';

@injectable
class MediaDetailsBloc extends Bloc<MediaDetailsEvent, MediaDetailsState> {
  final GetMediaDetailsUseCase _getMediaDetailsUseCase;
  final GetProgressUseCase _getProgressUseCase;
  final UpdateProgressUseCase _updateProgressUseCase;
  final AddMediaItemUseCase _addMediaItemUseCase;
  final DownloadService _downloadService;
  final _uuid = const Uuid();

  MediaDetailsBloc(
    this._getMediaDetailsUseCase,
    this._getProgressUseCase,
    this._updateProgressUseCase,
    this._addMediaItemUseCase,
    this._downloadService,
  ) : super(MediaDetailsInitial()) {
    on<LoadMediaDetailsEvent>(_onLoadMediaDetails);
    on<UpdateMediaStatusEvent>(_onUpdateMediaStatus);
    on<UpdateMediaRatingEvent>(_onUpdateMediaRating);
    on<UpdateReadingProgressEvent>(_onUpdateReadingProgress);
    on<DownloadEpubEvent>(_onDownloadEpub);
    on<CancelDownloadEvent>(_onCancelDownload);
    on<DeleteDownloadedFileEvent>(_onDeleteDownloadedFile);
  }

  Future<void> _onLoadMediaDetails(
    LoadMediaDetailsEvent event,
    Emitter<MediaDetailsState> emit,
  ) async {
    emit(MediaDetailsLoading());

    final result = await _getMediaDetailsUseCase(event.mediaId);

    await result.fold(
      (failure) async => emit(MediaDetailsError(failure.message)),
      (item) async {
        // Load progress for this media item
        final progressResult = await _getProgressUseCase(event.mediaId);

        ReadingProgress? progress;
        progressResult.fold(
          (failure) => null, // Ignore progress loading errors
          (loadedProgress) => progress = loadedProgress,
        );

        emit(MediaDetailsLoaded(item: item, progress: progress));
      },
    );
  }

  Future<void> _onUpdateMediaStatus(
    UpdateMediaStatusEvent event,
    Emitter<MediaDetailsState> emit,
  ) async {
    if (state is MediaDetailsLoaded) {
      final currentState = state as MediaDetailsLoaded;
      final updatedItem = currentState.item.copyWith(status: event.status);

      final result = await _addMediaItemUseCase(updatedItem);

      result.fold(
        (failure) => emit(MediaDetailsError(failure.message)),
        (item) => emit(MediaDetailsLoaded(
          item: item,
          progress: currentState.progress,
        )),
      );
    }
  }

  Future<void> _onUpdateMediaRating(
    UpdateMediaRatingEvent event,
    Emitter<MediaDetailsState> emit,
  ) async {
    if (state is MediaDetailsLoaded) {
      final currentState = state as MediaDetailsLoaded;
      final updatedItem = currentState.item.copyWith(rating: event.rating);

      final result = await _addMediaItemUseCase(updatedItem);

      result.fold(
        (failure) => emit(MediaDetailsError(failure.message)),
        (item) => emit(MediaDetailsLoaded(
          item: item,
          progress: currentState.progress,
        )),
      );
    }
  }

  Future<void> _onUpdateReadingProgress(
    UpdateReadingProgressEvent event,
    Emitter<MediaDetailsState> emit,
  ) async {
    if (state is MediaDetailsLoaded) {
      final currentState = state as MediaDetailsLoaded;

      // Create or update progress
      final progress = ReadingProgress(
        id: currentState.progress?.id ?? _uuid.v4(),
        mediaId: event.mediaId,
        position: event.position,
        progressPercentage: event.progressPercentage,
        lastUpdated: DateTime.now(),
      );

      final result = await _updateProgressUseCase(progress);

      result.fold(
        (failure) => emit(MediaDetailsError(failure.message)),
        (updatedProgress) {
          // Auto-update status based on progress
          String newStatus = currentState.item.status;
          if (event.progressPercentage >= 1.0) {
            newStatus = 'done';
          } else if (event.progressPercentage > 0) {
            newStatus = 'in_progress';
          }

          // Update item status if changed
          if (newStatus != currentState.item.status) {
            final updatedItem = currentState.item.copyWith(status: newStatus);
            _addMediaItemUseCase(updatedItem).then((itemResult) {
              itemResult.fold(
                (failure) => null,
                (item) => emit(MediaDetailsLoaded(
                  item: item,
                  progress: updatedProgress,
                )),
              );
            });
          } else {
            emit(MediaDetailsLoaded(
              item: currentState.item,
              progress: updatedProgress,
            ));
          }
        },
      );
    }
  }

  Future<void> _onDownloadEpub(
    DownloadEpubEvent event,
    Emitter<MediaDetailsState> emit,
  ) async {
    if (state is MediaDetailsLoaded) {
      final currentState = state as MediaDetailsLoaded;

      // Start download
      emit(currentState.copyWith(
        isDownloading: true,
        downloadProgress: 0.0,
        downloadError: null,
      ));

      try {
        final filePath = await _downloadService.downloadEpub(
          url: event.url,
          bookId: currentState.item.id,
          fileName: event.fileName,
          onProgress: (progress) {
            emit(currentState.copyWith(
              isDownloading: true,
              downloadProgress: progress,
            ));
          },
        );

        // Update the book with the file path
        if (currentState.item is Book) {
          final book = currentState.item as Book;
          final updatedBook = book.copyWith(filePath: filePath);

          final result = await _addMediaItemUseCase(updatedBook);

          result.fold(
            (failure) => emit(currentState.copyWith(
              isDownloading: false,
              downloadError: failure.message,
            )),
            (item) => emit(MediaDetailsLoaded(
              item: item,
              progress: currentState.progress,
              isDownloading: false,
              downloadProgress: 1.0,
            )),
          );
        } else {
          emit(currentState.copyWith(
            isDownloading: false,
            downloadProgress: 1.0,
          ));
        }
      } catch (e) {
        emit(currentState.copyWith(
          isDownloading: false,
          downloadError: 'Download failed: ${e.toString()}',
        ));
      }
    }
  }

  Future<void> _onCancelDownload(
    CancelDownloadEvent event,
    Emitter<MediaDetailsState> emit,
  ) async {
    if (state is MediaDetailsLoaded) {
      final currentState = state as MediaDetailsLoaded;
      _downloadService.cancelDownload(currentState.item.id);

      emit(currentState.copyWith(
        isDownloading: false,
        downloadProgress: null,
        downloadError: null,
      ));
    }
  }

  Future<void> _onDeleteDownloadedFile(
    DeleteDownloadedFileEvent event,
    Emitter<MediaDetailsState> emit,
  ) async {
    if (state is MediaDetailsLoaded) {
      final currentState = state as MediaDetailsLoaded;

      final deleted = await _downloadService.deleteEpub(event.filePath);

      if (deleted && currentState.item is Book) {
        final book = currentState.item as Book;
        final updatedBook = book.copyWith(filePath: null);

        final result = await _addMediaItemUseCase(updatedBook);

        result.fold(
          (failure) => emit(MediaDetailsError(failure.message)),
          (item) => emit(MediaDetailsLoaded(
            item: item,
            progress: currentState.progress,
          )),
        );
      }
    }
  }
}
