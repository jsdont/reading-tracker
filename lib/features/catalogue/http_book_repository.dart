import 'package:flutter/foundation.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/api/json_field.dart';
import '../../core/storage/catalogue_cache.dart';
import 'book.dart';
import 'book_repository.dart';

class HttpBookRepository implements BookRepository {
  HttpBookRepository(this._api, this._cache);
  final ApiClient _api;
  final CatalogueCache _cache;
  int _searchNumber = 0;
  Future<void> _pendingWrite = Future.value();
  @override
  void close() => _api.close();
  @override
  Future<BookPage> search(String query) async {
    final number = ++_searchNumber;
    try {
      final data = await _api.get(
        '/search.json',
        query: {
          'q': query.isEmpty ? 'subject:fiction' : query,
          'limit': '20',
          'fields': 'key,title,author_name,first_publish_year,editions,editions.key,editions.title',
        },
      );
      if (data is! Map<String, dynamic>) {
        throw const FormatException('response: expected an object');
      }
      final books = _parse(field<List>(data, 'docs'));
      _pendingWrite = _pendingWrite.then((_) async {
        if (number != _searchNumber) return;
        try {
          await _cache.save(query, books.map((b) => b.toJson()).toList());
        } on Exception {
          if (kDebugMode) debugPrint('Catalogue cache unavailable for writing');
        }
      });
      await _pendingWrite;
      return (items: books, stale: false);
    } on NoConnectionException {
      try {
        final saved = await _cache.read(query);
        if (saved != null) return (items: _parse(saved), stale: true);
      } on Exception {
        if (kDebugMode) debugPrint('Catalogue cache unavailable for reading');
      }
      rethrow;
    } on FormatException catch (e) {
      throw BadResponseException('books: ${e.message}');
    }
  }

  List<Book> _parse(List data) => [
    for (final item in data)
      if (item is Map<String, dynamic>)
        Book.fromJson(item)
      else
        throw const FormatException('docs: expected a book'),
  ];
}
