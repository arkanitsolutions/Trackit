import 'package:isar/isar.dart';
import '../../domain/entities/collection.dart' as domain;

part 'collection_model.g.dart';

@collection
class CollectionModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String collectionId;

  late String name;

  String? description;

  String? iconName;

  String? color;

  late List<String> mediaItemIds;

  @Index()
  late DateTime createdAt;

  late DateTime updatedAt;

  late int sortOrder;

  // Convert from domain entity
  static CollectionModel fromEntity(domain.Collection collection) {
    return CollectionModel()
      ..collectionId = collection.id
      ..name = collection.name
      ..description = collection.description
      ..iconName = collection.iconName
      ..color = collection.color
      ..mediaItemIds = collection.mediaItemIds
      ..createdAt = collection.createdAt
      ..updatedAt = collection.updatedAt
      ..sortOrder = collection.sortOrder;
  }

  // Convert to domain entity
  domain.Collection toEntity() {
    return domain.Collection(
      id: collectionId,
      name: name,
      description: description,
      iconName: iconName,
      color: color,
      mediaItemIds: mediaItemIds,
      createdAt: createdAt,
      updatedAt: updatedAt,
      sortOrder: sortOrder,
    );
  }
}

