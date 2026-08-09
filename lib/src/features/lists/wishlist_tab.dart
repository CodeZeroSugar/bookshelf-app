import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/trie.dart';
import '../../data/models.dart';
import '../../widgets/book_tile.dart';
import '../../widgets/wishlist_dialogs.dart';
import 'book_actions.dart';
import 'wishlist_books_screen.dart';

/// The Wishlist tab: an overview of "All Wishlist Books" plus any named
/// wishlists, with a search that filters All Wishlist Books in place and a
/// "New wishlist" action.
class WishlistTab extends ConsumerStatefulWidget {
  final VoidCallback onBackToHome;

  const WishlistTab({super.key, required this.onBackToHome});

  @override
  ConsumerState<WishlistTab> createState() => _WishlistTabState();
}

class _WishlistTabState extends ConsumerState<WishlistTab> {
  final _searchController = TextEditingController();
  bool _searching = false;
  String _query = '';
  TitleTrie? _trie;
  List<CheckEntry>? _trieEntries;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  TitleTrie _trieFor(List<CheckEntry> entries) {
    if (!identical(_trieEntries, entries)) {
      _trie = wishlistTrie(entries);
      _trieEntries = entries;
    }
    return _trie!;
  }

  void _exitSearch() {
    _searchController.clear();
    setState(() {
      _searching = false;
      _query = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final counts = ref.watch(wishlistCountsProvider);
    final all = ref.watch(allCheckProvider);
    final searching = _searching && _query.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: widget.onBackToHome),
        title: _searching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search wishlist…',
                  border: InputBorder.none,
                ),
                onChanged: (v) => setState(() => _query = v),
              )
            : const Text('Wishlist'),
        actions: [
          if (_searching)
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Close search',
              onPressed: _exitSearch,
            )
          else
            IconButton(
              icon: const Icon(Icons.search),
              tooltip: 'Search',
              onPressed: () => setState(() => _searching = true),
            ),
        ],
      ),
      floatingActionButton: searching
          ? null
          : FloatingActionButton.extended(
              onPressed: () => addBookFlow(context, ref, isLibrary: false),
              icon: const Icon(Icons.add),
              label: const Text('Add to wishlist'),
            ),
      body: searching ? _buildSearchResults(all) : _buildOverview(counts),
    );
  }

  Widget _buildSearchResults(AsyncValue<List<CheckEntry>> all) {
    return all.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (entries) {
        final trie = _trieFor(entries);
        final query = _query.trim();
        final visible = hybridSearch(
          entries,
          (e) => e.book.title,
          (e) => e.id,
          trie,
          query,
        );
        if (visible.isEmpty) {
          return Center(
            child: Text('No matches for "$query"', textAlign: TextAlign.center),
          );
        }
        return ListView.builder(
          itemCount: visible.length,
          itemBuilder: (_, i) {
            final e = visible[i];
            return BookTile(
              book: e.book,
              onTap: () => showBookActions(context, ref, e.book,
                  addedAt: e.addedAt, isLibrary: false),
            );
          },
        );
      },
    );
  }

  Widget _buildOverview(AsyncValue<List<WishlistCount>> counts) {
    return counts.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (lists) => _Overview(lists: lists),
    );
  }
}

class _Overview extends ConsumerWidget {
  final List<WishlistCount> lists;

  const _Overview({required this.lists});

  Future<void> _createWishlist(BuildContext context, WidgetRef ref) async {
    await createWishlistFlow(context, ref);
  }

  Future<void> _showDeleteSheet(
      BuildContext context, WidgetRef ref, WishlistCount wishlist) async {
    final delete = await showModalBottomSheet<bool>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Delete wishlist'),
              onTap: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      ),
    );
    if (delete == true && context.mounted) {
      await _deleteWishlist(context, ref, wishlist);
    }
  }

  Future<void> _deleteWishlist(
      BuildContext context, WidgetRef ref, WishlistCount wishlist) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete "${wishlist.name}"?'),
        content: const Text('This deletes the wishlist grouping only; '
            'the books stay in All Wishlist Books.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await ref.read(booksRepositoryProvider).deleteWishlist(wishlist.id);
    ref.invalidate(wishlistCountsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = ref.watch(countsProvider).valueOrNull?.check ?? 0;
    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(wishlistCountsProvider);
        ref.invalidate(countsProvider);
        await ref.read(wishlistCountsProvider.future);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.checklist),
            title: const Text('All Wishlist Books'),
            subtitle: Text('$total books'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(
              '/wishlist',
              extra: const WishlistScope.all(title: 'All Wishlist Books'),
            ),
          ),
          for (final w in lists)
            ListTile(
              leading: const Icon(Icons.folder_outlined),
              title: Text(w.name),
              subtitle: Text('${w.count} ${w.count == 1 ? 'book' : 'books'}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(
                '/wishlist',
                extra: WishlistScope.named(wishlistId: w.id, title: w.name),
              ),
              onLongPress: () => _showDeleteSheet(context, ref, w),
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.add),
            title: const Text('New wishlist'),
            onTap: () => _createWishlist(context, ref),
          ),
        ],
      ),
    );
  }
}
