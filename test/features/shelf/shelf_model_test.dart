import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/shelf/fake_shelf_repository.dart';
import 'package:reading_tracker/features/shelf/shelf_model.dart';

import 'shelf_entry_test.dart' show draft;

void main() {
  test(
    'server assigns an id; editing, filtering and deleting use the saved entry',
    () async {
      final repo = FakeShelfRepository();
      final m = ShelfModel(repo);
      await repo.create(draft);
      await m.load();
      final id = m.items.single.id!;
      await m.save(m.items.single.copyWith(status: 'Finished'));
      expect(m.filtered('Reading'), isEmpty);
      expect(m.filtered('Finished').single.finished, isTrue);
      await m.remove(id);
      expect(m.items, isEmpty);
      expect(await repo.getAll(), isEmpty);
    },
  );
  test(
    'failed deletion retains the entry; failed load exposes NoConnection',
    () async {
      final repo = FakeShelfRepository();
      final m = ShelfModel(repo);
      final item = await m.save(draft);
      repo.fail = true;
      await expectLater(
        m.remove(item!.id!),
        throwsA(isA<NoConnectionException>()),
      );
      expect(m.items, hasLength(1));
      await m.load();
      expect(m.error, isA<NoConnectionException>());
      expect(m.busy, isFalse);
    },
  );
  test('a double save only sends one create', () async {
    final repo = FakeShelfRepository();
    final m = ShelfModel(repo);
    final first = m.save(draft);
    expect(await m.save(draft), isNull);
    await first;
    expect(await repo.getAll(), hasLength(1));
  });
}
