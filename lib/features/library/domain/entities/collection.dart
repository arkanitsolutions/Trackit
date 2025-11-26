import 'package:equatable/equatable.dart';

/// Represents a custom collection/list of media items
class Collection extends Equatable {
  final String id;
  final String name;
  final String? description;
  final String? iconName; // Icon name from Icons class
  final String? color; // Color name (e.g., 'blue', 'purple', 'teal')
  final List<String> mediaItemIds; // IDs of media items in this collection
  final DateTime createdAt;
  final DateTime updatedAt;
  final int sortOrder; // For custom ordering of collections

  const Collection({
    required this.id,
    required this.name,
    this.description,
    this.iconName,
    this.color,
    required this.mediaItemIds,
    required this.createdAt,
    required this.updatedAt,
    this.sortOrder = 0,
  });

  Collection copyWith({
    String? id,
    String? name,
    String? description,
    String? iconName,
    String? color,
    List<String>? mediaItemIds,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? sortOrder,
  }) {
    return Collection(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      iconName: iconName ?? this.iconName,
      color: color ?? this.color,
      mediaItemIds: mediaItemIds ?? this.mediaItemIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        iconName,
        color,
        mediaItemIds,
        createdAt,
        updatedAt,
        sortOrder,
      ];
}

