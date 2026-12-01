import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/routes.dart';
import '../shelf/shelf_entry.dart';
import 'book.dart';

class BookDetailScreen extends StatelessWidget {
  const BookDetailScreen({super.key, required this.book});
  final Book book;
  Future<void> _open(BuildContext context) async {
    bool opened;
    try {
      opened = await launchUrl(book.link, mode: LaunchMode.externalApplication);
    } on Exception {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Open Library')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Book details')),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(book.title, style: Theme.of(context).textTheme.headlineSmall),
        ListTile(
          title: Text(book.author ?? 'Author not listed'),
          subtitle: Text('First published: ${book.year ?? 'unknown'}'),
        ),
        if (book.edition case final edition?)
          ListTile(
            title: Text(edition.title),
            subtitle: Text('Edition ${edition.key}'),
          ),
        TextButton(
          onPressed: () => _open(context),
          child: const Text('Open in Open Library'),
        ),
        FilledButton(
          onPressed: () async {
            final saved = await Navigator.pushNamed<ShelfEntry>(
              context,
              Routes.form,
              arguments: book,
            );
            if (context.mounted && saved != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('Saved ${saved.title}')));
            }
          },
          child: const Text('Add to my shelf'),
        ),
      ],
    ),
  );
}
