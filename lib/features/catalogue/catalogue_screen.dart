import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/widgets/list_state_view.dart';
import '../shelf/shelf_badge.dart';
import 'book_results.dart';
import 'catalogue_model.dart';

part 'catalogue_screen_state.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key, this.initialQuery = ''});
  final String initialQuery;
  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}
