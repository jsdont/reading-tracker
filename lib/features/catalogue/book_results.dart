import 'package:flutter/material.dart';

import '../../core/routes.dart';
import 'book.dart';

class BookResults extends StatelessWidget {
  const BookResults({super.key, required this.books, required this.refresh});
  final List<Book> books;
  final Future<void> Function() refresh;
  @override
  Widget build(BuildContext context) {
    Widget tile(BuildContext context, int i) {
      final book = books[i];
      return ListTile(
        title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          book.author ?? 'Author not listed',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        onTap: () =>
            Navigator.pushNamed(context, Routes.detail, arguments: book),
      );
    }

    return RefreshIndicator(
      onRefresh: refresh,
      child: LayoutBuilder(
        builder: (context, box) {
          const physics = AlwaysScrollableScrollPhysics();
          if (box.maxWidth < 600) {
            return ListView.builder(
              physics: physics,
              itemCount: books.length,
              itemBuilder: tile,
            );
          }
          return GridView.builder(
            physics: physics,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 360,
              mainAxisExtent: 110,
            ),
            itemCount: books.length,
            itemBuilder: tile,
          );
        },
      ),
    );
  }
}
