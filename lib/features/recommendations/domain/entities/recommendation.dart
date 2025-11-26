import 'package:equatable/equatable.dart';
import '../../../library/domain/entities/media_item.dart';

/// Entity representing a book recommendation
class Recommendation extends Equatable {
  final MediaItem item;
  final double score;
  final String reason;
  final List<String> tags;

  const Recommendation({
    required this.item,
    required this.score,
    required this.reason,
    this.tags = const [],
  });

  @override
  List<Object?> get props => [item, score, reason, tags];
}

