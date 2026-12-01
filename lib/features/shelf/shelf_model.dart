import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

class ShelfModel extends ChangeNotifier {
  ShelfModel(this._repo);
  final ShelfRepository _repo;
  List<ShelfEntry> items = const [];
  bool loading = false, writing = false, _closed = false;
  bool get busy => loading || writing;
  ApiException? error;
  List<ShelfEntry> filtered(String filter) => filter == 'All'
      ? items
      : items.where((entry) => entry.status == filter).toList();
  Future<void> load() async {
    if (busy || _closed) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repo.getAll();
      if (!_closed) items = result;
    } on ApiException catch (e) {
      if (!_closed) error = e;
    } finally {
      loading = false;
      if (!_closed) notifyListeners();
    }
  }

  Future<ShelfEntry?> save(ShelfEntry draft) async {
    if (busy || _closed) return null;
    writing = true;
    notifyListeners();
    try {
      final saved = draft.id == null
          ? await _repo.create(draft)
          : await _repo.update(draft);
      if (_closed) return null;
      items = [saved, ...items.where((entry) => entry.id != saved.id)];
      error = null;
      return saved;
    } finally {
      writing = false;
      if (!_closed) notifyListeners();
    }
  }

  Future<void> remove(String id) async {
    if (busy || _closed) return;
    writing = true;
    notifyListeners();
    try {
      await _repo.delete(id);
      if (!_closed) items = items.where((entry) => entry.id != id).toList();
    } finally {
      writing = false;
      if (!_closed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}
