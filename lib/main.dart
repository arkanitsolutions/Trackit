import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_gemma/core/api/flutter_gemma.dart';  // Temporarily disabled
import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_bloc.dart';
import 'core/theme/theme_event.dart';
import 'core/theme/theme_state.dart';
import 'features/library/presentation/bloc/library_bloc.dart';
import 'features/library/presentation/bloc/add_media_bloc.dart';
import 'features/quotes/presentation/bloc/quotes_bloc.dart';
import 'features/series/presentation/bloc/series_bloc.dart';
import 'features/reviews/presentation/bloc/reviews_bloc.dart';
import 'features/challenges/presentation/bloc/challenges_bloc.dart';
import 'features/lists/presentation/bloc/lists_bloc.dart';
import 'features/recommendations/presentation/bloc/recommendations_bloc.dart';
import 'features/year_in_review/presentation/bloc/year_in_review_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configure system UI
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  try {
    // const hfToken = String.fromEnvironment('HUGGINGFACE_TOKEN');

    // FlutterGemma.initialize(
    //   huggingFaceToken: hfToken.isNotEmpty ? hfToken : null,
    // );

    // Initialize dependency injection (includes Isar initialization)
    await configureDependencies();

    runApp(const AllTrackerApp());
  } catch (e, stackTrace) {
    // Log error to console in debug mode
    debugPrint('Error during initialization: $e');
    debugPrint('Stack trace: $stackTrace');
    runApp(ErrorApp(error: e.toString()));
  }
}

class AllTrackerApp extends StatelessWidget {
  const AllTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(
          create: (context) => getIt<ThemeBloc>()..add(const LoadTheme()),
        ),
        BlocProvider<LibraryBloc>(
          create: (context) => getIt<LibraryBloc>(),
        ),
        BlocProvider<AddMediaBloc>(
          create: (context) => getIt<AddMediaBloc>(),
        ),
        BlocProvider<QuotesBloc>(
          create: (context) => getIt<QuotesBloc>(),
        ),
        BlocProvider<SeriesBloc>(
          create: (context) => getIt<SeriesBloc>(),
        ),
        BlocProvider<ReviewsBloc>(
          create: (context) => getIt<ReviewsBloc>(),
        ),
        BlocProvider<ChallengesBloc>(
          create: (context) => getIt<ChallengesBloc>(),
        ),
        BlocProvider<ListsBloc>(
          create: (context) => getIt<ListsBloc>(),
        ),
        BlocProvider<RecommendationsBloc>(
          create: (context) => getIt<RecommendationsBloc>(),
        ),
        BlocProvider<YearInReviewBloc>(
          create: (context) => getIt<YearInReviewBloc>(),
        ),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp.router(
            title: 'AllTracker',
            debugShowCheckedModeBanner: false,
            theme: themeState.themeData,
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}

class ErrorApp extends StatelessWidget {
  final String error;

  const ErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.red.shade900,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.white),
                const SizedBox(height: 16),
                const Text(
                  'Initialization Error',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  error,
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

