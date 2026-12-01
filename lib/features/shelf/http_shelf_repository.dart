import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'shelf_entry.dart';
import 'shelf_repository.dart';

class HttpShelfRepository implements ShelfRepository {
  HttpShelfRepository(this._api);
  final ApiClient _api;
  @override
  void close() => _api.close();
  String _path(String id) => '/entries/${Uri.encodeComponent(id)}';
  ShelfEntry _parse(dynamic value) {
    if (value is! Map<String, dynamic>) {
      throw const BadResponseException('entries: expected an object');
    }
    try {
      final entry = ShelfEntry.fromJson(value);
      if (entry.id == null) {
        throw const FormatException('id: missing from saved entry');
      }
      return entry;
    } on FormatException catch (e) {
      throw BadResponseException('entries: ${e.message}');
    }
  }

  @override
  Future<List<ShelfEntry>> getAll() async {
    final data = await _api.get('/entries');
    if (data is! List) {
      throw const BadResponseException('entries: expected a list');
    }
    return data.map(_parse).toList();
  }

  @override
  Future<ShelfEntry> getById(String id) async =>
      _parse(await _api.get(_path(id)));
  @override
  Future<ShelfEntry> create(ShelfEntry draft) async =>
      _parse(await _api.create('/entries', draft.toJson()..remove('id')));
  @override
  Future<ShelfEntry> update(ShelfEntry entry) async =>
      _parse(await _api.update(_path(entry.id!), entry.toJson()));
  @override
  Future<void> delete(String id) => _api.delete(_path(id));
}
