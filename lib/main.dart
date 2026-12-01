import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/routes.dart';
import 'core/storage/catalogue_cache.dart';
import 'core/storage/secure_store.dart';
import 'features/account/about_screen.dart';
import 'features/account/account_model.dart';
import 'features/account/login_screen.dart';
import 'features/account/settings_screen.dart';
import 'features/catalogue/book.dart';
import 'features/catalogue/book_detail_screen.dart';
import 'features/catalogue/book_repository.dart';
import 'features/catalogue/catalogue_model.dart';
import 'features/catalogue/catalogue_screen.dart';
import 'features/catalogue/fake_book_repository.dart';
import 'features/catalogue/http_book_repository.dart';
import 'features/shelf/entry_form_screen.dart';
import 'features/shelf/fake_shelf_repository.dart';
import 'features/shelf/http_shelf_repository.dart';
import 'features/shelf/shelf_entry.dart';
import 'features/shelf/shelf_model.dart';
import 'features/shelf/shelf_repository.dart';
import 'features/shelf/shelf_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const store = SecureStore();
  final prefs = await SharedPreferences.getInstance();
  final info = await PackageInfo.fromPlatform();
  final cache = CatalogueCache();
  final initialQuery = Env.useFakes ? '' : await cache.lastQuery();
  bool signedIn;
  try {
    signedIn = await store.hasSession();
  } on Exception {
    signedIn = false;
  }
  runApp(
    ChangeNotifierProvider(
      create: (_) => AccountModel(prefs, store, signedIn: signedIn),
      child: ReadingTracker(
        info: info,
        store: store,
        photoPrefs: SharedPreferencesAsync(),
        cache: cache,
        initialQuery: initialQuery,
      ),
    ),
  );
}

class ReadingTracker extends StatelessWidget {
  const ReadingTracker({
    super.key,
    required this.info,
    required this.store,
    required this.photoPrefs,
    required this.cache,
    required this.initialQuery,
  });
  final PackageInfo info;
  final SecureStore store;
  final SharedPreferencesAsync photoPrefs;
  final CatalogueCache cache;
  final String initialQuery;
  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountModel>();
    return MultiProvider(
      key: ValueKey((account.signedIn, account.shelfHost)),
      providers: [
        Provider<BookRepository>(
          dispose: (_, repo) => repo.close(),
          create: (_) => Env.useFakes
              ? FakeBookRepository()
              : HttpBookRepository(ApiClient.network(host: Env.host), cache),
        ),
        Provider<ShelfRepository>(
          dispose: (_, repo) => repo.close(),
          create: (_) => Env.useFakes
              ? FakeShelfRepository()
              : HttpShelfRepository(
                  ApiClient.network(host: account.shelfHost, store: store),
                ),
        ),
        ChangeNotifierProvider(
          create: (c) =>
              CatalogueModel(c.read<BookRepository>())..load(initialQuery),
        ),
        ChangeNotifierProvider(
          create: (c) => ShelfModel(c.read<ShelfRepository>())..load(),
        ),
      ],
      child: MaterialApp(
        title: 'Reading Tracker',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: const Color(0xff253b65)),
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          colorSchemeSeed: const Color(0xff253b65),
        ),
        themeMode: account.dark ? ThemeMode.dark : ThemeMode.light,
        home: account.signedIn
            ? CatalogueScreen(initialQuery: initialQuery)
            : const LoginScreen(),
        routes: {
          Routes.shelf: (_) => const ShelfScreen(),
          Routes.settings: (_) => SettingsScreen(photoPrefs: photoPrefs),
          Routes.about: (_) => AboutScreen(info: info, host: Env.host),
          Routes.detail: (c) => BookDetailScreen(
            book: ModalRoute.of(c)!.settings.arguments as Book,
          ),
        },
        onGenerateRoute: (route) {
          if (route.name != Routes.form) return null;
          final value = route.arguments;
          return MaterialPageRoute<ShelfEntry>(
            settings: route,
            builder: (_) => value is Book
                ? EntryFormScreen(book: value)
                : EntryFormScreen(entry: value as ShelfEntry),
          );
        },
      ),
    );
  }
}
