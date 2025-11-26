import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../repositories/i_quote_repository.dart';

@injectable
class DeleteQuoteUseCase {
  final IQuoteRepository repository;

  DeleteQuoteUseCase(this.repository);

  Future<Either<Failure, Unit>> call(String id) {
    return repository.deleteQuote(id);
  }
}

