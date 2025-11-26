import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../repositories/i_list_repository.dart';

@injectable
class DeleteListUseCase {
  final IListRepository _repository;

  DeleteListUseCase(this._repository);

  Future<Either<Failure, Unit>> call(String id) async {
    return await _repository.deleteList(id);
  }
}

