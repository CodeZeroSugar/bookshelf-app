import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../widgets/book_tile.dart';
import '../../widgets/wishlist_dialogs.dart';
import 'book_actions.dart';

/// What a wishlist book list shows: the "All Wishlist Books" list, or one
/// named wishlist.
class WishlistScope {
  final bool all;
  final int? wishlistId;
  final String title;

  const WishlistScope.all({required this.title})
      : all = true,
        wishlistId = null;

  const WishlistScope.named({required this.wishlistId, required this.title})
      : all = false;
}

/// Book list for a wishlist scope. Long-press enters multi-select mode: from
/// the All list the action adds books to a named wishlist; inside a named
/// wishlist the action removes books from it.
class WishlistBooksScreen extends ConsumerStatefulWidget {
  final WishlistScope scope;

  const WishlistBooksScreen({super.key, required this.scope});

  @override
  ConsumerState<WishlistBooksScreen> createState() => _WishlistBooksScreenState();
}

class _WishlistBooksScreenState extends ConsumerState<WishlistBooksScreen> {
  final Set<int> _selected = {};

  bool get _isAll => widget.scope.all;

  void _toggle(int id) {
    setState(() {
      if (!_selected.remove(id)) _selected.add(id);
    });
  }

  Future<void> _addToNamedWishlist() async {
    final lists = await ref.read(wishlistCountsProvider.future);
    if (!mounted) return;
    var chosen = await showWishlistPickerDialog(
      context,
      wishlists: lists,
      title: 'Add selected to a wishlist',
    );
    if (chosen == createNewWishlistId && mounted) {
      chosen = await createWishlistFlow(context, ref);
    }
    if (chosen == null || !mounted) return;

    final repo = ref.read(booksRepositoryProvider);
    final all = await ref.read(allCheckProvider.future);
    for (final e in all) {
      if (_selected.contains(e.id)) {
        await repo.addBookToWishlist(chosen, e.book.title);
      }
    }
    ref.invalidate(wishlistCountsProvider);
    ref.invalidate(wishlistMembershipsProvider);
    final updated = await ref.read(wishlistCountsProvider.future);
    final name = updated.firstWhere((l) => l.id == chosen,
        orElse: () => updated.first).name;
    if (!mounted) return;
    setState(_selected.clear);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added to "$name"')),
    );
  }

  Future<void> _removeFromAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove ${_selected.length} ${_selected.length == 1 ? 'book' : 'books'} from All Wishlist Books?'),
        content: const Text('They will be removed from every wishlist.'),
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
    final all = await ref.read(allCheckProvider.future);
    for (final e in all) {
      if (_selected.contains(e.id)) {
        await repo.removeFromCheck(e.book.title);
      }
    }
    ref.invalidate(allCheckProvider);
    ref.invalidate(wishlistCountsProvider);
    ref.invalidate(wishlistMembershipsProvider);
    ref.invalidate(countsProvider);
    ref.invalidate(matchesProvider);
    ref.invalidate(missingProvider);
    if (!mounted) return;
    setState(_selected.clear);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed from All Wishlist Books')),
    );
  }

  Future<void> _removeFromWishlist() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Remove ${_selected.length} ${_selected.length == 1 ? 'book' : 'books'} from "${widget.scope.title}"?'),
        content: const Text('The books stay in All Wishlist Books.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Remove')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await ref
        .read(booksRepositoryProvider)
        .removeBooksFromWishlist(widget.scope.wishlistId!, _selected.toList());
    ref.invalidate(wishlistCountsProvider);
    ref.invalidate(wishlistMembershipsProvider);
    if (!mounted) return;
    setState(_selected.clear);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Removed from "${widget.scope.title}"')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(allCheckProvider);
    final memberships = ref.watch(wishlistMembershipsProvider);
    final selecting = _selected.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(selecting ? '${_selected.length} selected' : widget.scope.title),
        actions: [
          if (selecting) ...[
            if (_isAll)
              TextButton(
                onPressed: _addToNamedWishlist,
                child: const Text('Add to wishlist'),
              ),
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Cancel selection',
              onPressed: () => setState(_selected.clear),
            ),
          ],
        ],
      ),
      floatingActionButton: selecting
          ? FloatingActionButton(
              onPressed: _isAll ? _removeFromAll : _removeFromWishlist,
              tooltip: 'Remove selected',
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
              child: const Icon(Icons.delete_outline),
            )
          : FloatingActionButton.extended(
              onPressed: () => addBookFlow(
                context,
                ref,
                isLibrary: false,
                targetWishlistId: widget.scope.wishlistId,
              ),
              icon: const Icon(Icons.add),
              label: Text(
                  _isAll ? 'Add to wishlist' : 'Add to this wishlist'),
            ),
      body: all.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (entries) {
          final membership = memberships.valueOrNull ?? const <int, List<int>>{};
          final wishlistId = widget.scope.wishlistId;
          final list = _isAll
              ? entries
              : entries
                  .where((e) =>
                      membership[e.id]?.contains(wishlistId) ?? false)
                  .toList();
          if (list.isEmpty) {
            return Center(
              child: Text(
                _isAll ? 'Wishlist is empty' : 'No books in this wishlist yet',
                textAlign: TextAlign.center,
              ),
            );
          }
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (_, i) {
              final e = list[i];
              return BookTile(
                book: e.book,
                showSelector: selecting,
                selected: _selected.contains(e.id),
                onLongPress: () => setState(() => _selected.add(e.id)),
                onTap: () => selecting
                    ? _toggle(e.id)
                    : showBookActions(context, ref, e.book,
                        addedAt: e.addedAt, isLibrary: false),
              );
            },
          );
        },
      ),
    );
  }
}
