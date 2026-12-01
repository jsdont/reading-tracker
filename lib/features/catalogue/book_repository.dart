import 'book.dart';

typedef BookPage = ({List<Book> items, bool stale});

abstract interface class BookRepository {
  Future<BookPage> search(String query);
  void close();
}
