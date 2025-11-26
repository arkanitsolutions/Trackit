import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/quote.dart';
import '../repositories/i_quote_repository.dart';

@injectable
class GetQuotesByMediaIdUseCase {
  final IQuoteRepository repository;

  GetQuotesByMediaIdUseCase(this.repository);

  Future<Either<Failure, List<Quote>>> call(String mediaId) {
    return repository.getQuotesByMediaId(mediaId);
  }
}

