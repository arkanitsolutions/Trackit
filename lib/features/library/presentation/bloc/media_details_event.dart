import 'package:equatable/equatable.dart';

abstract class MediaDetailsEvent extends Equatable {
  const MediaDetailsEvent();

  @override
  List<Object?> get props => [];
}

class LoadMediaDetailsEvent extends MediaDetailsEvent {
  final String mediaId;

  const LoadMediaDetailsEvent(this.mediaId);

  @override
  List<Object?> get props => [mediaId];
}

class UpdateMediaStatusEvent extends MediaDetailsEvent {
  final String status;

  const UpdateMediaStatusEvent(this.status);

  @override
  List<Object?> get props => [status];
}

class UpdateMediaRatingEvent extends MediaDetailsEvent {
  final double rating;

  const UpdateMediaRatingEvent(this.rating);

  @override
  List<Object?> get props => [rating];
}

class DownloadEpubEvent extends MediaDetailsEvent {
  final String url;
  final String fileName;

  const DownloadEpubEvent({
    required this.url,
    required this.fileName,
  });

  @override
  List<Object?> get props => [url, fileName];
}

class CancelDownloadEvent extends MediaDetailsEvent {
  const CancelDownloadEvent();
}

class DeleteDownloadedFileEvent extends MediaDetailsEvent {
  final String filePath;

  const DeleteDownloadedFileEvent(this.filePath);

  @override
  List<Object?> get props => [filePath];
}

class UpdateReadingProgressEvent extends MediaDetailsEvent {
  final String mediaId;
  final String position;
  final double progressPercentage;

  const UpdateReadingProgressEvent({
    required this.mediaId,
    required this.position,
    required this.progressPercentage,
  });

  @override
  List<Object?> get props => [mediaId, position, progressPercentage];
}
