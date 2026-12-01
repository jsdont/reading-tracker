import 'package:flutter/material.dart';

import 'shelf_entry.dart';

class StatusField extends StatelessWidget {
  const StatusField({super.key, required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String?>? onChanged;
  @override
  Widget build(BuildContext context) => DropdownButtonFormField<String>(
    initialValue: value,
    decoration: const InputDecoration(labelText: 'Status'),
    items: [
      for (final s in ShelfEntry.statuses)
        DropdownMenuItem(value: s, child: Text(s)),
    ],
    onChanged: onChanged,
  );
}
