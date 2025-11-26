import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:isar/isar.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/quote.dart';
import '../../domain/repositories/i_quote_repository.dart';
import '../models/quote_model.dart';

@LazySingleton(as: IQuoteRepository)
class QuoteRepository implements IQuoteRepository {
  final Isar isar;

  QuoteRepository(this.isar);

  @override
  Future<Either<Failure, Quote>> createQuote(Quote quote) async {
    try {
      final model = QuoteModel.fromEntity(quote);
      await isar.writeTxn(() async {
        await isar.quoteModels.put(model);
      });
      return Right(model.toEntity());
    } catch (e) {
      return Left(CacheFailure('Failed to create quote: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Quote>> updateQuote(Quote quote) async {
    try {
      final existingModel = await isar.quoteModels
          .filter()
          .quoteIdEqualTo(quote.id)
          .findFirst();

      if (existingModel == null) {
        return const Left(CacheFailure('Quote not found'));
      }

      final updatedModel = QuoteModel.fromEntity(quote)..id = existingModel.id;
      await isar.writeTxn(() async {
        await isar.quoteModels.put(updatedModel);
      });
      return Right(updatedModel.toEntity());
    } catch (e) {
      return Left(CacheFailure('Failed to update quote: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteQuote(String id) async {
    try {
      final model = await isar.quoteModels
          .filter()
          .quoteIdEqualTo(id)
          .findFirst();

      if (model == null) {
        return const Left(CacheFailure('Quote not found'));
      }

      await isar.writeTxn(() async {
        await isar.quoteModels.delete(model.id);
      });
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure('Failed to delete quote: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Quote>>> getQuotesByMediaId(String mediaId) async {
    try {
      final models = await isar.quoteModels
          .filter()
          .mediaIdEqualTo(mediaId)
          .sortByCreatedAtDesc()
          .findAll();
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure('Failed to get quotes: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Quote>>> getAllQuotes() async {
    try {
      final models = await isar.quoteModels.where().sortByCreatedAtDesc().findAll();
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure('Failed to get all quotes: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Quote>>> getFavoriteQuotes() async {
    try {
      final models = await isar.quoteModels
          .filter()
          .isFavoriteEqualTo(true)
          .sortByCreatedAtDesc()
          .findAll();
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure('Failed to get favorite quotes: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Quote>>> getQuotesByTag(String tag) async {
    try {
      final models = await isar.quoteModels
          .filter()
          .tagsElementContains(tag)
          .sortByCreatedAtDesc()
          .findAll();
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure('Failed to get quotes by tag: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Quote>>> searchQuotes(String query) async {
    try {
      final lowerQuery = query.toLowerCase();
      final models = await isar.quoteModels.where().findAll();
      final filtered = models.where((m) =>
          m.text.toLowerCase().contains(lowerQuery) ||
          (m.note?.toLowerCase().contains(lowerQuery) ?? false) ||
          m.mediaTitle.toLowerCase().contains(lowerQuery)).toList();
      return Right(filtered.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure('Failed to search quotes: ${e.toString()}'));
    }
  }
}

