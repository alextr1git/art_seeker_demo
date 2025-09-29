import 'package:art_seeker/app.dart';
import 'package:art_seeker/di/app_di.dart';
import 'package:art_seeker/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Search flow', () {
    testWidgets(
        'open app → search Van Gogh → results → ensure history contains Van Gogh',
        (WidgetTester tester) async {
      // Launch app

      AppDI.initDependencies();
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Go to search page
      expect(find.text('Continue'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Focus search bar to open view
      final Finder searchBar = find.byType(SearchBar);
      expect(searchBar, findsOneWidget);
      await tester.tap(searchBar);
      await tester.pumpAndSettle();

      // Enter query
      const String query = 'Van Gogh';
      await tester.enterText(find.byType(EditableText).first, query);
      await tester.pump();

      // Give debounce + network some time
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Expect some results (a ListTile in success list)
      expect(find.byType(ListTile), findsWidgets);

      // Unfocus then refocus search bar to record suggestion
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await tester.tap(searchBar);
      await tester.pumpAndSettle();

      // Open suggestions view explicitly (tap again to ensure open)
      await tester.tap(searchBar);
      await tester.pumpAndSettle();

      // Verify suggestions contain the query text (history)
      expect(find.textContaining('Van Gogh', findRichText: true), findsWidgets);
    });
  });
}
