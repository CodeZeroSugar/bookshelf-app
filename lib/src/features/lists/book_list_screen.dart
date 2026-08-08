import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../data/models.dart';
import '../../widgets/book_tile.dart';
import 'book_actions.dart';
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
                onTap: () => showBookActions(
                  context,
                  ref,
                  book,
                  isbn: isbn,
                  isLibrary: _isLibrary,
                ),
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

  String _formatDate(DateTime dt) {
    final l = dt.toLocal();
    return '${l.year}-${l.month.toString().padLeft(2, '0')}-${l.day.toString().padLeft(2, '0')}';
  }
}
