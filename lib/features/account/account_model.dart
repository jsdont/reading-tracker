import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/api/api_exception.dart';
import '../../core/env.dart';
import '../../core/storage/secure_store.dart';

class AccountModel extends ChangeNotifier {
  AccountModel(this._prefs, this._store, {required this.signedIn});
  final SharedPreferences _prefs;
  final SecureStore _store;
  bool signedIn, busy = false;
  bool get dark => _prefs.getBool('dark') ?? false;
  String get filter => _prefs.getString('filter') ?? 'All';
  String get shelfHost => _prefs.getString('shelfHost') ?? Env.shelfHost;

  Future<void> signIn(String email, String password, String host) async {
    if (busy) return;
    busy = true;
    notifyListeners();
    try {
      if (email.trim().toLowerCase() != 'reader@example.org' ||
          password != 'readbooks') {
        throw const UnauthorizedException();
      }
      if (!await _prefs.setString('shelfHost', host)) {
        throw const BadResponseException('Could not save the shelf address');
      }
      await _store.startSession();
      signedIn = true;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    if (busy) return;
    busy = true;
    notifyListeners();
    try {
      await _store.clear();
      signedIn = false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> setDark(bool value) async {
    if (!await _prefs.setBool('dark', value)) {
      throw StateError('Could not save dark mode');
    }
    notifyListeners();
  }

  Future<void> setFilter(String value) async {
    if (!await _prefs.setString('filter', value)) {
      throw StateError('Could not save filter');
    }
    notifyListeners();
  }
}
