import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/book_list.dart';

abstract class IListRepository {
  Future<Either<Failure, List<BookList>>> getAllLists();
  Future<Either<Failure, BookList>> getListById(String id);
  Future<Either<Failure, Unit>> createList(BookList list);
  Future<Either<Failure, Unit>> updateList(BookList list);
  Future<Either<Failure, Unit>> deleteList(String id);
  Future<Either<Failure, Unit>> addBookToList(String listId, String bookId);
  Future<Either<Failure, Unit>> removeBookFromList(String listId, String bookId);
}

