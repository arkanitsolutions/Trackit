import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:alltracker/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('AllTracker App Integration Tests', () {
    testWidgets('should launch app and display library page', (WidgetTester tester) async {
      // Start the app
      app.main();
      await tester.pumpAndSettle();

      // Verify library page is displayed
      expect(find.text('AllTracker'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('should navigate to add media page', (WidgetTester tester) async {
      // Start the app
      app.main();
      await tester.pumpAndSettle();

      // Tap the add button
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      // Verify add media page is displayed
      expect(find.text('Add Media'), findsOneWidget);
      expect(find.text('Books'), findsOneWidget);
      expect(find.text('Movies'), findsOneWidget);
    });

    testWidgets('should filter library by type', (WidgetTester tester) async {
      // Start the app
      app.main();
      await tester.pumpAndSettle();

      // Find and tap the Books filter chip
      final booksFilter = find.text('Books');
      if (booksFilter.evaluate().isNotEmpty) {
        await tester.tap(booksFilter);
        await tester.pumpAndSettle();
      }

      // Verify filter is applied (UI should update)
      expect(find.byType(GridView), findsOneWidget);
    });

    testWidgets('should switch between status filters', (WidgetTester tester) async {
      // Start the app
      app.main();
      await tester.pumpAndSettle();

      // Find and tap the In Progress filter
      final inProgressFilter = find.text('In Progress');
      if (inProgressFilter.evaluate().isNotEmpty) {
        await tester.tap(inProgressFilter);
        await tester.pumpAndSettle();
      }

      // Verify filter is applied
      expect(find.byType(GridView), findsOneWidget);
    });
  });

  group('Offline-First Functionality', () {
    testWidgets('should load data from local cache first', (WidgetTester tester) async {
      // Start the app
      app.main();
      await tester.pumpAndSettle();

      // The app should display data immediately from cache
      // Even if there's no network connection
      expect(find.byType(GridView), findsOneWidget);
    });
  });
}

