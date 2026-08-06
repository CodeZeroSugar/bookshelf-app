import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../data/models.dart';
import '../../widgets/book_tile.dart';
import '../../widgets/close_match_picker.dart';
import 'list_kind.dart';

/// The library or check-against list. Shared by both tabs.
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
              final subtitle = _isLibrary
                  ? 'added ${_formatDate((e as LibraryEntry).addedAt)}'
                  : null;
              return BookTile(
                book: book,
                subtitle: subtitle,
                onTap: () => _openActions(context, ref, book),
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
            _isLibrary ? 'Your library is empty' : 'Check list is empty',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: Text(
            _isLibrary
                ? 'Tap "Add book" to add a book you own'
                : 'Tap "Add check" to add a book to check against',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }

  Future<void> _openActions(BuildContext context, WidgetRef ref, Book book) async {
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
            if (_isLibrary)
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Edit author'),
                onTap: () => Navigator.pop(ctx, 'edit'),
              ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(_isLibrary ? 'Remove from library' : 'Remove from check list'),
              onTap: () => Navigator.pop(ctx, 'remove'),
            ),
          ],
        ),
      ),
    );

    if (action == null || !context.mounted) return;
    if (action == 'edit') {
      await _editAuthor(context, ref, book);
    } else if (action == 'remove') {
      await _remove(context, ref, book);
    }
  }

  Future<void> _editAuthor(BuildContext context, WidgetRef ref, Book book) async {
    final controller = TextEditingController(text: book.author);
    final newAuthor = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit author of "${book.title}"'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Author (empty clears)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Save')),
        ],
      ),
    );
    if (newAuthor == null || !context.mounted) return;
    final repo = ref.read(booksRepositoryProvider);
    final (_, found, close) =
        await repo.updateLibraryAuthor(book.title, newAuthor);
    if (!found && context.mounted) {
      final picked = await CloseMatchPicker.show(
        context,
        query: book.title,
        matches: close,
        verb: 'edit',
      );
      if (picked != null) {
        await repo.updateLibraryAuthor(picked.title, newAuthor);
      }
    }
    if (!context.mounted) return;
    ref.invalidate(allLibraryProvider);
    ref.invalidate(countsProvider);
  }

  Future<void> _remove(BuildContext context, WidgetRef ref, Book book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove "${book.title}"?'),
        content: Text(_isLibrary
            ? 'This removes it from your library.'
            : 'This removes it from the check-against list.'),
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
