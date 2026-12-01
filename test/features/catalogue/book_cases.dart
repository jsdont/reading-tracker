import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/catalogue/book.dart';
import 'package:reading_tracker/features/catalogue/edition.dart';
import 'package:reading_tracker/features/catalogue/fake_book_repository.dart';

void main() {
  final book = FakeBookRepository.books.first;
  test('book round-trips a nested edition and converts numeric years', () {
    final decoded = Book.fromJson({
      ...book.toJson(),
      'first_publish_year': 1937.0,
    });
    expect(decoded.toJson(), book.toJson());
    expect(decoded.edition?.title, 'The Hobbit');
  });
  test('book rejects a string year and its error names the field', () {
    expect(
      () => Book.fromJson({...book.toJson(), 'first_publish_year': '1937'}),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'field',
          contains('first_publish_year'),
        ),
      ),
    );
  });
  test('missing optional fields round-trip without inventing an edition', () {
    final item = Book.fromJson({'key': '/works/1', 'title': 'Unknown'});
    expect(Book.fromJson(item.toJson()).edition, isNull);
    expect((item.author, item.year), (null, null));
  });
  test('edition round-trips', () {
    final json = book.edition!.toJson();
    expect(Edition.fromJson(json).toJson(), json);
  });
  test('edition rejects a numeric title', () {
    expect(
      () => Edition.fromJson({'key': '/books/1', 'title': 7}),
      throwsFormatException,
    );
  });
}
