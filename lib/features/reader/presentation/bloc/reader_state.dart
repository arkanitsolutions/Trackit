import 'package:equatable/equatable.dart';

enum ReadingMode { scroll, pageFlip }

class ReaderState extends Equatable {
  final String? bookId;
  final String? epubPath;
  final String? currentPosition;
  final double progressPercentage;
  final double fontSize;
  final double brightness;
  final bool isLoading;
  final String? error;
  final ReadingMode readingMode;

  const ReaderState({
    this.bookId,
    this.epubPath,
    this.currentPosition,
    this.progressPercentage = 0.0,
    this.fontSize = 16.0,
    this.brightness = 1.0,
    this.isLoading = false,
    this.error,
    this.readingMode = ReadingMode.scroll,
  });

  ReaderState copyWith({
    String? bookId,
    String? epubPath,
    String? currentPosition,
    double? progressPercentage,
    double? fontSize,
    double? brightness,
    bool? isLoading,
    String? error,
    ReadingMode? readingMode,
  }) {
    return ReaderState(
      bookId: bookId ?? this.bookId,
      epubPath: epubPath ?? this.epubPath,
      currentPosition: currentPosition ?? this.currentPosition,
      progressPercentage: progressPercentage ?? this.progressPercentage,
      fontSize: fontSize ?? this.fontSize,
      brightness: brightness ?? this.brightness,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      readingMode: readingMode ?? this.readingMode,
    );
  }

  @override
  List<Object?> get props => [
        bookId,
        epubPath,
        currentPosition,
        progressPercentage,
        fontSize,
        brightness,
        isLoading,
        error,
        readingMode,
      ];
}

