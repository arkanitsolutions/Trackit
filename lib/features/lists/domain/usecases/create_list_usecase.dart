import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/book_list.dart';
import '../repositories/i_list_repository.dart';

@injectable
class CreateListUseCase {
  final IListRepository _repository;

  CreateListUseCase(this._repository);

  Future<Either<Failure, Unit>> call(BookList list) async {
    return await _repository.createList(list);
  }
}

