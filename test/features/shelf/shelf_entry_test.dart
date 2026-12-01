import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/features/shelf/shelf_entry.dart';
import 'package:reading_tracker/features/shelf/entry_text_field.dart';

final draft = ShelfEntry(
  workKey: '/works/1',
  title: 'A book',
  status: 'Reading',
  pagesRead: 12,
  goalDate: DateTime(2027, 1, 20),
  review: '',
);
void main() {
  test('shelf entry round-trips numbers, status and date', () {
    final entry = ShelfEntry.fromJson({...draft.toJson(), 'pagesRead': 12.0});
    expect(entry.toJson(), draft.toJson());
    expect(entry.copyWith(status: 'Finished').finished, isTrue);
  });
  test('shelf entry rejects invalid pages and dates', () {
    expect(
      () => ShelfEntry.fromJson({...draft.toJson(), 'pagesRead': '12'}),
      throwsFormatException,
    );
    expect(
      () => ShelfEntry.fromJson({...draft.toJson(), 'goalDate': 'Monday'}),
      throwsFormatException,
    );
  });
  test('pages rule accepts zero and whole numbers only', () {
    expect(validatePages('0'), isNull);
    expect(validatePages(' 12 '), isNull);
    for (final bad in ['-1', '1.2', '']) {
      expect(validatePages(bad), isNotNull);
    }
  });
}
