import 'package:equatable/equatable.dart';

abstract class ReaderEvent extends Equatable {
  const ReaderEvent();

  @override
  List<Object?> get props => [];
}

class InitializeReaderEvent extends ReaderEvent {
  final String bookId;
  final String epubPath;

  const InitializeReaderEvent({
    required this.bookId,
    required this.epubPath,
  });

  @override
  List<Object?> get props => [bookId, epubPath];
}

class UpdateFontSizeEvent extends ReaderEvent {
  final double fontSize;

  const UpdateFontSizeEvent(this.fontSize);

  @override
  List<Object?> get props => [fontSize];
}

class UpdateBrightnessEvent extends ReaderEvent {
  final double brightness;

  const UpdateBrightnessEvent(this.brightness);

  @override
  List<Object?> get props => [brightness];
}

class UpdatePositionEvent extends ReaderEvent {
  final String position;

  const UpdatePositionEvent(this.position);

  @override
  List<Object?> get props => [position];
}

class UpdateProgressEvent extends ReaderEvent {
  final double progressPercentage;

  const UpdateProgressEvent(this.progressPercentage);

  @override
  List<Object?> get props => [progressPercentage];
}

class SaveProgressEvent extends ReaderEvent {
  const SaveProgressEvent();
}

class ToggleReadingModeEvent extends ReaderEvent {
  const ToggleReadingModeEvent();
}

