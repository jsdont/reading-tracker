import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:reading_tracker/core/api/api_client.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/storage/secure_store.dart';

class _Store extends Fake implements SecureStore {
  @override
  Future<String?> readToken() async => 'test-only';
}

void main() {
  ApiClient api(MockClientHandler reply, {SecureStore? store}) =>
      ApiClient(MockClient(reply), host: 'example.org', store: store);
  for (final (status, error) in [
    (401, isA<UnauthorizedException>()),
    (404, isA<NotFoundException>()),
    (422, isA<BadResponseException>()),
    (503, isA<ServerException>()),
  ]) {
    test('maps HTTP $status before decoding', () async {
      await expectLater(
        api((_) async => http.Response('unreadable', status)).get('/a'),
        throwsA(error),
      );
    });
  }
  test('SocketException becomes NoConnection', () async {
    await expectLater(
      api((_) async => throw const SocketException('offline')).get('/a'),
      throwsA(isA<NoConnectionException>()),
    );
  });
  testWidgets('times out after ten virtual seconds', (tester) async {
    final result = api((_) => Completer<http.Response>().future).get('/slow');
    final check = expectLater(result, throwsA(isA<NoConnectionException>()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 10));
    await check;
  });
  test('invalid JSON does not escape the API client', () async {
    await expectLater(
      api((_) async => http.Response('{', 200)).get('/a'),
      throwsA(isA<BadResponseException>()),
    );
  });
  test('adds the bearer to the shelf only', () async {
    for (final private in [true, false]) {
      await api((r) async {
        expect(r.headers['Authorization'], private ? 'Bearer test-only' : null);
        expect(r.url.scheme, 'https');
        return http.Response('[]', 200);
      }, store: private ? _Store() : null).get('/entries');
    }
  });
}
