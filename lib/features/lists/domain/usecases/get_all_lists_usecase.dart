import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/book_list.dart';
import '../repositories/i_list_repository.dart';

@injectable
class GetAllListsUseCase {
  final IListRepository _repository;

  GetAllListsUseCase(this._repository);

  Future<Either<Failure, List<BookList>>> call() async {
    return await _repository.getAllLists();
  }
}

