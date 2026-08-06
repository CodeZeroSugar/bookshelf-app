import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../data/models.dart';

class CompareScreen extends ConsumerStatefulWidget {
  const CompareScreen({super.key});

  @override
  ConsumerState<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends ConsumerState<CompareScreen> {
  Future<void> _runCompare() async {
    final repo = ref.read(booksRepositoryProvider);
    await repo.compare();
    ref.invalidate(matchesProvider);
    ref.invalidate(missingProvider);
    ref.invalidate(countsProvider);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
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
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _runCompare,
          icon: const Icon(Icons.compare_arrows),
          label: const Text('Run compare'),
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
                  ? 'No matches yet.\nTap "Run compare".'
                  : 'You own everything on your check list. Nice!',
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
            );
          },
        );
      },
    );
  }
}
