// Run the fast data/state suites in one VM. Widget suites keep their own entry points.
import 'package:flutter_test/flutter_test.dart';

import 'core/api/api_client_cases.dart' as api;
import 'core/storage/catalogue_cache_cases.dart' as cache;
import 'features/account/account_model_cases.dart' as account;
import 'features/catalogue/book_cases.dart' as books;
import 'features/catalogue/book_repository_cases.dart' as search;
import 'features/catalogue/catalogue_model_cases.dart' as catalogue;
import 'features/shelf/shelf_entry_cases.dart' as entries;
import 'features/shelf/shelf_model_cases.dart' as shelf;
import 'features/shelf/shelf_repository_cases.dart' as crud;

void main() {
  group('API client', api.main);
  group('Documents cache', cache.main);
  group('Account', account.main);
  group('Book and edition', books.main);
  group('Search repository', search.main);
  group('Catalogue state', catalogue.main);
  group('Shelf entries', entries.main);
  group('Shelf state', shelf.main);
  group('Shelf HTTP', crud.main);
}
