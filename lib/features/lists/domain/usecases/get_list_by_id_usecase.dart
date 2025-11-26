import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/book_list.dart';
import '../repositories/i_list_repository.dart';

@injectable
class GetListByIdUseCase {
  final IListRepository _repository;

  GetListByIdUseCase(this._repository);

  Future<Either<Failure, BookList>> call(String id) async {
    return await _repository.getListById(id);
  }
}

