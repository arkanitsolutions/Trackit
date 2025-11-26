import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/media_item.dart';
import '../repositories/i_media_repository.dart';

@injectable
class AddMediaItemUseCase {
  final IMediaRepository _repository;

  AddMediaItemUseCase(this._repository);

  Future<Either<Failure, MediaItem>> call(MediaItem item) async {
    return await _repository.addItem(item);
  }
}

