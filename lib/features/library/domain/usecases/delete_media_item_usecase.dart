import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../repositories/i_media_repository.dart';

@injectable
class DeleteMediaItemUseCase {
  final IMediaRepository _repository;

  DeleteMediaItemUseCase(this._repository);

  Future<Either<Failure, void>> call(String id) async {
    return await _repository.deleteItem(id);
  }
}

