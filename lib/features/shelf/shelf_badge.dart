import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import 'shelf_model.dart';

class ShelfBadge extends StatelessWidget {
  const ShelfBadge({super.key});
  @override
  Widget build(BuildContext context) {
    // A request or an edit that keeps the count unchanged should not rebuild this badge.
    final count = context.select<ShelfModel, int>((m) => m.items.length);
    return IconButton(
      tooltip: 'My shelf',
      icon: Badge(label: Text('$count'), child: const Icon(Icons.bookmarks)),
      onPressed: () => Navigator.pushNamed(context, Routes.shelf),
    );
  }
}
