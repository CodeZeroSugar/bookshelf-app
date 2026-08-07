import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/amazon.dart';
import '../../core/providers.dart';
import '../../data/models.dart';

class CompareScreen extends ConsumerWidget {
  final int initialTab;

  const CompareScreen({super.key, this.initialTab = 0});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      initialIndex: initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Compare'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Matches'), Tab(text: 'Missing')],
          ),
        ),
        body: const TabBarView(
          children: [
            _ResultList(showMatches: true),
            _ResultList(showMatches: false),
          ],
        ),
      ),
    );
  }
}

class _ResultList extends ConsumerWidget {
  final bool showMatches;

  const _ResultList({required this.showMatches});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async =
        showMatches ? ref.watch(matchesProvider) : ref.watch(missingProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (data) {
        if (data.isEmpty) {
          return Center(
            child: Text(
              showMatches
                  ? 'No matches — nothing on your wishlist is in your library.'
                  : 'You own everything on your wishlist. Nice!',
              textAlign: TextAlign.center,
            ),
          );
        }
        if (showMatches) {
          final matches = data as List<Match>;
          return ListView.builder(
            itemCount: matches.length,
            itemBuilder: (_, i) {
              final m = matches[i];
              return ListTile(
                leading: const Icon(Icons.check_circle, color: Colors.green),
                title: Text(m.check.book.title),
                subtitle: Text(m.check.book.author.isEmpty
                    ? 'in your library'
                    : '${m.check.book.author} · in your library'),
                onTap: () =>
                    _openActions(context, m.check.book, isbn: m.library.isbn),
              );
            },
          );
        }
        final missing = data as List<CheckEntry>;
        return ListView.builder(
          itemCount: missing.length,
          itemBuilder: (_, i) {
            final c = missing[i];
            return ListTile(
              leading: const Icon(Icons.remove_circle_outline),
              title: Text(c.book.title),
              subtitle: Text(c.book.author),
              onTap: () => _openActions(context, c.book),
            );
          },
        );
      },
    );
  }

  Future<void> _openActions(BuildContext context, Book book,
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
            ),
            ListTile(
              leading: const Icon(Icons.shopping_bag_outlined),
              title: const Text('Search on Amazon'),
              onTap: () => Navigator.pop(ctx, 'amazon'),
            ),
          ],
        ),
      ),
    );
    if (action == 'amazon') {
      final ok = await openAmazonSearch(book, isbn: isbn);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Could not open Amazon')));
      }
    }
  }
}
