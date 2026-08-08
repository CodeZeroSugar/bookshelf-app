import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../data/models.dart';
import '../../widgets/wishlist_dialogs.dart';
import 'book_list_screen.dart';
import 'list_kind.dart';
import 'wishlist_books_screen.dart';

/// The Wishlist tab. With no named wishlists it behaves exactly like the
/// plain all-books list; once named wishlists exist it shows an overview of
/// "All Wishlist Books" plus each named list.
class WishlistTab extends ConsumerWidget {
  const WishlistTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(wishlistCountsProvider);
    return counts.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (lists) =>
          lists.isEmpty ? const BookListScreen(kind: ListKind.check) : _Overview(lists: lists),
    );
  }
}

class _Overview extends ConsumerWidget {
  final List<WishlistCount> lists;

  const _Overview({required this.lists});

  Future<void> _createWishlist(BuildContext context, WidgetRef ref) async {
    final name = await showCreateWishlistDialog(context);
    if (name == null || !context.mounted) return;
    try {
      await ref.read(booksRepositoryProvider).createWishlist(name);
    } on ArgumentError catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message ?? 'Could not create wishlist')));
      }
      return;
    }
    ref.invalidate(wishlistCountsProvider);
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
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: 'Delete wishlist',
                onPressed: () => _deleteWishlist(context, ref, w),
              ),
              onTap: () => context.push(
                '/wishlist',
                extra: WishlistScope.named(wishlistId: w.id, title: w.name),
              ),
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
