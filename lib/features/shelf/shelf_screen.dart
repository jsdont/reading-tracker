import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/error_message.dart';
import '../../core/routes.dart';
import '../../core/widgets/list_state_view.dart';
import '../account/account_model.dart';
import 'shelf_entry.dart';
import 'shelf_model.dart';

class ShelfScreen extends StatelessWidget {
  const ShelfScreen({super.key});
  Future<void> _delete(BuildContext context, ShelfEntry entry) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Remove from shelf?'),
        content: Text(entry.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (!context.mounted || yes != true) return;
    try {
      await context.read<ShelfModel>().remove(entry.id!);
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage(e))));
      }
    }
  }

  Future<void> _edit(BuildContext context, ShelfEntry entry) async {
    final saved = await Navigator.pushNamed<ShelfEntry>(
      context,
      Routes.form,
      arguments: entry,
    );
    if (context.mounted && saved != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Updated ${saved.title}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ShelfModel>();
    final filter = context.watch<AccountModel>().filter;
    final entries = model.filtered(filter);
    return Scaffold(
      appBar: AppBar(title: const Text('My shelf')),
      body: ListStateView(
        loading: model.loading,
        error: model.error,
        empty: entries.isEmpty,
        onRetry: model.load,
        emptyText: filter == 'All'
            ? 'Your shelf is empty. Choose a book to start.'
            : 'No books with status $filter.',
        action: 'Browse catalogue',
        onAction: () => Navigator.pop(context),
        data: RefreshIndicator(
          onRefresh: model.load,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              return ListTile(
                title: Text(entry.title),
                subtitle: Text('${entry.status} · ${entry.pagesRead} pages'),
                onTap: model.busy ? null : () => _edit(context, entry),
                trailing: IconButton(
                  tooltip: 'Remove ${entry.title}',
                  icon: model.writing
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.delete_outline),
                  onPressed: model.busy ? null : () => _delete(context, entry),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
