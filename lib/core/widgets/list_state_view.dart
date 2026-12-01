import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import '../api/error_message.dart';

class ListStateView extends StatelessWidget {
  const ListStateView({
    super.key,
    required this.loading,
    required this.error,
    required this.empty,
    required this.onRetry,
    required this.emptyText,
    required this.action,
    required this.onAction,
    required this.data,
  });
  final bool loading, empty;
  final ApiException? error;
  final String emptyText, action;
  final VoidCallback onRetry, onAction;
  final Widget data;
  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error == null && !empty) return data;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              error == null ? emptyText : errorMessage(error!),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: error == null ? onAction : onRetry,
              child: Text(error == null ? action : 'Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
