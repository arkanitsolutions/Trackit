import 'package:isar/isar.dart';
import '../../domain/entities/book_list.dart';

part 'book_list_model.g.dart';

@collection
class BookListModel {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String listId;

  late String name;
  late String description;
  late List<String> bookIds;
  late DateTime createdAt;
  late DateTime updatedAt;
  late String colorHex;
  late String iconName;

  BookListModel();

  factory BookListModel.fromEntity(BookList entity) {
    return BookListModel()
      ..listId = entity.id
      ..name = entity.name
      ..description = entity.description
      ..bookIds = entity.bookIds
      ..createdAt = entity.createdAt
      ..updatedAt = entity.updatedAt
      ..colorHex = entity.colorHex
      ..iconName = entity.iconName;
  }

  BookList toEntity() {
    return BookList(
      id: listId,
      name: name,
      description: description,
      bookIds: bookIds,
      createdAt: createdAt,
      updatedAt: updatedAt,
      colorHex: colorHex,
      iconName: iconName,
    );
  }
}

