import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  const SecureStore();
  static const _storage = FlutterSecureStorage();
  Future<String?> readToken() => _storage.read(key: 'session');
  Future<bool> hasSession() async => (await readToken())?.isNotEmpty ?? false;
  // The local mock uses demo sign-in; no password is stored on either side.
  Future<void> startSession() {
    final random = Random.secure();
    final token = base64UrlEncode(
      List.generate(32, (_) => random.nextInt(256)),
    );
    return _storage.write(key: 'session', value: token);
  }

  Future<void> clear() => _storage.delete(key: 'session');
}
