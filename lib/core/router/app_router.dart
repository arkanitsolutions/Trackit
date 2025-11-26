import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../../features/library/presentation/pages/library_page.dart';
import '../../features/library/presentation/pages/media_details_page.dart';
import '../../features/library/presentation/pages/add_media_page.dart';
import '../../features/library/presentation/pages/audiobook_upload_page.dart';
import '../../features/library/domain/entities/book.dart';
import '../../features/library/domain/entities/audiobook.dart';
import '../../features/reader/presentation/pages/reader_page.dart';
import '../../features/player/presentation/pages/enhanced_audio_player_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/settings/presentation/pages/api_keys_page.dart';
import '../../features/settings/presentation/pages/about_page.dart';
import '../../features/settings/presentation/pages/appearance_settings_page.dart';
import '../../features/settings/presentation/pages/library_settings_page.dart';
import '../../features/settings/presentation/pages/data_management_page.dart';
import '../../features/settings/presentation/pages/accessibility_settings_page.dart';
import '../../features/settings/presentation/pages/language_settings_page.dart';
import '../../features/statistics/presentation/pages/statistics_page.dart';
import '../../features/library/presentation/pages/collections_page.dart';
import '../../features/library/presentation/pages/debug_test_data_page.dart';
import '../../features/challenges/presentation/pages/challenges_page.dart';
import '../../features/lists/presentation/pages/lists_page.dart';
import '../../features/lists/presentation/pages/list_details_page.dart';
import '../../features/import_export/presentation/pages/import_export_page.dart';
import '../../features/reviews/presentation/pages/reviews_page.dart';
import '../../features/reviews/presentation/pages/create_review_page.dart';
import '../../features/quotes/presentation/pages/quotes_page.dart';
import '../../features/quotes/presentation/pages/create_quote_page.dart';
import '../../features/quotes/domain/entities/quote.dart';
import '../../features/series/presentation/pages/series_page.dart';
import '../../features/series/presentation/pages/create_series_page.dart';
import '../../features/series/domain/entities/series.dart';
import '../../features/recommendations/presentation/pages/recommendations_page.dart';
import '../../features/year_in_review/presentation/pages/year_in_review_page.dart';

class AppRouter {
  static const String library = '/';
  static const String mediaDetails = '/media/:id';
  static const String addMedia = '/add-media';
  static const String addAudiobook = '/add-audiobook';
  static const String reader = '/reader';
  static const String player = '/player';
  static const String settings = '/settings';
  static const String apiKeys = '/settings/api-keys';
  static const String about = '/settings/about';
  static const String appearance = '/settings/theme';
  static const String librarySettings = '/settings/library';
  static const String dataManagement = '/settings/data-management';
  static const String accessibility = '/settings/accessibility';
  static const String language = '/settings/language';
  static const String statistics = '/statistics';
  static const String yearInReview = '/year-in-review';
  static const String collections = '/collections';
  static const String challenges = '/challenges';
  static const String lists = '/lists';
  static const String listDetails = '/lists/:id';
  static const String importExport = '/import-export';
  static const String reviews = '/reviews';
  static const String createReview = '/reviews/create/:mediaId/:mediaTitle/:mediaType';
  static const String quotes = '/quotes';
  static const String createQuote = '/quotes/create';
  static const String series = '/series';
  static const String createSeries = '/series/create';
  static const String seriesDetails = '/series/details';
  static const String recommendations = '/recommendations';
  static const String debugTestData = '/debug/test-data';

  static final GoRouter router = GoRouter(
    initialLocation: library,
    routes: [
      GoRoute(
        path: library,
        name: 'library',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const LibraryPage(),
          transitionType: PageTransitionType.fade,
        ),
      ),
      GoRoute(
        path: mediaDetails,
        name: 'mediaDetails',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          return _buildPageWithTransition(
            context: context,
            state: state,
            child: MediaDetailsPage(mediaId: id),
            transitionType: PageTransitionType.slideFromRight,
          );
        },
      ),
      GoRoute(
        path: addMedia,
        name: 'addMedia',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const AddMediaPage(),
          transitionType: PageTransitionType.slideFromBottom,
        ),
      ),
      GoRoute(
        path: addAudiobook,
        name: 'addAudiobook',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const AudiobookUploadPage(),
          transitionType: PageTransitionType.slideFromBottom,
        ),
      ),
      GoRoute(
        path: reader,
        name: 'reader',
        pageBuilder: (context, state) {
          final book = state.extra as Book;
          return _buildPageWithTransition(
            context: context,
            state: state,
            child: ReaderPage(book: book),
            transitionType: PageTransitionType.slideFromRight,
          );
        },
      ),
      GoRoute(
        path: player,
        name: 'player',
        pageBuilder: (context, state) {
          final audiobook = state.extra as AudioBook;
          return _buildPageWithTransition(
            context: context,
            state: state,
            child: EnhancedAudioPlayerPage(audiobook: audiobook),
            transitionType: PageTransitionType.slideFromBottom,
          );
        },
      ),
      GoRoute(
        path: settings,
        name: 'settings',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const SettingsPage(),
          transitionType: PageTransitionType.slideFromRight,
        ),
      ),
      GoRoute(
        path: apiKeys,
        name: 'apiKeys',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const ApiKeysPage(),
          transitionType: PageTransitionType.slideFromRight,
        ),
      ),
      GoRoute(
        path: about,
        name: 'about',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const AboutPage(),
          transitionType: PageTransitionType.slideFromRight,
        ),
      ),
      GoRoute(
        path: appearance,
        name: 'appearance',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const AppearanceSettingsPage(),
          transitionType: PageTransitionType.slideFromRight,
        ),
      ),
      GoRoute(
        path: librarySettings,
        name: 'librarySettings',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const LibrarySettingsPage(),
          transitionType: PageTransitionType.slideFromRight,
        ),
      ),
      GoRoute(
        path: dataManagement,
        name: 'dataManagement',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const DataManagementPage(),
          transitionType: PageTransitionType.slideFromRight,
        ),
      ),
      GoRoute(
        path: accessibility,
        name: 'accessibility',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const AccessibilitySettingsPage(),
          transitionType: PageTransitionType.slideFromRight,
        ),
      ),
      GoRoute(
        path: language,
        name: 'language',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const LanguageSettingsPage(),
          transitionType: PageTransitionType.slideFromRight,
        ),
      ),
      GoRoute(
        path: statistics,
        name: 'statistics',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const StatisticsPage(),
          transitionType: PageTransitionType.slideFromRight,
        ),
      ),
      GoRoute(
        path: yearInReview,
        name: 'yearInReview',
        pageBuilder: (context, state) {
          final year = state.uri.queryParameters['year'];
          return _buildPageWithTransition(
            context: context,
            state: state,
            child: YearInReviewPage(year: year != null ? int.tryParse(year) : null),
            transitionType: PageTransitionType.slideFromRight,
          );
        },
      ),
      GoRoute(
        path: collections,
        name: 'collections',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const CollectionsPage(),
          transitionType: PageTransitionType.slideFromRight,
        ),
      ),
      GoRoute(
        path: challenges,
        name: 'challenges',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const ChallengesPage(),
          transitionType: PageTransitionType.slideFromRight,
        ),
      ),
      GoRoute(
        path: lists,
        name: 'lists',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const ListsPage(),
          transitionType: PageTransitionType.slideFromRight,
        ),
      ),
      GoRoute(
        path: listDetails,
        name: 'listDetails',
        pageBuilder: (context, state) {
          final id = state.pathParameters['id']!;
          return _buildPageWithTransition(
            context: context,
            state: state,
            child: ListDetailsPage(listId: id),
            transitionType: PageTransitionType.slideFromRight,
          );
        },
      ),
      GoRoute(
        path: importExport,
        name: 'importExport',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const ImportExportPage(),
          transitionType: PageTransitionType.slideFromRight,
        ),
      ),
      GoRoute(
        path: reviews,
        name: 'reviews',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const ReviewsPage(),
          transitionType: PageTransitionType.slideFromRight,
        ),
      ),
      GoRoute(
        path: createReview,
        name: 'createReview',
        pageBuilder: (context, state) {
          final mediaId = state.pathParameters['mediaId']!;
          final mediaTitle = state.pathParameters['mediaTitle']!;
          final mediaType = state.pathParameters['mediaType']!;
          return _buildPageWithTransition(
            context: context,
            state: state,
            child: CreateReviewPage(
              mediaId: mediaId,
              mediaTitle: mediaTitle,
              mediaType: mediaType,
            ),
            transitionType: PageTransitionType.slideFromBottom,
          );
        },
      ),
      GoRoute(
        path: quotes,
        name: 'quotes',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const QuotesPage(),
          transitionType: PageTransitionType.slideFromRight,
        ),
      ),
      GoRoute(
        path: createQuote,
        name: 'createQuote',
        pageBuilder: (context, state) {
          final extra = state.extra;
          if (extra is Quote) {
            return _buildPageWithTransition(
              context: context,
              state: state,
              child: CreateQuotePage(existingQuote: extra),
              transitionType: PageTransitionType.slideFromBottom,
            );
          }
          return _buildPageWithTransition(
            context: context,
            state: state,
            child: const CreateQuotePage(),
            transitionType: PageTransitionType.slideFromBottom,
          );
        },
      ),
      GoRoute(
        path: series,
        name: 'series',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const SeriesPage(),
          transitionType: PageTransitionType.slideFromRight,
        ),
      ),
      GoRoute(
        path: createSeries,
        name: 'createSeries',
        pageBuilder: (context, state) {
          final extra = state.extra;
          if (extra is Series) {
            return _buildPageWithTransition(
              context: context,
              state: state,
              child: CreateSeriesPage(existingSeries: extra),
              transitionType: PageTransitionType.slideFromBottom,
            );
          }
          return _buildPageWithTransition(
            context: context,
            state: state,
            child: const CreateSeriesPage(),
            transitionType: PageTransitionType.slideFromBottom,
          );
        },
      ),
      GoRoute(
        path: seriesDetails,
        name: 'seriesDetails',
        pageBuilder: (context, state) {
          // final extra = state.extra as Series;
          return _buildPageWithTransition(
            context: context,
            state: state,
            child: const SeriesPage(), // TODO: Create SeriesDetailsPage
            transitionType: PageTransitionType.slideFromRight,
          );
        },
      ),
      GoRoute(
        path: recommendations,
        name: 'recommendations',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const RecommendationsPage(),
          transitionType: PageTransitionType.slideFromRight,
        ),
      ),
      GoRoute(
        path: debugTestData,
        name: 'debugTestData',
        pageBuilder: (context, state) => _buildPageWithTransition(
          context: context,
          state: state,
          child: const DebugTestDataPage(),
          transitionType: PageTransitionType.slideFromRight,
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      backgroundColor: AppTheme.deepCharcoal,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppTheme.errorColor.withOpacity(0.1),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppTheme.errorColor.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                size: 64,
                color: AppTheme.errorColor,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Page Not Found',
              style: TextStyle(
                color: AppTheme.textPrimaryColor,
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              state.uri.toString(),
              style: const TextStyle(
                color: AppTheme.textSecondaryColor,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  /// Build a page with custom transition animation
  static Page _buildPageWithTransition({
    required BuildContext context,
    required GoRouterState state,
    required Widget child,
    PageTransitionType transitionType = PageTransitionType.fade,
  }) {
    return CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        switch (transitionType) {
          case PageTransitionType.fade:
            return FadeTransition(
              opacity: CurveTween(curve: Curves.easeInOutCubic).animate(animation),
              child: child,
            );

          case PageTransitionType.slideFromRight:
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: FadeTransition(
                opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
                child: child,
              ),
            );

          case PageTransitionType.slideFromBottom:
            return SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.0, 1.0),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: FadeTransition(
                opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
                child: child,
              ),
            );

          case PageTransitionType.scale:
            return ScaleTransition(
              scale: Tween<double>(
                begin: 0.8,
                end: 1.0,
              ).animate(CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              )),
              child: FadeTransition(
                opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
                child: child,
              ),
            );
        }
      },
      transitionDuration: const Duration(milliseconds: 350),
      reverseTransitionDuration: const Duration(milliseconds: 300),
    );
  }
}

/// Enum for different page transition types
enum PageTransitionType {
  fade,
  slideFromRight,
  slideFromBottom,
  scale,
}

