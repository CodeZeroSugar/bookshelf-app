import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/amazon.dart';
import '../../core/providers.dart';
import '../../data/models.dart';
import '../../widgets/book_tile.dart';
import '../../widgets/close_match_picker.dart';
import 'list_kind.dart';

/// The library or wishlist list. Shared by both tabs.
class BookListScreen extends ConsumerWidget {
  final ListKind kind;

  const BookListScreen({super.key, required this.kind});

  bool get _isLibrary => kind == ListKind.library;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = _isLibrary ? allLibraryProvider : allCheckProvider;
    final async = ref.watch(provider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(provider);
        await ref.read(provider.future);
      },
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (entries) {
          if (entries.isEmpty) {
            return _empty(context);
          }
          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: entries.length,
            itemBuilder: (_, i) {
              final e = entries[i];
              final book = _isLibrary ? (e as LibraryEntry).book : (e as CheckEntry).book;
              final isbn = _isLibrary ? (e as LibraryEntry).isbn : null;
              final subtitle = _isLibrary
                  ? 'added ${_formatDate((e as LibraryEntry).addedAt)}'
                  : null;
              return BookTile(
                book: book,
                subtitle: subtitle,
                onTap: () => _openActions(context, ref, book, isbn: isbn),
              );
            },
          );
        },
      ),
    );
  }

  Widget _empty(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 120),
        Icon(_isLibrary ? Icons.collections_bookmark_outlined : Icons.checklist,
            size: 64, color: Theme.of(context).colorScheme.outline),
        const SizedBox(height: 12),
        Center(
          child: Text(
            _isLibrary ? 'Your library is empty' : 'Wishlist is empty',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            _isLibrary
                ? 'Tap "Add book" to add a book you own'
                : 'Tap "Add to wishlist" to add a book you might want',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }

  Future<void> _openActions(
      BuildContext context, WidgetRef ref, Book book,
      {String? isbn}) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.menu_book),
              title: Text(book.display),
              subtitle: Text(_isLibrary ? 'Tap an action below' : 'Tap an action below'),
            ),
            ListTile(
              leading: const Icon(Icons.shopping_bag_outlined),
              title: const Text('Search on Amazon'),
              onTap: () => Navigator.pop(ctx, 'amazon'),
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit'),
              onTap: () => Navigator.pop(ctx, 'edit'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(_isLibrary ? 'Remove from library' : 'Remove from wishlist'),
              onTap: () => Navigator.pop(ctx, 'remove'),
            ),
          ],
        ),
      ),
    );

    if (action == null || !context.mounted) return;
    if (action == 'amazon') {
      final ok = await openAmazonSearch(book, isbn: isbn);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Could not open Amazon')));
      }
    } else if (action == 'edit') {
      await _edit(context, ref, book);
    } else if (action == 'remove') {
      await _remove(context, ref, book);
    }
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, Book book) async {
    final edited = await showDialog<(String, String)>(
      context: context,
      builder: (ctx) => _EditBookDialog(
        title: book.title,
        author: book.author,
      ),
    );
    if (edited == null || !context.mounted) return;

    final repo = ref.read(booksRepositoryProvider);
    final updated = Book(edited.$1, edited.$2);
    var (status, close) = _isLibrary
        ? await repo.updateLibrary(book, updated)
        : await repo.updateCheck(book, updated);

    if (status == EditStatus.notFound && context.mounted && close.isNotEmpty) {
      final picked = await CloseMatchPicker.show(
        context,
        query: book.title,
        matches: close,
        verb: 'edit',
      );
      if (picked != null) {
        final current = Book(picked.title, picked.author);
        (status, close) = _isLibrary
            ? await repo.updateLibrary(current, updated)
            : await repo.updateCheck(current, updated);
      }
    }

    if (!context.mounted) return;
    switch (status) {
      case EditStatus.duplicate:
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('A book with that title already exists')),
        );
        return;
      case EditStatus.emptyTitle:
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Title is required')));
        return;
      case EditStatus.notFound:
      case EditStatus.ok:
        break;
    }
    ref.invalidate(allLibraryProvider);
    ref.invalidate(allCheckProvider);
    ref.invalidate(countsProvider);
    ref.invalidate(matchesProvider);
    ref.invalidate(missingProvider);
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, Book book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove "${book.title}"?'),
        content: Text(_isLibrary
            ? 'This removes it from your library.'
            : 'This removes it from your wishlist.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Remove')),
        ],
      ),
    );
    if (confirmed != true) return;

    final repo = ref.read(booksRepositoryProvider);
    final (removed, close) = _isLibrary
        ? await repo.removeFromLibrary(book.title)
        : await repo.removeFromCheck(book.title);

    if (!removed && context.mounted && close.isNotEmpty) {
      final picked = await CloseMatchPicker.show(
        context,
        query: book.title,
        matches: close,
        verb: 'remove',
      );
      if (picked != null) {
        await (_isLibrary
            ? repo.removeFromLibrary(picked.title)
            : repo.removeFromCheck(picked.title));
      }
    }

    if (!context.mounted) return;
    ref.invalidate(allLibraryProvider);
    ref.invalidate(allCheckProvider);
    ref.invalidate(countsProvider);
    ref.invalidate(matchesProvider);
    ref.invalidate(missingProvider);
  }

  String _formatDate(DateTime dt) {
    final l = dt.toLocal();
    return '${l.year}-${l.month.toString().padLeft(2, '0')}-${l.day.toString().padLeft(2, '0')}';
  }
}

/// Dialog for editing a book's title and/or author. The title is required.
class _EditBookDialog extends StatefulWidget {
  final String title;
  final String author;

  const _EditBookDialog({required this.title, required this.author});

  @override
  State<_EditBookDialog> createState() => _EditBookDialogState();
}

class _EditBookDialogState extends State<_EditBookDialog> {
  late final TextEditingController _title =
      TextEditingController(text: widget.title);
  late final TextEditingController _author =
      TextEditingController(text: widget.author);
  String? _titleError;

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = 'Title is required');
      return;
    }
    Navigator.pop(context, (title, _author.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit book'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _title,
            autofocus: true,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Title',
              errorText: _titleError,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _author,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            decoration: const InputDecoration(
              labelText: 'Author (empty clears)',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
