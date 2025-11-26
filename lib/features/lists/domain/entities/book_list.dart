import 'package:equatable/equatable.dart';

class BookList extends Equatable {
  final String id;
  final String name;
  final String description;
  final List<String> bookIds;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String colorHex; // Hex color code for list theme
  final String iconName; // Icon name for list

  const BookList({
    required this.id,
    required this.name,
    required this.description,
    required this.bookIds,
    required this.createdAt,
    required this.updatedAt,
    required this.colorHex,
    required this.iconName,
  });

  int get bookCount => bookIds.length;

  bool get isEmpty => bookIds.isEmpty;

  bool containsBook(String bookId) => bookIds.contains(bookId);

  BookList copyWith({
    String? id,
    String? name,
    String? description,
    List<String>? bookIds,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? colorHex,
    String? iconName,
  }) {
    return BookList(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      bookIds: bookIds ?? this.bookIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      colorHex: colorHex ?? this.colorHex,
      iconName: iconName ?? this.iconName,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        bookIds,
        createdAt,
        updatedAt,
        colorHex,
        iconName,
      ];
}

