import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_repository.dart';
import 'edition.dart';

class FakeBookRepository implements BookRepository {
  @override
  void close() {}
  FakeBookRepository({this.fail = false});
  bool fail;
  static const books = [
    Book(
      key: '/works/OL27482W',
      title: 'The Hobbit',
      author: 'J. R. R. Tolkien',
      year: 1937,
      edition: Edition(key: '/books/OL51709286M', title: 'The Hobbit'),
    ),
    Book(
      key: '/works/OL262758W',
      title: 'The Left Hand of Darkness',
      author: 'Ursula K. Le Guin',
      year: 1969,
    ),
  ];
  @override
  Future<BookPage> search(String query) async {
    if (fail) throw const NoConnectionException();
    final term = query.trim().toLowerCase();
    return (
      items: books
          .where(
            (b) =>
                term.isEmpty ||
                '${b.title} ${b.author}'.toLowerCase().contains(term),
          )
          .toList(),
      stale: false,
    );
  }
}
