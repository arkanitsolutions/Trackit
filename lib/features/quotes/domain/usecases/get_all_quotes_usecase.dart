import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../entities/quote.dart';
import '../repositories/i_quote_repository.dart';

@injectable
class GetAllQuotesUseCase {
  final IQuoteRepository repository;

  GetAllQuotesUseCase(this.repository);

  Future<Either<Failure, List<Quote>>> call() {
    return repository.getAllQuotes();
  }
}

