import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/catalogue/book.dart';
import 'package:reading_tracker/features/catalogue/book_repository.dart';
import 'package:reading_tracker/features/catalogue/catalogue_model.dart';
import 'package:reading_tracker/features/catalogue/fake_book_repository.dart';

class _Pending extends FakeBookRepository {
  final pending = Completer<BookPage>();
  @override
  Future<BookPage> search(String q) =>
      q == 'slow' ? pending.future : super.search(q);
}

void main() {
  test('publishes only matching books', () async {
    final m = CatalogueModel(FakeBookRepository());
    await m.load('Hobbit');
    expect(m.items.single.title, 'The Hobbit');
    expect(m.loading, isFalse);
  });
  test('preserves offline error for Retry', () async {
    final m = CatalogueModel(FakeBookRepository(fail: true));
    await m.load();
    expect(m.error, isA<NoConnectionException>());
  });
  test('a late search cannot replace a newer one', () async {
    final repo = _Pending();
    final m = CatalogueModel(repo);
    final late = m.load('slow');
    await m.load('Hobbit');
    repo.pending.complete((items: <Book>[], stale: false));
    await late;
    expect(m.items.single.title, 'The Hobbit');
  });
  test('an old session ignores an in-flight request after disposal', () async {
    final repo = _Pending();
    final m = CatalogueModel(repo);
    final late = m.load('slow');
    m.dispose();
    repo.pending.complete((items: FakeBookRepository.books, stale: false));
    await late;
    expect(m.items, isEmpty);
  });
}
