import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models.dart';
import '../features/scan/scan_screen.dart';

/// Result of the add-book sheet.
class AddedBook {
  final String title;
  final String author;
  final String? isbn;

  const AddedBook(this.title, this.author, [this.isbn]);
}

/// Modal bottom sheet for entering a book's title and optional author, with a
/// barcode-scan button that auto-fills from Open Library.
class AddBookSheet extends ConsumerStatefulWidget {
  final String actionLabel;
  final bool autofocus;
  final String submitLabel;

  const AddBookSheet({
    super.key,
    required this.actionLabel,
    this.autofocus = false,
    this.submitLabel = 'Add',
  });

  static Future<AddedBook?> show(
    BuildContext context,
    String actionLabel, {
    bool autofocus = false,
    String submitLabel = 'Add',
  }) {
    return showModalBottomSheet<AddedBook>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: AddBookSheet(
            actionLabel: actionLabel,
            autofocus: autofocus,
            submitLabel: submitLabel,
          ),
        ),
      ),
    );
  }

  @override
  ConsumerState<AddBookSheet> createState() => _AddBookSheetState();
}

class _AddBookSheetState extends ConsumerState<AddBookSheet> {
  final _title = TextEditingController();
  final _author = TextEditingController();
  String? _isbn;

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    final scanned = await Navigator.of(context).push<ScannedBook>(
      MaterialPageRoute(builder: (_) => const ScanScreen()),
    );
    if (scanned == null || !mounted) return;
    setState(() {
      _title.text = scanned.title;
      _author.text = scanned.author;
      _isbn = scanned.isbn;
    });
  }

  void _submit() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Title is required')));
      return;
    }
    Navigator.pop(context, AddedBook(title, _author.text.trim(), _isbn));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.actionLabel, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: _title,
              autofocus: widget.autofocus,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: 'Title',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.qr_code_scanner),
                  tooltip: 'Scan barcode',
                  onPressed: _scan,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _author,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Author (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            if (_isbn != null) ...[
              const SizedBox(height: 8),
              Text('ISBN: $_isbn', style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _submit,
              child: Text(widget.submitLabel),
            ),
          ],
        ),
      ),
    );
  }
}
