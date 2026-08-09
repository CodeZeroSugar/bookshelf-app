import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../data/models.dart';
import '../../widgets/book_tile.dart';
import 'book_actions.dart';
import 'list_kind.dart';

/// The library or wishlist list. Long-press enters multi-select mode with a
/// trash FAB for removing the selection.
class BookListScreen extends ConsumerStatefulWidget {
  final ListKind kind;

  const BookListScreen({super.key, required this.kind});

  @override
  ConsumerState<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends ConsumerState<BookListScreen> {
  final Set<int> _selected = {};

  bool get _isLibrary => widget.kind == ListKind.library;
  bool get _selecting => _selected.isNotEmpty;

  int _idOf(dynamic e) =>
      _isLibrary ? (e as LibraryEntry).id : (e as CheckEntry).id;

  Book _bookOf(dynamic e) =>
      _isLibrary ? (e as LibraryEntry).book : (e as CheckEntry).book;

  void _toggle(int id) {
    setState(() {
      if (!_selected.remove(id)) _selected.add(id);
    });
  }

  Future<void> _removeSelected() async {
    final count = _selected.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
            'Remove $count ${count == 1 ? 'book' : 'books'} from your ${_isLibrary ? 'library' : 'wishlist'}?'),
        content: Text(_isLibrary
            ? 'This removes them from your library.'
            : 'This removes them from your wishlist.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final repo = ref.read(booksRepositoryProvider);
    final provider = _isLibrary ? allLibraryProvider : allCheckProvider;
    final entries = await ref.read(provider.future);
    for (final e in entries) {
      if (_selected.contains(_idOf(e))) {
        final title = _bookOf(e).title;
        await (_isLibrary
            ? repo.removeFromLibrary(title)
            : repo.removeFromCheck(title));
      }
    }
    ref.invalidate(allLibraryProvider);
    ref.invalidate(allCheckProvider);
    ref.invalidate(countsProvider);
    ref.invalidate(matchesProvider);
    ref.invalidate(missingProvider);
    if (!mounted) return;
    setState(_selected.clear);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed $count ${count == 1 ? 'book' : 'books'}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = _isLibrary ? allLibraryProvider : allCheckProvider;
    final async = ref.watch(provider);
    final selecting = _selecting;

    return Scaffold(
      floatingActionButton: selecting
          ? FloatingActionButton(
              onPressed: _removeSelected,
              tooltip: 'Remove selected',
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
              child: const Icon(Icons.delete_outline),
            )
          : FloatingActionButton.extended(
              onPressed: () =>
                  addBookFlow(context, ref, isLibrary: _isLibrary),
              icon: const Icon(Icons.add),
              label: Text(_isLibrary ? 'Add book' : 'Add to wishlist'),
            ),
      body: RefreshIndicator(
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
            return Column(
              children: [
                if (selecting) _selectionBar(),
                Expanded(
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: entries.length,
                    itemBuilder: (_, i) {
                      final e = entries[i];
                      final id = _idOf(e);
                      final book = _bookOf(e);
                      final isbn = _isLibrary ? (e as LibraryEntry).isbn : null;
                      final addedAt = _isLibrary
                          ? (e as LibraryEntry).addedAt
                          : (e as CheckEntry).addedAt;
                      return BookTile(
                        book: book,
                        showSelector: selecting,
                        selected: _selected.contains(id),
                        onLongPress: () => setState(() => _selected.add(id)),
                        onTap: () => selecting
                            ? _toggle(id)
                            : showBookActions(
                                context,
                                ref,
                                book,
                                isbn: isbn,
                                addedAt: addedAt,
                                isLibrary: _isLibrary,
                              ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _selectionBar() {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            const SizedBox(width: 8),
            Text('${_selected.length} selected',
                style: theme.textTheme.titleSmall),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Cancel selection',
              onPressed: () => setState(_selected.clear),
            ),
          ],
        ),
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
}
