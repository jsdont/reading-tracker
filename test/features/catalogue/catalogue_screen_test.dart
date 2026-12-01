import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/catalogue/catalogue_model.dart';
import 'package:reading_tracker/features/catalogue/catalogue_screen.dart';
import 'package:reading_tracker/features/catalogue/fake_book_repository.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';

void main() {
  testWidgets(
    'catalogue Retry recovers from offline and uses a grid at 600px',
    (tester) async {
      final repo = FakeBookRepository(fail: true);
      final model = CatalogueModel(repo);
      await model.load();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: model),
            ChangeNotifierProvider(
              create: (_) => ShelfModel(FakeShelfRepository()),
            ),
          ],
          child: const MaterialApp(home: CatalogueScreen()),
        ),
      );
      expect(find.text('No connection'), findsOneWidget);
      repo.fail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('The Hobbit'), findsOneWidget);
      expect(find.byType(GridView), findsOneWidget);
      await tester.binding.setSurfaceSize(const Size(390, 750));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pump();
      expect(find.byType(GridView), findsNothing);
    },
  );
}
