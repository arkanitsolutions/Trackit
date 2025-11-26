import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/reading_progress.dart';
import '../repositories/i_media_repository.dart';

@injectable
class GetProgressUseCase {
  final IMediaRepository _repository;

  GetProgressUseCase(this._repository);

  Future<Either<Failure, ReadingProgress?>> call(String mediaId) async {
    return await _repository.getProgress(mediaId);
  }
}

