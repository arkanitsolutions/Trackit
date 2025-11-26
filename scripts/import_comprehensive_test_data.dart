import 'dart:io';
import 'dart:math';
import 'package:isar/isar.dart';
import 'package:path/path.dart' as path;
import 'package:alltracker/features/library/data/models/media_item_model.dart';
import 'package:alltracker/features/reading_timer/data/models/reading_session_model.dart';
import 'package:alltracker/features/reviews/data/models/review_model.dart';
import 'package:alltracker/features/quotes/data/models/quote_model.dart';
import 'package:alltracker/features/series/data/models/series_model.dart';
import 'package:uuid/uuid.dart';

/// Imports comprehensive test data for 2024 into AllTracker
/// 
/// This script generates and imports:
/// - 50 Books with realistic metadata
/// - 30 Movies with TMDB-style data
/// - 15 TV Series
/// - 20 Video Games
/// - 10 Audiobooks
/// - Reading sessions throughout the year
/// - Reviews and quotes
void main() async {
  print('🚀 Starting Comprehensive Test Data Import for 2024...\n');

  // Get the Isar database path (same as the app uses)
  final dbPath = path.join(Directory.current.path, 'isar_data');
  final dir = Directory(dbPath);
  if (!dir.existsSync()) {
    dir.createSync(recursive: true);
  }

  print('📁 Opening database at: $dbPath\n');

  final isar = await Isar.open(
    [
      MediaItemModelSchema,
      ReadingSessionModelSchema,
      ReviewModelSchema,
      QuoteModelSchema,
      SeriesModelSchema,
    ],
    directory: dbPath,
    name: 'alltracker',
  );

  const uuid = Uuid();
  final random = Random(42); // Fixed seed for reproducibility

  print('📚 Generating and importing Books...');
  final books = await _importBooks(isar, uuid, random);
  print('✅ Imported ${books.length} books\n');

  print('🎬 Generating and importing Movies...');
  final movies = await _importMovies(isar, uuid, random);
  print('✅ Imported ${movies.length} movies\n');

  print('📺 Generating and importing TV Series...');
  final tvSeries = await _importTVSeries(isar, uuid, random);
  print('✅ Imported ${tvSeries.length} TV series\n');

  print('🎮 Generating and importing Video Games...');
  final games = await _importVideoGames(isar, uuid, random);
  print('✅ Imported ${games.length} video games\n');

  print('🎧 Generating and importing Audiobooks...');
  final audiobooks = await _importAudiobooks(isar, uuid, random);
  print('✅ Imported ${audiobooks.length} audiobooks\n');

  print('⏱️ Generating reading sessions...');
  final sessions = await _importReadingSessions(isar, uuid, random, books);
  print('✅ Imported ${sessions.length} reading sessions\n');

  print('⭐ Generating reviews...');
  final reviews = await _importReviews(isar, uuid, random, [...books, ...movies, ...tvSeries, ...games, ...audiobooks]);
  print('✅ Imported ${reviews.length} reviews\n');

  print('💬 Generating quotes...');
  final quotes = await _importQuotes(isar, uuid, random, books);
  print('✅ Imported ${quotes.length} quotes\n');

  print('📖 Generating series...');
  final seriesData = await _importSeries(isar, uuid, random, books);
  print('✅ Imported ${seriesData.length} series\n');

  // Print summary
  print('\n${'=' * 60}');
  print('📊 TEST DATA IMPORT SUMMARY');
  print('=' * 60);
  print('📚 Books: ${books.length}');
  print('🎬 Movies: ${movies.length}');
  print('📺 TV Series: ${tvSeries.length}');
  print('🎮 Video Games: ${games.length}');
  print('🎧 Audiobooks: ${audiobooks.length}');
  print('⏱️ Reading Sessions: ${sessions.length}');
  print('⭐ Reviews: ${reviews.length}');
  print('💬 Quotes: ${quotes.length}');
  print('📖 Series: ${seriesData.length}');
  print('=' * 60);
  print('\n✅ Test data import complete!');
  print('📁 Database location: $dbPath');

  await isar.close();
}

Future<List<MediaItemModel>> _importBooks(Isar isar, Uuid uuid, Random random) async {
  final books = <MediaItemModel>[];
  final genres = ['Fiction', 'Non-Fiction', 'Science Fiction', 'Fantasy', 'Mystery', 'Thriller', 'Romance', 'Biography', 'History', 'Self-Help'];
  final statuses = ['done', 'in_progress', 'todo'];
  final authors = ['Jane Austen', 'George Orwell', 'J.K. Rowling', 'Stephen King', 'Agatha Christie', 'Isaac Asimov', 'Neil Gaiman', 'Margaret Atwood', 'Haruki Murakami', 'Chimamanda Ngozi Adichie'];
  final bookTitles = [
    'The Great Adventure', 'Mystery of the Lost City', 'Journey to Tomorrow', 
    'Secrets of the Past', 'The Last Hope', 'Echoes of Eternity', 'The Silent Observer',
    'Beneath the Surface', 'The Forgotten Kingdom', 'Whispers in the Dark',
    'The Time Traveler', 'Chronicles of the Unknown', 'The Hidden Truth',
    'Beyond the Horizon', 'The Final Chapter', 'Shadows of Yesterday',
    'The Awakening', 'Voices from the Void', 'The Eternal Quest',
    'Memories of Tomorrow', 'The Lost Manuscript', 'The Secret Garden Revisited',
    'The Midnight Library', 'The Invisible Man Returns', 'The Quantum Paradox',
    'The Last Bookstore', 'The Paper Palace', 'The Night Circus',
    'The Starless Sea', 'The Seven Husbands', 'The Vanishing Half',
    'The Guest List', 'The Silent Patient', 'The Thursday Murder Club',
    'The Midnight Library', 'The Invisible Life', 'The Four Winds',
    'The Push', 'The Sanatorium', 'The Wife Upstairs',
    'The Last Thing He Told Me', 'The Maid', 'The Paris Apartment',
    'The It Girl', 'The Hotel Nantucket', 'The Summer Place',
    'The Diamond Eye', 'The Investigator', 'The Homewreckers',
    'The Recovery Agent', 'The Match'
  ];

  for (int i = 0; i < 50; i++) {
    final status = statuses[random.nextInt(statuses.length)];
    final addedDate = DateTime(2024, 1, 1).add(Duration(days: random.nextInt(365)));

    final book = MediaItemModel()
      ..itemId = uuid.v4()
      ..type = 'book'
      ..title = bookTitles[i]
      ..author = authors[random.nextInt(authors.length)]
      ..status = status
      ..rating = status == 'done' ? (random.nextDouble() * 2 + 3) : null // 3.0-5.0
      ..pageCount = random.nextInt(400) + 100
      ..categories = [genres[random.nextInt(genres.length)]]
      ..tags = _generateTags(random)
      ..addedDate = addedDate
      ..language = 'English'
      ..publishedDate = DateTime(2020 + random.nextInt(5), random.nextInt(12) + 1, 1);

    books.add(book);
  }

  await isar.writeTxn(() async {
    await isar.mediaItemModels.putAll(books);
  });

  return books;
}

Future<List<MediaItemModel>> _importMovies(Isar isar, Uuid uuid, Random random) async {
  final movies = <MediaItemModel>[];
  final movieGenres = ['Action', 'Comedy', 'Drama', 'Horror', 'Sci-Fi', 'Romance', 'Thriller', 'Documentary'];
  final statuses = ['done', 'todo'];
  final movieTitles = [
    'The Final Stand', 'Echoes of Time', 'Beyond the Horizon', 'Shadows and Light',
    'The Awakening', 'Quantum Leap', 'The Last Mission', 'Midnight Runner',
    'The Silent Witness', 'Edge of Tomorrow', 'The Dark Knight Returns',
    'Inception Reloaded', 'The Matrix Resurrections', 'Interstellar Journey',
    'The Prestige Revealed', 'Memento Mori', 'The Departed Souls',
    'The Godfather Legacy', 'Pulp Fiction Revisited', 'Fight Club Underground',
    'The Shawshank Redemption', 'Forrest Gump Returns', 'The Green Mile',
    'Saving Private Ryan', 'Schindler\'s List', 'The Pianist',
    'Gladiator Returns', 'Braveheart Legacy', 'The Patriot',
    'Apollo 13 Mission', 'Cast Away Island'
  ];

  for (int i = 0; i < 30; i++) {
    final status = statuses[random.nextInt(statuses.length)];
    final addedDate = DateTime(2024, 1, 1).add(Duration(days: random.nextInt(365)));

    final movie = MediaItemModel()
      ..itemId = uuid.v4()
      ..type = 'movie'
      ..title = movieTitles[i]
      ..status = status
      ..rating = status == 'done' ? (random.nextDouble() * 2 + 3) : null
      ..genres = [movieGenres[random.nextInt(movieGenres.length)]]
      ..tags = _generateTags(random)
      ..addedDate = addedDate
      ..releaseYear = 2020 + random.nextInt(5)
      ..runtime = random.nextInt(60) + 90 // 90-150 minutes
      ..tmdbRating = random.nextDouble() * 3 + 7; // 7.0-10.0

    movies.add(movie);
  }

  await isar.writeTxn(() async {
    await isar.mediaItemModels.putAll(movies);
  });

  return movies;
}

Future<List<MediaItemModel>> _importTVSeries(Isar isar, Uuid uuid, Random random) async {
  final series = <MediaItemModel>[];
  final genres = ['Drama', 'Comedy', 'Sci-Fi', 'Fantasy', 'Crime', 'Documentary'];
  final statuses = ['done', 'in_progress', 'todo'];
  final tvTitles = [
    'Chronicles of Tomorrow', 'The Detective Files', 'Life in the City',
    'Space Explorers', 'The Family Saga', 'Breaking Bad Habits',
    'Game of Thrones Legacy', 'The Wire Stories', 'The Sopranos',
    'Mad Men Era', 'The Crown Jewels', 'Stranger Things Happen',
    'The Mandalorian', 'The Witcher Tales', 'The Boys Club'
  ];

  for (int i = 0; i < 15; i++) {
    final status = statuses[random.nextInt(statuses.length)];
    final addedDate = DateTime(2024, 1, 1).add(Duration(days: random.nextInt(365)));

    final tvShow = MediaItemModel()
      ..itemId = uuid.v4()
      ..type = 'tv_series'
      ..title = tvTitles[i]
      ..status = status
      ..rating = status == 'done' ? (random.nextDouble() * 2 + 3) : null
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

List<String> _generateTags(Random random) {
  final allTags = ['must-watch', 'recommended', 'award-winner', 'bestseller', 'classic', 'modern', 'trending'];
  final count = random.nextInt(3) + 1;
  return List.generate(count, (_) => allTags[random.nextInt(allTags.length)]).toSet().toList();
}

Future<List<MediaItemModel>> _importVideoGames(Isar isar, Uuid uuid, Random random) async {
  final games = <MediaItemModel>[];
  final genres = ['Action', 'RPG', 'Strategy', 'Adventure', 'Puzzle', 'Sports', 'Simulation'];
  final statuses = ['done', 'in_progress', 'todo'];
  final gameTitles = [
    'Epic Quest Chronicles', 'Battle Royale Legends', 'City Builder Pro',
    'Racing Thunder', 'Puzzle Master Deluxe', 'The Elder Scrolls',
    'The Witcher Adventure', 'Red Dead Redemption', 'God of War',
    'The Last of Us', 'Uncharted Treasures', 'Horizon Zero Dawn',
    'Ghost of Tsushima', 'Spider-Man Miles Morales', 'Ratchet & Clank',
    'Demon\'s Souls', 'Bloodborne', 'Dark Souls', 'Elden Ring', 'Sekiro'
  ];

  for (int i = 0; i < 20; i++) {
    final status = statuses[random.nextInt(statuses.length)];
    final addedDate = DateTime(2024, 1, 1).add(Duration(days: random.nextInt(365)));

    final game = MediaItemModel()
      ..itemId = uuid.v4()
      ..type = 'video_game'
      ..title = gameTitles[i]
      ..status = status
      ..rating = status == 'done' ? (random.nextDouble() * 2 + 3) : null
      ..genres = [genres[random.nextInt(genres.length)]]
      ..tags = _generateTags(random)
      ..addedDate = addedDate;

    games.add(game);
  }

  await isar.writeTxn(() async {
    await isar.mediaItemModels.putAll(games);
  });

  return games;
}

Future<List<MediaItemModel>> _importAudiobooks(Isar isar, Uuid uuid, Random random) async {
  final audiobooks = <MediaItemModel>[];
  final genres = ['Fiction', 'Non-Fiction', 'Mystery', 'Self-Help', 'Biography'];
  final narrators = ['John Smith', 'Emma Watson', 'Morgan Freeman', 'Scarlett Johansson', 'David Attenborough'];
  final statuses = ['done', 'in_progress', 'todo'];
  final audiobookTitles = [
    'The Great Gatsby', 'To Kill a Mockingbird', '1984', 'Pride and Prejudice',
    'The Catcher in the Rye', 'Brave New World', 'Animal Farm',
    'Lord of the Flies', 'The Hobbit', 'Fahrenheit 451'
  ];

  for (int i = 0; i < 10; i++) {
    final status = statuses[random.nextInt(statuses.length)];
    final addedDate = DateTime(2024, 1, 1).add(Duration(days: random.nextInt(365)));

    final audiobook = MediaItemModel()
      ..itemId = uuid.v4()
      ..type = 'audiobook'
      ..title = audiobookTitles[i]
      ..narrator = narrators[random.nextInt(narrators.length)]
      ..status = status
      ..rating = status == 'done' ? (random.nextDouble() * 2 + 3) : null
      ..categories = [genres[random.nextInt(genres.length)]]
      ..tags = _generateTags(random)
      ..addedDate = addedDate
      ..durationSeconds = (random.nextInt(600) + 180) * 60; // 3-13 hours

    audiobooks.add(audiobook);
  }

  await isar.writeTxn(() async {
    await isar.mediaItemModels.putAll(audiobooks);
  });

  return audiobooks;
}

Future<List<ReadingSessionModel>> _importReadingSessions(Isar isar, Uuid uuid, Random random, List<MediaItemModel> books) async {
  final sessions = <ReadingSessionModel>[];

  // Generate sessions for books that are done or in progress
  final activeBooks = books.where((b) => b.status == 'done' || b.status == 'in_progress').take(20).toList();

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

Future<List<ReviewModel>> _importReviews(Isar isar, Uuid uuid, Random random, List<MediaItemModel> items) async {
  final reviews = <ReviewModel>[];
  final reviewTexts = [
    'Absolutely loved it! A masterpiece that exceeded all expectations.',
    'Great experience, highly recommended to everyone.',
    'Good but could be better. Had some pacing issues.',
    'Not my favorite, but worth checking out if you like the genre.',
    'Amazing from start to finish! Could not put it down.',
    'A thought-provoking journey that stayed with me.',
    'Entertaining and well-crafted. Solid 4 stars.',
    'Exceeded my expectations. Highly engaging!',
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
        ..createdAt = item.addedDate.add(Duration(days: random.nextInt(30)))
        ..updatedAt = item.addedDate.add(Duration(days: random.nextInt(30)));

      reviews.add(review);
    }
  }

  await isar.writeTxn(() async {
    await isar.reviewModels.putAll(reviews);
  });

  return reviews;
}

Future<List<QuoteModel>> _importQuotes(Isar isar, Uuid uuid, Random random, List<MediaItemModel> books) async {
  final quotes = <QuoteModel>[];
  final quoteTexts = [
    'The only way to do great work is to love what you do.',
    'In the end, we only regret the chances we didn\'t take.',
    'Life is what happens when you\'re busy making other plans.',
    'The future belongs to those who believe in the beauty of their dreams.',
    'It is never too late to be what you might have been.',
    'To be yourself in a world that is constantly trying to make you something else is the greatest accomplishment.',
    'The only impossible journey is the one you never begin.',
    'Success is not final, failure is not fatal: it is the courage to continue that counts.',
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
        ..pageNumber = '${random.nextInt(300) + 1}'
        ..createdAt = book.addedDate.add(Duration(days: random.nextInt(10)));

      quotes.add(quote);
    }
  }

  await isar.writeTxn(() async {
    await isar.quoteModels.putAll(quotes);
  });

  return quotes;
}

Future<List<SeriesModel>> _importSeries(Isar isar, Uuid uuid, Random random, List<MediaItemModel> books) async {
  final seriesData = <SeriesModel>[];
  final seriesNames = [
    'The Chronicles Trilogy',
    'Mystery Detective Series',
    'Epic Fantasy Saga',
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

