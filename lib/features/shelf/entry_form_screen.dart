import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/api/error_message.dart';
import '../../core/widgets/request_button.dart';
import '../catalogue/book.dart';
import 'shelf_entry.dart';
import 'entry_text_field.dart';
import 'status_field.dart';
import 'shelf_model.dart';

part 'entry_form_screen_state.dart';

class EntryFormScreen extends StatefulWidget {
  const EntryFormScreen({super.key, this.book, this.entry});
  final Book? book;
  final ShelfEntry? entry;
  @override
  State<EntryFormScreen> createState() => _EntryFormState();
}
