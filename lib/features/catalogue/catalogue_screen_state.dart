part of 'catalogue_screen.dart';

class _CatalogueScreenState extends State<CatalogueScreen> {
  late final _search = TextEditingController(text: widget.initialQuery);
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CatalogueModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book catalogue'),
        actions: [
          const ShelfBadge(),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, Routes.settings),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                labelText: 'Search Open Library',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onSubmitted: model.load,
            ),
          ),
          if (model.stale && !model.loading)
            MaterialBanner(
              content: const Text('Offline · showing saved books'),
              actions: [
                TextButton(onPressed: model.load, child: const Text('Retry')),
              ],
            ),
          Expanded(
            child: ListStateView(
              loading: model.loading,
              error: model.error,
              empty: model.items.isEmpty,
              onRetry: model.load,
              emptyText: 'No books match this search.',
              action: 'Show fiction',
              onAction: () {
                _search.clear();
                model.load('');
              },
              data: BookResults(books: model.items, refresh: model.load),
            ),
          ),
        ],
      ),
    );
  }
}
