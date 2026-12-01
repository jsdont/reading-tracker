import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:reading_tracker/core/storage/catalogue_cache.dart';

void main() {
  test('a fresh instance restores the last good query and never passes it off as a different search', () async {
    final directory = await Directory.systemTemp.createTemp(
      'reading-cache-test-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final cache = CatalogueCache(directory: () async => directory);
    expect(await cache.lastQuery(), '');
    await cache.save('Hobbit', [
      {'title': 'The Hobbit'},
    ]);
    final restarted = CatalogueCache(directory: () async => directory);
    expect(await restarted.lastQuery(), 'Hobbit');
    expect(await restarted.read('Other'), isNull);
    expect((await restarted.read('Hobbit'))?.single['title'], 'The Hobbit');
    await File('${directory.path}/books.json').writeAsString('{');
    expect(await restarted.lastQuery(), '');
  });
}
