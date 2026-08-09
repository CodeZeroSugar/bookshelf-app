import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../data/models.dart';

class DashboardScreen extends ConsumerWidget {
  final VoidCallback onOpenLibrary;
  final VoidCallback onOpenWishlist;

  const DashboardScreen({
    super.key,
    required this.onOpenLibrary,
    required this.onOpenWishlist,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(countsProvider);
    final missing = ref.watch(missingProvider);

    return RefreshIndicator(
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
                data: (m) => Text('${m.length} wishlist books you do not own'),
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
              subtitle: const Text('Back up or share your lists as JSON / CSV'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/settings'),
            ),
          ),
        ],
      ),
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
