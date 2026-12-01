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

  Future<List<dynamic>?> read(String query) async {
    final file = File('${(await directory()).path}/books.json');
    if (!await file.exists()) return null;
    final data = jsonDecode(await file.readAsString());
    if (data case {'query': final String saved, 'books': final List books}
        when saved == query) {
      return books;
    }
    return null;
  }
}
