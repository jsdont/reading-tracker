import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/features/shelf/http_shelf_repository.dart';

import 'shelf_entry_test.dart' show draft;

void main() {
  test(
    'all five CRUD calls consume server responses including a bodyless delete',
    () async {
      final methods = <String>[];
      final saved = draft.copyWith(id: '27', title: 'Server title').toJson();
      final repo = HttpShelfRepository(
        ApiClient(
          MockClient((r) async {
            methods.add('${r.method} ${r.url.path}');
            if (r.method == 'DELETE') return http.Response('', 204);
            if (r.method == 'POST' || r.method == 'PUT') {
              expect(r.headers['content-type'], contains('application/json'));
            }
            return http.Response(
              jsonEncode(
                r.method == 'GET' && r.url.path == '/entries' ? [saved] : saved,
              ),
              r.method == 'POST' ? 201 : 200,
            );
          }),
          host: 'example.org',
        ),
      );
      expect(await repo.getAll(), hasLength(1));
      final item = await repo.create(draft);
      expect(item.title, 'Server title');
      await repo.getById(item.id!);
      await repo.update(item);
      await repo.delete(item.id!);
      expect(methods, [
        'GET /entries',
        'POST /entries',
        'GET /entries/27',
        'PUT /entries/27',
        'DELETE /entries/27',
      ]);
    },
  );
  test('bad shelf data names the resource and field', () async {
    final repo = HttpShelfRepository(
      ApiClient(
        MockClient(
          (_) async => http.Response(
            jsonEncode({...draft.toJson(), 'pagesRead': 'x'}),
            200,
          ),
        ),
        host: 'example.org',
      ),
    );
    await expectLater(
      repo.getById('1'),
      throwsA(
        isA<BadResponseException>().having(
          (e) => e.detail,
          'field',
          contains('entries: pagesRead'),
        ),
      ),
    );
  });
}
