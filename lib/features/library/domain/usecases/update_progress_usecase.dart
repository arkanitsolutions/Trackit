import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/reading_progress.dart';
import '../repositories/i_media_repository.dart';

@injectable
class UpdateProgressUseCase {
  final IMediaRepository _repository;

  UpdateProgressUseCase(this._repository);

  Future<Either<Failure, ReadingProgress>> call(ReadingProgress progress) async {
    return await _repository.updateProgress(progress);
  }
}

