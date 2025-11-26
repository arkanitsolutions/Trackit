import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/quote.dart';
import '../repositories/i_quote_repository.dart';

@injectable
class UpdateQuoteUseCase {
  final IQuoteRepository repository;

  UpdateQuoteUseCase(this.repository);

  Future<Either<Failure, Quote>> call(Quote quote) {
    return repository.updateQuote(quote);
  }
}

