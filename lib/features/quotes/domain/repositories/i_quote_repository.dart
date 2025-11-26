import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/quote.dart';

abstract class IQuoteRepository {
  Future<Either<Failure, Quote>> createQuote(Quote quote);
  Future<Either<Failure, Quote>> updateQuote(Quote quote);
  Future<Either<Failure, Unit>> deleteQuote(String id);
  Future<Either<Failure, List<Quote>>> getQuotesByMediaId(String mediaId);
  Future<Either<Failure, List<Quote>>> getAllQuotes();
  Future<Either<Failure, List<Quote>>> getFavoriteQuotes();
  Future<Either<Failure, List<Quote>>> getQuotesByTag(String tag);
  Future<Either<Failure, List<Quote>>> searchQuotes(String query);
}

