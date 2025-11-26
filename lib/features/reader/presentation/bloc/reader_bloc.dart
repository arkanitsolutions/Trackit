import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/services/i_haptic_service.dart';
import '../../../library/domain/entities/reading_progress.dart';
import '../../../library/domain/usecases/update_progress_usecase.dart';
import 'reader_event.dart';
import 'reader_state.dart';

@injectable
class ReaderBloc extends Bloc<ReaderEvent, ReaderState> {
  final UpdateProgressUseCase _updateProgressUseCase;
  final IHapticService _hapticService;

  ReaderBloc(
    this._updateProgressUseCase,
    this._hapticService,
  ) : super(const ReaderState()) {
    on<InitializeReaderEvent>(_onInitializeReader);
    on<UpdateFontSizeEvent>(_onUpdateFontSize);
    on<UpdateBrightnessEvent>(_onUpdateBrightness);
    on<UpdatePositionEvent>(_onUpdatePosition);
    on<UpdateProgressEvent>(_onUpdateProgress);
    on<SaveProgressEvent>(_onSaveProgress);
    on<ToggleReadingModeEvent>(_onToggleReadingMode);
  }

  Future<void> _onInitializeReader(
    InitializeReaderEvent event,
    Emitter<ReaderState> emit,
  ) async {
    emit(state.copyWith(
      isLoading: true,
      bookId: event.bookId,
      epubPath: event.epubPath,
    ));

    // Simulate loading
    await Future.delayed(const Duration(milliseconds: 500));

    emit(state.copyWith(isLoading: false));
  }

  void _onUpdateFontSize(
    UpdateFontSizeEvent event,
    Emitter<ReaderState> emit,
  ) {
    _hapticService.selection();
    emit(state.copyWith(fontSize: event.fontSize));
  }

  void _onUpdateBrightness(
    UpdateBrightnessEvent event,
    Emitter<ReaderState> emit,
  ) {
    _hapticService.selection();
    emit(state.copyWith(brightness: event.brightness));
  }

  void _onUpdatePosition(
    UpdatePositionEvent event,
    Emitter<ReaderState> emit,
  ) {
    emit(state.copyWith(
      currentPosition: event.position,
    ));
  }

  void _onUpdateProgress(
    UpdateProgressEvent event,
    Emitter<ReaderState> emit,
  ) {
    emit(state.copyWith(
      progressPercentage: event.progressPercentage,
    ));
  }

  Future<void> _onSaveProgress(
    SaveProgressEvent event,
    Emitter<ReaderState> emit,
  ) async {
    if (state.bookId == null || state.currentPosition == null) return;

    final progress = ReadingProgress(
      id: const Uuid().v4(),
      mediaId: state.bookId!,
      position: state.currentPosition!,
      progressPercentage: state.progressPercentage,
      lastUpdated: DateTime.now(),
    );

    await _updateProgressUseCase(progress);
    await _hapticService.success();
  }

  void _onToggleReadingMode(
    ToggleReadingModeEvent event,
    Emitter<ReaderState> emit,
  ) {
    _hapticService.selection();
    final newMode = state.readingMode == ReadingMode.scroll
        ? ReadingMode.pageFlip
        : ReadingMode.scroll;
    emit(state.copyWith(readingMode: newMode));
  }
}

