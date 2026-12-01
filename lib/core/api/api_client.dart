import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(this._client, {required this.host, this.store});
  factory ApiClient.network({required String host, SecureStore? store}) =>
      ApiClient(http.Client(), host: host, store: store);
  final http.Client _client;
  final String host;
  final SecureStore? store;

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query, expected: const {200});
  Future<dynamic> create(String path, Map<String, dynamic> body) =>
      _send('POST', path, body: body, expected: const {201});
  Future<dynamic> update(String path, Map<String, dynamic> body) =>
      _send('PUT', path, body: body, expected: const {200});
  Future<void> delete(String path) async {
    await _send('DELETE', path, expected: const {200, 204});
  }

  Future<dynamic> _send(
    String method,
    String path, {
    required Set<int> expected,
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    if (host.isEmpty) {
      throw const BadResponseException(
        'Configure your HTTPS shelf host at sign-in.',
      );
    }
    final uri = kDebugMode && host == '10.0.2.2:3000'
        ? Uri.http(host, path, query)
        : Uri.https(host, path, query);
    final request = http.Request(method, uri)
      ..headers['Accept'] = 'application/json';
    String? token;
    try {
      token = await store?.readToken();
    } on PlatformException {
      throw const UnauthorizedException();
    }
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }
    final timer = Stopwatch()..start();
    int? status;
    try {
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 10));
      status = response.statusCode;
      _check(status, expected);
      if (method == 'DELETE') return null;
      return _decode(response);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    } finally {
      if (kDebugMode) {
        log(
          '$method $path ${status ?? 'offline'} ${timer.elapsedMilliseconds} ms',
          name: 'api',
        );
      }
    }
  }

  void _check(int status, Set<int> expected) {
    if (expected.contains(status)) return;
    if (status == 401) throw const UnauthorizedException();
    if (status == 404) throw const NotFoundException();
    if (status >= 500) throw ServerException(status);
    throw BadResponseException('HTTP $status');
  }

  dynamic _decode(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException catch (error) {
      throw BadResponseException(error.message);
    }
  }

  void close() => _client.close();
}
