import 'package:isar/isar.dart';
import '../../domain/entities/series.dart';

part 'series_model.g.dart';

@collection
class SeriesModel {
  SeriesModel();

  Id id = Isar.autoIncrement;

  @Index()
  late String seriesId; // UUID

  late String name;
  late String mediaType; // 'book', 'tv_series', 'movie', 'video_game'
  String? author;
  String? creator;
  String? description;
  late int totalItems;
  List<String> mediaItemIds = [];

  @Index()
  late DateTime createdAt;
  DateTime? updatedAt;
  late bool isCompleted;
  String? coverImageUrl;

  // TV Series specific fields
  int? totalSeasons;
  int? totalEpisodes;

  // Video Game specific fields
  String? platform;

  // Movie franchise specific fields
  String? franchise;

  // Convert from entity
  factory SeriesModel.fromEntity(Series series) {
    return SeriesModel()
      ..seriesId = series.id
      ..name = series.name
      ..mediaType = series.mediaType
      ..author = series.author
      ..creator = series.creator
      ..description = series.description
      ..totalItems = series.totalItems
      ..mediaItemIds = series.mediaItemIds.toList()
      ..createdAt = series.createdAt
      ..updatedAt = series.updatedAt
      ..isCompleted = series.isCompleted
      ..coverImageUrl = series.coverImageUrl
      ..totalSeasons = series.totalSeasons
      ..totalEpisodes = series.totalEpisodes
      ..platform = series.platform
      ..franchise = series.franchise;
  }

  // Convert to entity
  Series toEntity() {
    return Series(
      id: seriesId,
      name: name,
      mediaType: mediaType,
      author: author,
      creator: creator,
      description: description,
      totalItems: totalItems,
      mediaItemIds: mediaItemIds,
      createdAt: createdAt,
      updatedAt: updatedAt,
      isCompleted: isCompleted,
      coverImageUrl: coverImageUrl,
      totalSeasons: totalSeasons,
      totalEpisodes: totalEpisodes,
      platform: platform,
      franchise: franchise,
    );
  }
}

