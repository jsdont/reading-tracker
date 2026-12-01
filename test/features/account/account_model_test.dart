import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:reading_tracker/core/api/api_exception.dart';
import 'package:reading_tracker/core/storage/secure_store.dart';
import 'package:reading_tracker/features/account/account_model.dart';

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test(
    'restores sign-in and preferences, sign-out clears only the session',
    () async {
      final prefs = await SharedPreferences.getInstance();
      final store = MemorySession();
      final model = AccountModel(prefs, store, signedIn: false);
      await model.signIn('reader@example.org', 'readbooks', '');
      await model.setDark(true);
      await model.setFilter('Reading');
      final again = AccountModel(prefs, store, signedIn: store.active);
      expect(
        (again.signedIn, again.dark, again.filter),
        (true, true, 'Reading'),
      );
      await again.signOut();
      expect((store.active, again.signedIn, again.dark), (false, false, true));
    },
  );
  test('rejected credentials do not open a session', () async {
    final store = MemorySession();
    final model = AccountModel(
      await SharedPreferences.getInstance(),
      store,
      signedIn: false,
    );
    await expectLater(
      model.signIn('reader@example.org', 'incorrect', ''),
      throwsA(isA<UnauthorizedException>()),
    );
    expect((model.busy, store.active), (false, false));
  });
  test(
    'a failed session write leaves the account signed out and retry enabled',
    () async {
      final model = AccountModel(
        await SharedPreferences.getInstance(),
        MemorySession()..fail = true,
        signedIn: false,
      );
      await expectLater(
        model.signIn('reader@example.org', 'readbooks', ''),
        throwsA(isA<NoConnectionException>()),
      );
      expect((model.signedIn, model.busy), (false, false));
    },
  );
}
