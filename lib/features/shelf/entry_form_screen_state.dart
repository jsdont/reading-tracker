part of 'entry_form_screen.dart';

class _EntryFormState extends State<EntryFormScreen> {
  final _key = GlobalKey<FormState>();
  late final _original =
      widget.entry ??
      ShelfEntry(
        workKey: widget.book!.key,
        title: widget.book!.title,
        status: 'Planned',
        pagesRead: 0,
        goalDate: DateUtils.dateOnly(DateTime.now()),
        review: '',
      );
  late final _title = TextEditingController(text: _original.title);
  late final _pages = TextEditingController(text: '${_original.pagesRead}');
  late final _review = TextEditingController(text: _original.review);
  late DateTime _date = _original.goalDate;
  late final _dateText = TextEditingController(text: _isoDate(_date));
  late String _status = _original.status;
  bool _saving = false, _asking = false;
  bool get _dirty =>
      _title.text != _original.title ||
      _pages.text != '${_original.pagesRead}' ||
      _review.text != _original.review ||
      _date != _original.goalDate ||
      _status != _original.status;
  String _isoDate(DateTime date) => date.toIso8601String().split('T').first;
  @override
  void dispose() {
    for (final c in [_title, _pages, _review, _dateText]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pick() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(_date.year - 100),
      lastDate: DateTime(_date.year + 100),
    );
    if (mounted && date != null) {
      setState(() {
        _date = date;
        _dateText.text = _isoDate(date);
      });
    }
  }

  Future<void> _back(bool popped, ShelfEntry? result) async {
    if (popped || _saving || _asking || !_dirty) return;
    _asking = true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Discard changes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    _asking = false;
    if (mounted && discard == true) Navigator.pop(context);
  }

  Future<void> _save() async {
    if (_saving || !_key.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final saved = await context.read<ShelfModel>().save(
        _original.copyWith(
          title: _title.text.trim(),
          pagesRead: int.parse(_pages.text.trim()),
          status: _status,
          goalDate: _date,
          review: _review.text.trim(),
        ),
      );
      if (mounted && saved != null) Navigator.pop(context, saved);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _saving || context.watch<ShelfModel>().busy;
    return PopScope<ShelfEntry>(
      canPop: !_dirty && !_saving,
      onPopInvokedWithResult: _back,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.entry == null ? 'Add to shelf' : 'Edit entry'),
        ),
        body: Form(
          key: _key,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: () => setState(() {}),
          child: ListView(
            padding: const EdgeInsets.all(16),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              EntryTextField(
                controller: _title,
                label: 'Title',
                enabled: !busy,
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Enter a title' : null,
              ),
              StatusField(
                value: _status,
                onChanged: busy
                    ? null
                    : (value) {
                        if (value != null) setState(() => _status = value);
                      },
              ),
              EntryTextField(
                controller: _pages,
                label: 'Pages read',
                enabled: !busy,
                number: true,
                validator: validatePages,
              ),
              TextFormField(
                controller: _dateText,
                readOnly: true,
                enabled: !busy,
                onTap: _pick,
                decoration: const InputDecoration(labelText: 'Goal date'),
              ),
              EntryTextField(
                controller: _review,
                label: 'Review',
                enabled: !busy,
                last: true,
              ),
              const SizedBox(height: 20),
              RequestButton(label: 'Save', busy: busy, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
