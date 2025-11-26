import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../repositories/i_list_repository.dart';

@injectable
class RemoveBookFromListUseCase {
  final IListRepository _repository;

  RemoveBookFromListUseCase(this._repository);

  Future<Either<Failure, Unit>> call(String listId, String bookId) async {
    return await _repository.removeBookFromList(listId, bookId);
  }
}

