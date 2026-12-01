import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:reading_tracker/features/shelf/entry_form_screen.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';

import 'shelf_entry_test.dart' show draft;

void main() {
  testWidgets(
    'clean back, dirty discard prompt, and save returns the server id',
    (tester) async {
      ShelfEntry? result;
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => ShelfModel(FakeShelfRepository()),
          child: MaterialApp(
            home: Builder(
              builder: (c) => Scaffold(
                body: TextButton(
                  child: const Text('Open form'),
                  onPressed: () async {
                    result = await Navigator.push<ShelfEntry>(
                      c,
                      MaterialPageRoute<ShelfEntry>(
                        builder: (_) => EntryFormScreen(entry: draft),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );
      Future<void> open() async {
        await tester.tap(find.text('Open form'));
        await tester.pumpAndSettle();
      }

      await open();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsNothing);
      await open();
      await tester.enterText(find.byType(TextFormField).first, 'New title');
      await tester.pump();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Discard changes?'), findsOneWidget);
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Open form'), findsOneWidget);
      expect((result?.title, result?.id), ('New title', '1'));
    },
  );
}
