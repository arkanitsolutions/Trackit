import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:isar/isar.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/book_list.dart';
import '../../domain/repositories/i_list_repository.dart';
import '../models/book_list_model.dart';

@LazySingleton(as: IListRepository)
class ListRepository implements IListRepository {
  final Isar _isar;

  ListRepository(this._isar);

  @override
  Future<Either<Failure, List<BookList>>> getAllLists() async {
    try {
      final models = await _isar.bookListModels.where().findAll();
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, BookList>> getListById(String id) async {
    try {
      final model = await _isar.bookListModels
          .filter()
          .listIdEqualTo(id)
          .findFirst();
      
      if (model == null) {
        return const Left(DatabaseFailure(message: 'List not found'));
      }
      
      return Right(model.toEntity());
    } catch (e) {
      return Left(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> createList(BookList list) async {
    try {
      final model = BookListModel.fromEntity(list);
      await _isar.writeTxn(() async {
        await _isar.bookListModels.put(model);
      });
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateList(BookList list) async {
    try {
      await _isar.writeTxn(() async {
        final existing = await _isar.bookListModels
            .filter()
            .listIdEqualTo(list.id)
            .findFirst();
        
        if (existing != null) {
          final model = BookListModel.fromEntity(list);
          model.id = existing.id;
          await _isar.bookListModels.put(model);
        }
      });
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteList(String id) async {
    try {
      await _isar.writeTxn(() async {
        final model = await _isar.bookListModels
            .filter()
            .listIdEqualTo(id)
            .findFirst();
        
        if (model != null) {
          await _isar.bookListModels.delete(model.id);
        }
      });
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> addBookToList(String listId, String bookId) async {
    try {
      await _isar.writeTxn(() async {
        final model = await _isar.bookListModels
            .filter()
            .listIdEqualTo(listId)
            .findFirst();
        
        if (model != null) {
          if (!model.bookIds.contains(bookId)) {
            model.bookIds = [...model.bookIds, bookId];
            model.updatedAt = DateTime.now();
            await _isar.bookListModels.put(model);
          }
        }
      });
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> removeBookFromList(String listId, String bookId) async {
    try {
      await _isar.writeTxn(() async {
        final model = await _isar.bookListModels
            .filter()
            .listIdEqualTo(listId)
            .findFirst();
        
        if (model != null) {
          model.bookIds = model.bookIds.where((id) => id != bookId).toList();
          model.updatedAt = DateTime.now();
          await _isar.bookListModels.put(model);
        }
      });
      return const Right(unit);
    } catch (e) {
      return Left(DatabaseFailure(message: e.toString()));
    }
  }
}

