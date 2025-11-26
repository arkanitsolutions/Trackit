import 'package:equatable/equatable.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/entities/reading_progress.dart';

abstract class MediaDetailsState extends Equatable {
  const MediaDetailsState();

  @override
  List<Object?> get props => [];
}

class MediaDetailsInitial extends MediaDetailsState {}

class MediaDetailsLoading extends MediaDetailsState {}

class MediaDetailsLoaded extends MediaDetailsState {
  final MediaItem item;
  final ReadingProgress? progress;
  final bool isDownloading;
  final double? downloadProgress;
  final String? downloadError;

  const MediaDetailsLoaded({
    required this.item,
    this.progress,
    this.isDownloading = false,
    this.downloadProgress,
    this.downloadError,
  });

  @override
  List<Object?> get props => [item, progress, isDownloading, downloadProgress, downloadError];

  MediaDetailsLoaded copyWith({
    MediaItem? item,
    ReadingProgress? progress,
    bool? isDownloading,
    double? downloadProgress,
    String? downloadError,
  }) {
    return MediaDetailsLoaded(
      item: item ?? this.item,
      progress: progress ?? this.progress,
      isDownloading: isDownloading ?? this.isDownloading,
      downloadProgress: downloadProgress ?? this.downloadProgress,
      downloadError: downloadError ?? this.downloadError,
    );
  }
}

class MediaDetailsError extends MediaDetailsState {
  final String message;

  const MediaDetailsError(this.message);

  @override
  List<Object?> get props => [message];
}

