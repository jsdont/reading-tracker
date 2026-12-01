import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/storage/catalogue_cache.dart';
import 'package:reading_tracker/features/catalogue/fake_book_repository.dart';
import 'package:reading_tracker/features/catalogue/http_book_repository.dart';

class _MemoryCache extends Fake implements CatalogueCache {
  final values = <String, List<Map<String, dynamic>>>{};
  @override
  Future<void> save(String q, List<Map<String, dynamic>> books) async {
    values[q] = books;
  }

  @override
  Future<List<dynamic>?> read(String q) async => values[q];
}

void main() {
  test('a slow old search cannot overwrite the offline snapshot', () async {
    final slow = Completer<http.Response>();
    final started = Completer<void>();
    final cache = _MemoryCache();
    final good = http.Response(
      jsonEncode({
        'docs': [FakeBookRepository.books.first.toJson()],
      }),
      200,
    );
    final api = ApiClient(
      MockClient((r) async {
        if (r.url.queryParameters['q'] == 'slow') {
          started.complete();
          return slow.future;
        }
        return good;
      }),
      host: 'example.org',
    );
    final repo = HttpBookRepository(api, cache);
    final old = repo.search('slow');
    await started.future;
    await repo.search('Hobbit');
    slow.complete(good);
    await old;
    expect(cache.values.keys, ['Hobbit']);
  });
  test(
    'queries Open Library and falls back only to matching cached results',
    () async {
      var down = false;
      final repo = HttpBookRepository(
        ApiClient(
          MockClient((r) async {
            if (down) throw const SocketException('down');
            expect(r.url.path, '/search.json');
            expect(r.url.queryParameters['q'], 'Hobbit');
            return http.Response(
              jsonEncode({
                'docs': [FakeBookRepository.books.first.toJson()],
              }),
              200,
            );
          }),
          host: 'openlibrary.org',
        ),
        _MemoryCache(),
      );
      expect((await repo.search('Hobbit')).stale, isFalse);
      down = true;
      expect((await repo.search('Hobbit')).stale, isTrue);
      await expectLater(
        repo.search('Other'),
        throwsA(isA<NoConnectionException>()),
      );
    },
  );
  test('the planted wrong year is mapped to books and its field', () async {
    final json = {
      ...FakeBookRepository.books.first.toJson(),
      'first_publish_year': '1937',
    };
    final repo = HttpBookRepository(
      ApiClient(
        MockClient(
          (_) async => http.Response(
            jsonEncode({
              'docs': [json],
            }),
            200,
          ),
        ),
        host: 'example.org',
      ),
      _MemoryCache(),
    );
    await expectLater(
      repo.search('Hobbit'),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'field',
          contains('books: first_publish_year'),
        ),
      ),
    );
  });
}
