import 'package:equatable/equatable.dart';

/// Base class for all media items (movies, books, audiobooks)
abstract class MediaItem extends Equatable {
  final String id;
  final String title;
  final String? coverUrl;
  final String type; // 'movie', 'book', 'audiobook'
  final String? description;
  final DateTime addedDate;
  final DateTime? lastAccessedDate;
  final String status; // 'todo', 'in_progress', 'done'
  final double? rating; // User rating 0-5
  final List<String> tags;

  const MediaItem({
    required this.id,
    required this.title,
    this.coverUrl,
    required this.type,
    this.description,
    required this.addedDate,
    this.lastAccessedDate,
    required this.status,
    this.rating,
    this.tags = const [],
  });

  @override
  List<Object?> get props => [
        id,
        title,
        coverUrl,
        type,
        description,
        addedDate,
        lastAccessedDate,
        status,
        rating,
        tags,
      ];

  /// Create a copy with updated fields
  MediaItem copyWith({
    String? id,
    String? title,
    String? coverUrl,
    String? type,
    String? description,
    DateTime? addedDate,
    DateTime? lastAccessedDate,
    String? status,
    double? rating,
    List<String>? tags,
  });
}

