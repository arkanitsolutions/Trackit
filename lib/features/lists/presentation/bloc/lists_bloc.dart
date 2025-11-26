import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/usecases/add_book_to_list_usecase.dart';
import '../../domain/usecases/create_list_usecase.dart';
import '../../domain/usecases/delete_list_usecase.dart';
import '../../domain/usecases/get_all_lists_usecase.dart';
import '../../domain/usecases/get_list_by_id_usecase.dart';
import '../../domain/usecases/remove_book_from_list_usecase.dart';
import '../../domain/usecases/update_list_usecase.dart';
import 'lists_event.dart';
import 'lists_state.dart';

@injectable
class ListsBloc extends Bloc<ListsEvent, ListsState> {
  final GetAllListsUseCase _getAllListsUseCase;
  final GetListByIdUseCase _getListByIdUseCase;
  final CreateListUseCase _createListUseCase;
  final UpdateListUseCase _updateListUseCase;
  final DeleteListUseCase _deleteListUseCase;
  final AddBookToListUseCase _addBookToListUseCase;
  final RemoveBookFromListUseCase _removeBookFromListUseCase;

  ListsBloc(
    this._getAllListsUseCase,
    this._getListByIdUseCase,
    this._createListUseCase,
    this._updateListUseCase,
    this._deleteListUseCase,
    this._addBookToListUseCase,
    this._removeBookFromListUseCase,
  ) : super(const ListsInitial()) {
    on<LoadListsEvent>(_onLoadLists);
    on<LoadListByIdEvent>(_onLoadListById);
    on<CreateListEvent>(_onCreateList);
    on<UpdateListEvent>(_onUpdateList);
    on<DeleteListEvent>(_onDeleteList);
    on<AddBookToListEvent>(_onAddBookToList);
    on<RemoveBookFromListEvent>(_onRemoveBookFromList);
  }

  Future<void> _onLoadLists(
    LoadListsEvent event,
    Emitter<ListsState> emit,
  ) async {
    emit(const ListsLoading());
    final result = await _getAllListsUseCase();
    result.fold(
      (failure) => emit(ListsError(failure.message)),
      (lists) => emit(ListsLoaded(lists)),
    );
  }

  Future<void> _onLoadListById(
    LoadListByIdEvent event,
    Emitter<ListsState> emit,
  ) async {
    emit(const ListsLoading());
    final result = await _getListByIdUseCase(event.id);
    result.fold(
      (failure) => emit(ListsError(failure.message)),
      (list) => emit(ListDetailsLoaded(list)),
    );
  }

  Future<void> _onCreateList(
    CreateListEvent event,
    Emitter<ListsState> emit,
  ) async {
    final result = await _createListUseCase(event.list);
    result.fold(
      (failure) => emit(ListsError(failure.message)),
      (_) => emit(const ListCreated()),
    );
  }

  Future<void> _onUpdateList(
    UpdateListEvent event,
    Emitter<ListsState> emit,
  ) async {
    final result = await _updateListUseCase(event.list);
    result.fold(
      (failure) => emit(ListsError(failure.message)),
      (_) => emit(const ListUpdated()),
    );
  }

  Future<void> _onDeleteList(
    DeleteListEvent event,
    Emitter<ListsState> emit,
  ) async {
    final result = await _deleteListUseCase(event.id);
    result.fold(
      (failure) => emit(ListsError(failure.message)),
      (_) => emit(const ListDeleted()),
    );
  }

  Future<void> _onAddBookToList(
    AddBookToListEvent event,
    Emitter<ListsState> emit,
  ) async {
    final result = await _addBookToListUseCase(event.listId, event.bookId);
    result.fold(
      (failure) => emit(ListsError(failure.message)),
      (_) => emit(const BookAddedToList()),
    );
  }

  Future<void> _onRemoveBookFromList(
    RemoveBookFromListEvent event,
    Emitter<ListsState> emit,
  ) async {
    final result = await _removeBookFromListUseCase(event.listId, event.bookId);
    result.fold(
      (failure) => emit(ListsError(failure.message)),
      (_) => emit(const BookRemovedFromList()),
    );
  }
}

