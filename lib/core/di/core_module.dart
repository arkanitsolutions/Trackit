import 'package:injectable/injectable.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/library/data/models/media_item_model.dart';
import '../../features/library/data/models/reading_progress_model.dart';
import '../../features/challenges/data/models/reading_challenge_model.dart';
import '../../features/lists/data/models/book_list_model.dart';
import '../../features/reviews/data/models/review_model.dart';
import '../../features/quotes/data/models/quote_model.dart';
import '../../features/series/data/models/series_model.dart';
import '../../features/reading_timer/data/models/reading_session_model.dart';
import '../../features/streaks/data/models/reading_streak_model.dart';
import '../../features/year_in_review/data/models/year_in_review_model.dart';

@module
abstract class CoreModule {
  @preResolve
  @singleton
  Future<SharedPreferences> get sharedPreferences => SharedPreferences.getInstance();

  @preResolve
  @singleton
  Future<Isar> get isar async {
    final dir = await getApplicationDocumentsDirectory();
    return await Isar.open(
      [
        MediaItemModelSchema,
        ReadingProgressModelSchema,
        ReadingChallengeModelSchema,
        BookListModelSchema,
        ReviewModelSchema,
        QuoteModelSchema,
        SeriesModelSchema,
        ReadingSessionModelSchema,
        ReadingStreakModelSchema,
        YearInReviewModelSchema,
      ],
      directory: dir.path,
    );
  }
}

