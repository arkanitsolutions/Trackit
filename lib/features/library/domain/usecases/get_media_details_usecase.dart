import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/media_item.dart';
import '../repositories/i_media_repository.dart';

@injectable
class GetMediaDetailsUseCase {
  final IMediaRepository _repository;

  GetMediaDetailsUseCase(this._repository);

  Future<Either<Failure, MediaItem>> call(String id) async {
    return await _repository.getItemById(id);
  }
}

