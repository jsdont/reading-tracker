import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:reading_tracker/features/account/account_model.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';
import 'package:reading_tracker/features/shelf/shelf_screen.dart';

import '../account/account_model_test.dart' show MemorySession;
import 'shelf_entry_test.dart' show draft;

void main() {
  testWidgets('shelf Retry recovers, and removal requires confirmation', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final account = AccountModel(
      await SharedPreferences.getInstance(),
      MemorySession(),
      signedIn: true,
    );
    final repo = FakeShelfRepository();
    await repo.create(draft);
    repo.fail = true;
    final model = ShelfModel(repo);
    await model.load();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: model),
          ChangeNotifierProvider.value(value: account),
        ],
        child: const MaterialApp(home: ShelfScreen()),
      ),
    );
    expect(find.text('No connection'), findsOneWidget);
    repo.fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text(draft.title), findsOneWidget);
    await tester.tap(find.byTooltip('Remove ${draft.title}'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep'));
    await tester.pumpAndSettle();
    expect(model.items, hasLength(1));
    await tester.tap(find.byTooltip('Remove ${draft.title}'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Browse catalogue'), findsOneWidget);
  });
}
