import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/storage/secure_store.dart';

class MemorySession extends Fake implements SecureStore {
  bool active = false, fail = false;
  @override
  Future<void> startSession() async {
    if (fail) throw const NoConnectionException();
    active = true;
  }

  @override
  Future<void> clear() async {
    active = false;
  }
}
