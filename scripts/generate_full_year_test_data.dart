import 'dart:io';
import 'dart:math';
import 'package:isar/isar.dart';
import 'package:path/path.dart' as path;
import 'package:alltracker/features/library/data/models/media_item_model.dart';
import 'package:alltracker/features/reading_timer/data/models/reading_session_model.dart';
import 'package:alltracker/features/reviews/data/models/review_model.dart';
import 'package:alltracker/features/quotes/data/models/quote_model.dart';
import 'package:alltracker/features/lists/data/models/book_list_model.dart';
import 'package:alltracker/features/series/data/models/series_model.dart';
import 'package:uuid/uuid.dart';

/// Generates a full year of realistic test data for AllTracker app
/// 
/// Data includes:
/// - 50 Books (various genres, statuses, reading sessions)
/// - 30 Movies (different genres and completion statuses)
/// - 15 TV Series (multiple seasons and episodes)
/// - 20 Video Games (various platforms and progress states)
/// - 10 Audiobooks (single and multi-file)
/// - Reading sessions throughout the year
/// - Reviews, quotes, and custom lists
void main() async {
  print('🚀 Starting Full Year Test Data Generation for 2024...\n');

  final dbPath = path.join(Directory.current.path, 'test_data');
  final dir = Directory(dbPath);
  if (!dir.existsSync()) {
    dir.createSync(recursive: true);
  }

  final isar = await Isar.open(
    [
      MediaItemModelSchema,
      ReadingSessionModelSchema,
      ReviewModelSchema,
      QuoteModelSchema,
      BookListModelSchema,
      SeriesModelSchema,
    ],
    directory: dbPath,
    name: 'alltracker_test_data',
  );

  const uuid = Uuid();
  final random = Random(42); // Fixed seed for reproducibility

  // Clear existing data
  await isar.writeTxn(() async {
    await isar.mediaItemModels.clear();
    await isar.readingSessionModels.clear();
    await isar.reviewModels.clear();
    await isar.quoteModels.clear();
    await isar.bookListModels.clear();
    await isar.seriesModels.clear();
  });

  print('📚 Generating Books...');
  final books = await _generateBooks(isar, uuid, random);
  print('✅ Generated ${books.length} books\n');

  print('🎬 Generating Movies...');
  final movies = await _generateMovies(isar, uuid, random);
  print('✅ Generated ${movies.length} movies\n');

  print('📺 Generating TV Series...');
  final tvSeries = await _generateTVSeries(isar, uuid, random);
  print('✅ Generated ${tvSeries.length} TV series\n');

  print('🎮 Generating Video Games...');
  final games = await _generateVideoGames(isar, uuid, random);
  print('✅ Generated ${games.length} video games\n');

  print('🎧 Generating Audiobooks...');
  final audiobooks = await _generateAudiobooks(isar, uuid, random);
  print('✅ Generated ${audiobooks.length} audiobooks\n');

  print('⏱️ Generating Reading Sessions...');
  final sessions = await _generateReadingSessions(isar, uuid, random, books);
  print('✅ Generated ${sessions.length} reading sessions\n');

  print('⭐ Generating Reviews...');
  final reviews = await _generateReviews(isar, uuid, random, [...books, ...movies, ...tvSeries, ...games, ...audiobooks]);
  print('✅ Generated ${reviews.length} reviews\n');

  print('💬 Generating Quotes...');
  final quotes = await _generateQuotes(isar, uuid, random, books);
  print('✅ Generated ${quotes.length} quotes\n');

  print('📋 Generating Custom Lists...');
  final lists = await _generateCustomLists(isar, uuid, random, [...books, ...movies, ...tvSeries, ...games]);
  print('✅ Generated ${lists.length} custom lists\n');

  print('📖 Generating Series...');
  final seriesData = await _generateSeries(isar, uuid, random, books);
  print('✅ Generated ${seriesData.length} series\n');

  // Print summary
  print('\n${'=' * 60}');
  print('📊 TEST DATA GENERATION SUMMARY');
  print('=' * 60);
  print('📚 Books: ${books.length}');
  print('🎬 Movies: ${movies.length}');
  print('📺 TV Series: ${tvSeries.length}');
  print('🎮 Video Games: ${games.length}');
  print('🎧 Audiobooks: ${audiobooks.length}');
  print('⏱️ Reading Sessions: ${sessions.length}');
  print('⭐ Reviews: ${reviews.length}');
  print('💬 Quotes: ${quotes.length}');
  print('📋 Custom Lists: ${lists.length}');
  print('📖 Series: ${seriesData.length}');
  print('=' * 60);
  print('\n✅ Test data generation complete!');
  print('📁 Database location: $dbPath');
  print('\nTo import this data into the app:');
  print('1. Copy the database file to the app\'s data directory');
  print('2. Or run the import script to load the data');

  await isar.close();
}

Future<List<MediaItemModel>> _generateBooks(Isar isar, Uuid uuid, Random random) async {
  final books = <MediaItemModel>[];
  final genres = ['Fiction', 'Non-Fiction', 'Science Fiction', 'Fantasy', 'Mystery', 'Thriller', 'Romance', 'Biography', 'History', 'Self-Help'];
  final statuses = ['done', 'in_progress', 'todo'];
  final authors = ['Jane Austen', 'George Orwell', 'J.K. Rowling', 'Stephen King', 'Agatha Christie', 'Isaac Asimov', 'Neil Gaiman', 'Margaret Atwood', 'Haruki Murakami', 'Chimamanda Ngozi Adichie'];

  for (int i = 0; i < 50; i++) {
    final status = statuses[random.nextInt(statuses.length)];
    final addedDate = DateTime(2024, 1, 1).add(Duration(days: random.nextInt(365)));
    final completedDate = status == 'done' ? addedDate.add(Duration(days: random.nextInt(30) + 1)) : null;

    final book = MediaItemModel()
      ..itemId = uuid.v4()
      ..type = 'book'
      ..title = 'Book ${i + 1}: ${_generateBookTitle(random)}'
      ..author = authors[random.nextInt(authors.length)]
      ..status = status
      ..rating = status == 'done' ? (random.nextDouble() * 2 + 3) : null // 3.0-5.0
      ..pageCount = random.nextInt(400) + 100
      ..categories = [genres[random.nextInt(genres.length)]]
      ..tags = _generateTags(random)
      ..addedDate = addedDate
      ..completedDate = completedDate;

    books.add(book);
  }

  await isar.writeTxn(() async {
    await isar.mediaItemModels.putAll(books);
  });

  return books;
}

Future<List<MediaItemModel>> _generateMovies(Isar isar, Uuid uuid, Random random) async {
  final movies = <MediaItemModel>[];
  final genres = ['Action', 'Comedy', 'Drama', 'Horror', 'Sci-Fi', 'Romance', 'Thriller', 'Documentary'];
  final statuses = ['done', 'todo'];

  for (int i = 0; i < 30; i++) {
    final status = statuses[random.nextInt(statuses.length)];
    final addedDate = DateTime(2024, 1, 1).add(Duration(days: random.nextInt(365)));
    final completedDate = status == 'done' ? addedDate.add(Duration(hours: random.nextInt(24))) : null;

    final movie = MediaItemModel()
      ..itemId = uuid.v4()
      ..type = 'movie'
      ..title = 'Movie ${i + 1}: ${_generateMovieTitle(random)}'
      ..status = status
      ..rating = status == 'done' ? (random.nextDouble() * 2 + 3) : null
      ..genres = [genres[random.nextInt(genres.length)]]
      ..tags = _generateTags(random)
      ..addedDate = addedDate
      ..completedDate = completedDate
      ..releaseYear = 2020 + random.nextInt(5);

    movies.add(movie);
  }

  await isar.writeTxn(() async {
    await isar.mediaItemModels.putAll(movies);
  });

  return movies;
}

Future<List<MediaItemModel>> _generateTVSeries(Isar isar, Uuid uuid, Random random) async {
  final series = <MediaItemModel>[];
  final genres = ['Drama', 'Comedy', 'Sci-Fi', 'Fantasy', 'Crime', 'Documentary'];
  final statuses = ['done', 'in_progress', 'todo'];

  for (int i = 0; i < 15; i++) {
    final status = statuses[random.nextInt(statuses.length)];
    final totalSeasons = random.nextInt(5) + 1;
    final currentSeason = status == 'done' ? totalSeasons : (status == 'in_progress' ? random.nextInt(totalSeasons) + 1 : 0);
    final addedDate = DateTime(2024, 1, 1).add(Duration(days: random.nextInt(365)));

    final tvShow = MediaItemModel()
      ..itemId = uuid.v4()
      ..type = 'tv_series'
      ..title = 'TV Series ${i + 1}: ${_generateTVTitle(random)}'
      ..status = status
      ..rating = status == 'done' ? (random.nextDouble() * 2 + 3) : null
      ..totalSeasons = totalSeasons
      ..currentSeason = currentSeason
      ..genres = [genres[random.nextInt(genres.length)]]
      ..tags = _generateTags(random)
      ..addedDate = addedDate;

    series.add(tvShow);
  }

  await isar.writeTxn(() async {
    await isar.mediaItemModels.putAll(series);
  });

  return series;
}

String _generateBookTitle(Random random) {
  final titles = ['The Great Adventure', 'Mystery of the Lost City', 'Journey to Tomorrow', 'Secrets of the Past', 'The Last Hope'];
  return titles[random.nextInt(titles.length)];
}

String _generateMovieTitle(Random random) {
  final titles = ['The Final Stand', 'Echoes of Time', 'Beyond the Horizon', 'Shadows and Light', 'The Awakening'];
  return titles[random.nextInt(titles.length)];
}

String _generateTVTitle(Random random) {
  final titles = ['Chronicles of Tomorrow', 'The Detective Files', 'Life in the City', 'Space Explorers', 'The Family Saga'];
  return titles[random.nextInt(titles.length)];
}

List<String> _generateTags(Random random) {
  final allTags = ['must-read', 'recommended', 'award-winner', 'bestseller', 'classic', 'modern', 'trending'];
  final count = random.nextInt(3) + 1;
  return List.generate(count, (_) => allTags[random.nextInt(allTags.length)]).toSet().toList();
}

Future<List<MediaItemModel>> _generateVideoGames(Isar isar, Uuid uuid, Random random) async {
  final games = <MediaItemModel>[];
  final genres = ['Action', 'RPG', 'Strategy', 'Adventure', 'Puzzle', 'Sports', 'Simulation'];
  final platforms = ['PC', 'PlayStation', 'Xbox', 'Nintendo Switch', 'Mobile'];
  final statuses = ['done', 'in_progress', 'todo'];

  for (int i = 0; i < 20; i++) {
    final status = statuses[random.nextInt(statuses.length)];
    final addedDate = DateTime(2024, 1, 1).add(Duration(days: random.nextInt(365)));
    final completedDate = status == 'done' ? addedDate.add(Duration(days: random.nextInt(60))) : null;

    final game = MediaItemModel()
      ..itemId = uuid.v4()
      ..type = 'video_game'
      ..title = 'Game ${i + 1}: ${_generateGameTitle(random)}'
      ..status = status
      ..rating = status == 'done' ? (random.nextDouble() * 2 + 3) : null
      ..genres = [genres[random.nextInt(genres.length)]]
      ..platforms = [platforms[random.nextInt(platforms.length)]]
      ..tags = _generateTags(random)
      ..addedDate = addedDate
      ..completedDate = completedDate;

    games.add(game);
  }

  await isar.writeTxn(() async {
    await isar.mediaItemModels.putAll(games);
  });

  return games;
}

Future<List<MediaItemModel>> _generateAudiobooks(Isar isar, Uuid uuid, Random random) async {
  final audiobooks = <MediaItemModel>[];
  final genres = ['Fiction', 'Non-Fiction', 'Mystery', 'Self-Help', 'Biography'];
  final narrators = ['John Smith', 'Emma Watson', 'Morgan Freeman', 'Scarlett Johansson', 'David Attenborough'];
  final statuses = ['done', 'in_progress', 'todo'];

  for (int i = 0; i < 10; i++) {
    final status = statuses[random.nextInt(statuses.length)];
    final addedDate = DateTime(2024, 1, 1).add(Duration(days: random.nextInt(365)));
    final completedDate = status == 'done' ? addedDate.add(Duration(days: random.nextInt(14))) : null;

    final audiobook = MediaItemModel()
      ..itemId = uuid.v4()
      ..type = 'audiobook'
      ..title = 'Audiobook ${i + 1}: ${_generateBookTitle(random)}'
      ..narrator = narrators[random.nextInt(narrators.length)]
      ..status = status
      ..rating = status == 'done' ? (random.nextDouble() * 2 + 3) : null
      ..categories = [genres[random.nextInt(genres.length)]]
      ..tags = _generateTags(random)
      ..addedDate = addedDate
      ..completedDate = completedDate;

    audiobooks.add(audiobook);
  }

  await isar.writeTxn(() async {
    await isar.mediaItemModels.putAll(audiobooks);
  });

  return audiobooks;
}

Future<List<ReadingSessionModel>> _generateReadingSessions(Isar isar, Uuid uuid, Random random, List<MediaItemModel> books) async {
  final sessions = <ReadingSessionModel>[];

  // Generate sessions for books that are done or in progress
  final activeBooks = books.where((b) => b.status == 'done' || b.status == 'in_progress').toList();

  for (final book in activeBooks) {
    final sessionCount = book.status == 'done' ? random.nextInt(10) + 5 : random.nextInt(5) + 1;

    for (int i = 0; i < sessionCount; i++) {
      final sessionDate = book.addedDate.add(Duration(days: i * 2));
      final durationMinutes = random.nextInt(90) + 30; // 30-120 minutes

      final session = ReadingSessionModel()
        ..sessionId = uuid.v4()
        ..mediaId = book.itemId
        ..mediaTitle = book.title
        ..startTime = sessionDate
        ..endTime = sessionDate.add(Duration(minutes: durationMinutes))
        ..durationSeconds = durationMinutes * 60;

      sessions.add(session);
    }
  }

  await isar.writeTxn(() async {
    await isar.readingSessionModels.putAll(sessions);
  });

  return sessions;
}

Future<List<ReviewModel>> _generateReviews(Isar isar, Uuid uuid, Random random, List<MediaItemModel> items) async {
  final reviews = <ReviewModel>[];
  final reviewTexts = [
    'Absolutely loved it! A masterpiece.',
    'Great experience, highly recommended.',
    'Good but could be better.',
    'Not my favorite, but worth checking out.',
    'Amazing from start to finish!',
  ];

  // Generate reviews for completed items
  final completedItems = items.where((i) => i.status == 'done').toList();

  for (final item in completedItems) {
    if (random.nextBool()) { // 50% chance of having a review
      final review = ReviewModel()
        ..reviewId = uuid.v4()
        ..mediaId = item.itemId
        ..mediaTitle = item.title
        ..mediaType = item.type
        ..rating = item.rating ?? 4.0
        ..reviewText = reviewTexts[random.nextInt(reviewTexts.length)]
        ..createdAt = item.completedDate ?? item.addedDate
        ..updatedAt = item.completedDate ?? item.addedDate;

      reviews.add(review);
    }
  }

  await isar.writeTxn(() async {
    await isar.reviewModels.putAll(reviews);
  });

  return reviews;
}

String _generateGameTitle(Random random) {
  final titles = ['Epic Quest', 'Battle Royale', 'City Builder', 'Racing Thunder', 'Puzzle Master'];
  return titles[random.nextInt(titles.length)];
}

Future<List<QuoteModel>> _generateQuotes(Isar isar, Uuid uuid, Random random, List<MediaItemModel> books) async {
  final quotes = <QuoteModel>[];
  final quoteTexts = [
    'The only way to do great work is to love what you do.',
    'In the end, we only regret the chances we didn\'t take.',
    'Life is what happens when you\'re busy making other plans.',
    'The future belongs to those who believe in the beauty of their dreams.',
    'It is never too late to be what you might have been.',
  ];

  // Generate quotes for some books
  final booksWithQuotes = books.where((b) => b.status == 'done').take(15).toList();

  for (final book in booksWithQuotes) {
    final quoteCount = random.nextInt(3) + 1;

    for (int i = 0; i < quoteCount; i++) {
      final quote = QuoteModel()
        ..quoteId = uuid.v4()
        ..mediaId = book.itemId
        ..mediaTitle = book.title
        ..text = quoteTexts[random.nextInt(quoteTexts.length)]
        ..pageNumber = random.nextInt(book.pageCount ?? 300).toString()
        ..createdAt = book.addedDate.add(Duration(days: random.nextInt(10)))
        ..isFavorite = false;

      quotes.add(quote);
    }
  }

  await isar.writeTxn(() async {
    await isar.quoteModels.putAll(quotes);
  });

  return quotes;
}

Future<List<BookListModel>> _generateCustomLists(Isar isar, Uuid uuid, Random random, List<MediaItemModel> items) async {
  final lists = <BookListModel>[];
  final listNames = [
    'Favorites 2024',
    'Must Watch',
    'Summer Reading',
    'Best of the Year',
    'To Complete Next',
  ];

  for (int i = 0; i < listNames.length; i++) {
    final itemCount = random.nextInt(8) + 3;
    final selectedItems = (items.toList()..shuffle(random)).take(itemCount).toList();

    final list = BookListModel()
      ..listId = uuid.v4()
      ..name = listNames[i]
      ..description = 'A curated collection of ${listNames[i].toLowerCase()}'
      ..bookIds = selectedItems.map((item) => item.itemId).toList()
      ..createdAt = DateTime(2024, i + 1, 1)
      ..updatedAt = DateTime(2024, i + 1, 15)
      ..colorHex = '#FF5722'
      ..iconName = 'list';

    lists.add(list);
  }

  await isar.writeTxn(() async {
    await isar.bookListModels.putAll(lists);
  });

  return lists;
}

Future<List<SeriesModel>> _generateSeries(Isar isar, Uuid uuid, Random random, List<MediaItemModel> books) async {
  final seriesData = <SeriesModel>[];
  final seriesNames = [
    'The Chronicles Trilogy',
    'Mystery Series',
    'Fantasy Saga',
  ];

  for (int i = 0; i < seriesNames.length; i++) {
    final bookCount = random.nextInt(4) + 3;
    final selectedBooks = (books.toList()..shuffle(random)).take(bookCount).toList();

    final series = SeriesModel()
      ..seriesId = uuid.v4()
      ..name = seriesNames[i]
      ..mediaType = 'book'
      ..totalItems = bookCount
      ..mediaItemIds = selectedBooks.map((book) => book.itemId).toList()
      ..createdAt = DateTime(2024, 1, 1);

    seriesData.add(series);
  }

  await isar.writeTxn(() async {
    await isar.seriesModels.putAll(seriesData);
  });

  return seriesData;
}

