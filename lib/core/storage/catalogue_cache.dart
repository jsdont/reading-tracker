import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class CatalogueCache {
  CatalogueCache({this.directory = getApplicationDocumentsDirectory});
  final Future<Directory> Function() directory;

  Future<void> save(String query, List<Map<String, dynamic>> books) async {
    final root = await directory();
    final staging = await root.createTemp('books-');
    try {
      final file = File('${staging.path}/books.json');
      await file.writeAsString(
        jsonEncode({'query': query, 'books': books}),
        flush: true,
      );
      await file.rename('${root.path}/books.json');
    } finally {
      await staging.delete(recursive: true);
    }
  }

  Future<dynamic> _snapshot() async {
    final file = File('${(await directory()).path}/books.json');
    if (!await file.exists()) return null;
    return jsonDecode(await file.readAsString());
  }

  Future<String> lastQuery() async {
    try {
      if (await _snapshot() case {
        'query': final String query,
        'books': List(),
      }) {
        return query;
      }
    } on Exception {
      return '';
    }
    return '';
  }

  Future<List<dynamic>?> read(String query) async {
    final data = await _snapshot();
    if (data case {'query': final String saved, 'books': final List books}
        when saved == query) {
      return books;
    }
    return null;
  }
}
