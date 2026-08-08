import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../data/models.dart';
import '../../widgets/wishlist_dialogs.dart';
import 'wishlist_books_screen.dart';

/// The Wishlist tab. Always shows an overview of "All Wishlist Books" plus
/// any named wishlist lists, with a "New wishlist" action to create one.
class WishlistTab extends ConsumerWidget {
  const WishlistTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(wishlistCountsProvider);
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
