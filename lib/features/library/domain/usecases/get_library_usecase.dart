import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/media_item.dart';
import '../repositories/i_media_repository.dart';

@injectable
class GetLibraryUseCase {
  final IMediaRepository _repository;

  GetLibraryUseCase(this._repository);

  Future<Either<Failure, List<MediaItem>>> call({
    String? type,
    String? status,
  }) async {
    if (type != null) {
      return await _repository.getItemsByType(type);
    } else if (status != null) {
      return await _repository.getItemsByStatus(status);
    } else {
      return await _repository.getAllItems();
    }
  }
}

