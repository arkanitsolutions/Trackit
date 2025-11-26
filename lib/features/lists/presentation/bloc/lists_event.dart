import 'package:equatable/equatable.dart';
import '../../domain/entities/book_list.dart';

abstract class ListsEvent extends Equatable {
  const ListsEvent();

  @override
  List<Object?> get props => [];
}

class LoadListsEvent extends ListsEvent {
  const LoadListsEvent();
}

class LoadListByIdEvent extends ListsEvent {
  final String id;

  const LoadListByIdEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class CreateListEvent extends ListsEvent {
  final BookList list;

  const CreateListEvent(this.list);

  @override
  List<Object?> get props => [list];
}

class UpdateListEvent extends ListsEvent {
  final BookList list;

  const UpdateListEvent(this.list);

  @override
  List<Object?> get props => [list];
}

class DeleteListEvent extends ListsEvent {
  final String id;

  const DeleteListEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class AddBookToListEvent extends ListsEvent {
  final String listId;
  final String bookId;

  const AddBookToListEvent(this.listId, this.bookId);

  @override
  List<Object?> get props => [listId, bookId];
}

class RemoveBookFromListEvent extends ListsEvent {
  final String listId;
  final String bookId;

  const RemoveBookFromListEvent(this.listId, this.bookId);

  @override
  List<Object?> get props => [listId, bookId];
}

