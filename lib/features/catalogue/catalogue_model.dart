import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_repository.dart';

class CatalogueModel extends ChangeNotifier {
  CatalogueModel(this._repo);
  final BookRepository _repo;
  List<Book> items = const [];
  ApiException? error;
  String query = '';
  bool loading = false, stale = false;
  int _generation = 0;
  Future<void> load([String? search]) async {
    final term = (search ?? query).trim();
    if (loading && query == term) return;
    final ticket = ++_generation;
    query = term;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final page = await _repo.search(query);
      if (ticket != _generation) return;
      items = page.items;
      stale = page.stale;
    } on ApiException catch (e) {
      if (ticket != _generation) return;
      error = e;
      stale = false;
    } finally {
      if (ticket == _generation) {
        loading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _generation++;
    super.dispose();
  }
}
