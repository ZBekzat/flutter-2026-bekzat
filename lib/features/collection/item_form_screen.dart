import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'collection_notifier.dart';
import 'reading_item.dart';

class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({super.key, this.item});
  final ReadingItem? item;
  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final formKey = GlobalKey<FormState>();
  late final title = TextEditingController(text: widget.item?.title);
  late final author = TextEditingController(text: widget.item?.author);
  late final description = TextEditingController(
    text: widget.item?.description,
  );
  late final pages = TextEditingController(
    text: '${widget.item?.totalPages ?? ''}',
  );
  late final read = TextEditingController(
    text: '${widget.item?.pagesRead ?? 0}',
  );
  late final rating = TextEditingController(
    text: '${widget.item?.rating ?? 0}',
  );
  late final review = TextEditingController(text: widget.item?.review ?? '');
  late String status = widget.item?.status ?? 'Want to read';
  late DateTime date = widget.item?.dateAdded ?? DateTime.now();
  bool dirty = false;
  bool saving = false;

  @override
  void dispose() {
    title.dispose();
    author.dispose();
    description.dispose();
    pages.dispose();
    read.dispose();
    rating.dispose();
    review.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _formPage(context);

  Widget _formPage(BuildContext context) => PopScope(
    canPop: !dirty || saving,
    onPopInvokedWithResult: (didPop, result) =>
        _confirmDiscard(context, didPop),
    child: Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? 'Add book' : 'Edit book'),
      ),
      body: _form(context),
    ),
  );

  Widget _form(BuildContext context) {
    final error = context.watch<CollectionNotifier>().error;
    return Form(
      key: formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      onChanged: () => dirty = true,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _textField(title, 'Title', validator: _required),
          _textField(author, 'Author', validator: _required),
          _textField(description, 'Description', action: TextInputAction.next),
          _textField(
            pages,
            'Total pages',
            keyboard: TextInputType.number,
            validator: _pageCount,
          ),
          _textField(
            read,
            'Pages read',
            keyboard: TextInputType.number,
            validator: _pagesRead,
          ),
          _statusField(),
          _textField(
            rating,
            'Rating (0–5)',
            keyboard: TextInputType.number,
            validator: _ratingRange,
          ),
          _textField(
            review,
            'Review',
            action: TextInputAction.done,
            onSubmitted: (_) => _save(),
          ),
          _dateField(context),
          if (error != null)
            Text(
              error,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          const SizedBox(height: 20),
          _saveButton(),
        ],
      ),
    );
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    TextInputType? keyboard,
    TextInputAction action = TextInputAction.next,
    String? Function(String?)? validator,
    ValueChanged<String>? onSubmitted,
  }) => TextFormField(
    controller: controller,
    decoration: InputDecoration(labelText: label),
    keyboardType: keyboard,
    textInputAction: action,
    validator: validator,
    onFieldSubmitted: onSubmitted,
    onTapOutside: (_) => FocusScope.of(context).unfocus(),
  );

  Widget _statusField() => DropdownButtonFormField<String>(
    initialValue: status,
    decoration: const InputDecoration(labelText: 'Status'),
    items: const ['Want to read', 'Reading', 'Finished']
        .map((value) => DropdownMenuItem(value: value, child: Text(value)))
        .toList(),
    onChanged: (value) {
      if (value == null) return;
      setState(() {
        status = value;
        dirty = true;
      });
    },
  );

  Widget _dateField(BuildContext context) => ListTile(
    title: const Text('Date added'),
    subtitle: Text(
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
    ),
    trailing: const Icon(Icons.calendar_month),
    onTap: () async {
      final selected = await showDatePicker(
        context: context,
        initialDate: date,
        firstDate: DateTime(1900),
        lastDate: DateTime.now(),
      );
      if (selected == null || !mounted) return;
      setState(() {
        date = selected;
        dirty = true;
      });
    },
  );

  Widget _saveButton() => FilledButton(
    onPressed: saving ? null : _save,
    child: saving
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(),
          )
        : const Text('Save'),
  );

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required' : null;
  String? _pageCount(String? value) =>
      int.tryParse(value ?? '') == null ? 'Enter a page count' : null;
  String? _pagesRead(String? value) {
    final number = int.tryParse(value ?? '');
    final total = int.tryParse(pages.text);
    return number == null || total == null || number < 0 || number > total
        ? 'Use a value between zero and total pages'
        : null;
  }

  String? _ratingRange(String? value) {
    final number = int.tryParse(value ?? '');
    return number == null || number < 0 || number > 5
        ? 'Enter a rating from 0 to 5'
        : null;
  }

  Future<void> _confirmDiscard(BuildContext context, bool didPop) async {
    if (didPop || !dirty || saving) return;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard changes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    if (discard == true) Navigator.pop(context);
  }

  Future<void> _save() async {
    if (!formKey.currentState!.validate()) return;
    setState(() => saving = true);
    final result = ReadingItem(
      id: widget.item?.id,
      title: title.text.trim(),
      author: author.text.trim(),
      description: description.text.trim(),
      totalPages: int.parse(pages.text),
      pagesRead: int.parse(read.text),
      status: status,
      rating: int.parse(rating.text),
      review: review.text,
      dateAdded: date,
    );
    final saved = await context.read<CollectionNotifier>().save(result);
    if (!mounted) return;
    setState(() => saving = false);
    if (saved != null) Navigator.pop(context, saved);
  }
}
