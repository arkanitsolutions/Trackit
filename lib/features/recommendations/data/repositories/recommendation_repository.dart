import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import 'package:isar/isar.dart';
import '../../../../core/error/failures.dart';
import '../../../library/data/models/media_item_model.dart';
import '../../domain/entities/recommendation.dart';
import '../../domain/repositories/i_recommendation_repository.dart';

@LazySingleton(as: IRecommendationRepository)
class RecommendationRepository implements IRecommendationRepository {
  final Isar isar;

  RecommendationRepository(this.isar);

  @override
  Future<Either<Failure, List<Recommendation>>> getRecommendations({int limit = 10}) async {
    try {
      // Get all media items
      final allItems = await isar.mediaItemModels.where().findAll();
      
      if (allItems.isEmpty) {
        return const Right([]);
      }

      // Get completed items with high ratings
      final completedItems = allItems
          .where((item) => item.status == 'done' && (item.rating ?? 0) >= 4.0)
          .toList();

      // Get unread items
      final unreadItems = allItems
          .where((item) => item.status == 'todo')
          .toList();

      if (unreadItems.isEmpty) {
        return const Right([]);
      }

      // Simple recommendation algorithm:
      // 1. Find genres/authors from highly rated completed books
      // 2. Recommend unread books with similar genres/authors
      
      final recommendations = <Recommendation>[];
      
      // Extract favorite authors
      final favoriteAuthors = completedItems
          .where((item) => item.author != null)
          .map((item) => item.author!)
          .toSet();

      // Recommend books by favorite authors
      for (final item in unreadItems) {
        if (item.author != null && favoriteAuthors.contains(item.author)) {
          recommendations.add(
            Recommendation(
              item: item.toEntity(),
              score: 0.9,
              reason: 'By ${item.author}, one of your favorite authors',
              tags: const ['favorite-author'],
            ),
          );
        }
      }

      // Recommend highly rated books
      final highlyRatedUnread = unreadItems
          .where((item) => (item.rating ?? 0) >= 4.0)
          .toList();

      for (final item in highlyRatedUnread) {
        if (!recommendations.any((r) => r.item.id == item.itemId)) {
          recommendations.add(
            Recommendation(
              item: item.toEntity(),
              score: 0.8,
              reason: 'Highly rated book you haven\'t read yet',
              tags: const ['highly-rated'],
            ),
          );
        }
      }

      // Recommend random unread books
      final remainingUnread = unreadItems
          .where((item) => !recommendations.any((r) => r.item.id == item.itemId))
          .toList();

      for (final item in remainingUnread.take(5)) {
        recommendations.add(
          Recommendation(
            item: item.toEntity(),
            score: 0.5,
            reason: 'Discover something new',
            tags: const ['discover'],
          ),
        );
      }

      // Sort by score and limit
      recommendations.sort((a, b) => b.score.compareTo(a.score));
      
      return Right(recommendations.take(limit).toList());
    } catch (e) {
      return Left(CacheFailure('Failed to get recommendations: ${e.toString()}'));
    }
  }
}

