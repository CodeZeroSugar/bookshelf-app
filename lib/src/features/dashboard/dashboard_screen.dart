import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/amazon.dart';
import '../../core/providers.dart';
import '../../data/models.dart';
import '../../widgets/add_book_sheet.dart';
import '../lists/book_actions.dart';
import 'check_book_sheet.dart';

class DashboardScreen extends ConsumerWidget {
  final VoidCallback onOpenLibrary;
  final VoidCallback onOpenWishlist;

  const DashboardScreen({
    super.key,
    required this.onOpenLibrary,
    required this.onOpenWishlist,
  });

  Future<void> _checkBook(BuildContext context, WidgetRef ref) async {
    final added = await AddBookSheet.show(
      context,
      'Check a book',
      submitLabel: 'Check',
    );
    if (added == null || !context.mounted) return;
    final book = Book(added.title, added.author);
    final repo = ref.read(booksRepositoryProvider);
    final (inLibrary, _) = await repo.lookupInLibrary(book.title);
    final (inWishlist, _) = await repo.lookupInCheck(book.title);
    if (!context.mounted) return;
    final choice = await showCheckBookOptions(
      context,
      book: book,
      inLibrary: inLibrary != null,
      inWishlist: inWishlist != null,
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case CheckBookChoice.addLibrary:
        await addKnownBook(
          context,
          ref,
          book: book,
          isbn: added.isbn,
          isLibrary: true,
        );
      case CheckBookChoice.addWishlist:
        await addKnownBook(
          context,
          ref,
          book: book,
          isbn: added.isbn,
          isLibrary: false,
        );
      case CheckBookChoice.amazon:
        final ok = await openAmazonSearch(book, isbn: added.isbn);
        if (!ok && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not open Amazon')),
          );
        }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(countsProvider);
    final missing = ref.watch(missingProvider);

    return Column(
      children: [
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(countsProvider);
              ref.invalidate(missingProvider);
              await ref.read(countsProvider.future);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 8),
                counts.when(
                  loading: () => const SizedBox(
                    height: 80,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (e, _) => Text('Error: $e'),
                  data: (Counts c) => Row(
                    children: [
                      _statCard(
                        context,
                        'Matches',
                        c.matches,
                        Icons.compare_arrows,
                        onTap: () => context.push('/compare'),
                      ),
                      const SizedBox(width: 12),
                      _statCard(
                        context,
                        'Library',
                        c.library,
                        Icons.collections_bookmark,
                        onTap: onOpenLibrary,
                      ),
                      const SizedBox(width: 12),
                      _statCard(
                        context,
                        'Wishlist',
                        c.check,
                        Icons.checklist,
                        onTap: onOpenWishlist,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.shopping_cart_outlined),
                    title: Text('Missing from your library'),
                    subtitle: missing.when(
                      loading: () => const Text('…'),
                      error: (e, _) => Text('Error: $e'),
                      data: (m) =>
                          Text('${m.length} wishlist books you do not own'),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/compare?tab=missing'),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.compare_arrows),
                    title: const Text('Compare'),
                    subtitle: const Text(
                      'Report which library books are on your wishlist',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/compare'),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.ios_share),
                    title: const Text('Export & import'),
                    subtitle: const Text(
                      'Back up or share your lists as JSON / CSV',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/settings'),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Center(
            child: FilledButton.icon(
              onPressed: () => _checkBook(context, ref),
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Check a Book'),
            ),
          ),
        ),
      ],
    );
  }

  Widget _statCard(
    BuildContext context,
    String label,
    int value,
    IconData icon, {
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(height: 8),
                Text('$value', style: theme.textTheme.headlineMedium),
                Text(label, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
