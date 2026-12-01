import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/catalogue/book.dart';
import 'package:reading_tracker/features/catalogue/book_repository.dart';
import 'package:reading_tracker/features/catalogue/catalogue_model.dart';
import 'package:reading_tracker/features/catalogue/fake_book_repository.dart';

class BrokenWire extends FakeBookRepository {
  @override
  Future<BookPage> search(String query) async {
    await Future<void>.value();
    final json = {
      ...FakeBookRepository.books.first.toJson(),
      'first_publish_year': '1937',
    };
    return (items: <Book>[Book.fromJson(json)], stale: false);
  }
}

void main() => test('read the unmapped year trace', () async {
  try {
    await CatalogueModel(BrokenWire()).load();
    fail('Expected the bad year to throw');
  } on FormatException catch (error, trace) {
    debugPrint('TRACE-BEGIN\n$error\n$trace\nTRACE-END');
  }
});
