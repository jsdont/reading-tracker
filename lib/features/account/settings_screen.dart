import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/routes.dart';
import '../../core/widgets/request_button.dart';
import '../shelf/shelf_entry.dart';
import 'account_model.dart';
import 'profile_photo.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.photoPrefs});
  final SharedPreferencesAsync photoPrefs;
  Future<void> _save(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save the change')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<AccountModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            value: model.dark,
            onChanged: (v) => _save(context, () => model.setDark(v)),
          ),
          DropdownButtonFormField<String>(
            initialValue: model.filter,
            decoration: const InputDecoration(
              labelText: 'Default shelf filter',
            ),
            items: [
              for (final s in ['All', ...ShelfEntry.statuses])
                DropdownMenuItem(value: s, child: Text(s)),
            ],
            onChanged: (v) {
              if (v != null) _save(context, () => model.setFilter(v));
            },
          ),
          ProfilePhoto(prefs: photoPrefs),
          ListTile(
            title: const Text('About'),
            onTap: () => Navigator.pushNamed(context, Routes.about),
          ),
          RequestButton(
            label: 'Sign out',
            busy: model.busy,
            onPressed: () => _save(context, model.signOut),
          ),
        ],
      ),
    );
  }
}
