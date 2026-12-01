import '../../core/api/api_exception.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

class FakeShelfRepository implements ShelfRepository {
  @override
  void close() {}
  FakeShelfRepository({this.fail = false});
  bool fail;
  final _entries = <String, ShelfEntry>{};
  int _next = 1;
  void _check() {
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<List<ShelfEntry>> getAll() async {
    _check();
    return List.unmodifiable(_entries.values);
  }

  @override
  Future<ShelfEntry> getById(String id) async {
    _check();
    return _entries[id] ?? (throw const NotFoundException());
  }

  @override
  Future<ShelfEntry> create(ShelfEntry draft) async {
    _check();
    final id = '${_next++}';
    return _entries[id] = draft.copyWith(id: id);
  }

  @override
  Future<ShelfEntry> update(ShelfEntry entry) async {
    final id = entry.id!;
    await getById(id);
    return _entries[id] = entry;
  }

  @override
  Future<void> delete(String id) async {
    await getById(id);
    _entries.remove(id);
  }
}
