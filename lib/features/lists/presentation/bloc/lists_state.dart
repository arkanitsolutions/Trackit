import 'package:equatable/equatable.dart';
import '../../domain/entities/book_list.dart';

abstract class ListsState extends Equatable {
  const ListsState();

  @override
  List<Object?> get props => [];
}

class ListsInitial extends ListsState {
  const ListsInitial();
}

class ListsLoading extends ListsState {
  const ListsLoading();
}

class ListsLoaded extends ListsState {
  final List<BookList> lists;

  const ListsLoaded(this.lists);

  @override
  List<Object?> get props => [lists];
}

class ListDetailsLoaded extends ListsState {
  final BookList list;

  const ListDetailsLoaded(this.list);

  @override
  List<Object?> get props => [list];
}

class ListsError extends ListsState {
  final String message;

  const ListsError(this.message);

  @override
  List<Object?> get props => [message];
}

class ListCreated extends ListsState {
  const ListCreated();
}

class ListUpdated extends ListsState {
  const ListUpdated();
}

class ListDeleted extends ListsState {
  const ListDeleted();
}

class BookAddedToList extends ListsState {
  const BookAddedToList();
}

class BookRemovedFromList extends ListsState {
  const BookRemovedFromList();
}

