import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers.dart';
import '../data/models.dart';
import '../widgets/add_book_sheet.dart';
import '../widgets/add_result_dialog.dart';
import 'dashboard/dashboard_screen.dart';
import 'lists/book_list_screen.dart';
import 'lists/list_kind.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;

  static const _titles = ['Bookshelf', 'Library', 'Check List'];

  Future<void> _addBook() async {
    final kind = _index == 1 ? ListKind.library : ListKind.check;
    final label =
        kind == ListKind.library ? 'Add to library' : 'Add to check list';
    final added = await AddBookSheet.show(context, label);
    if (added == null || !mounted) return;

    final repo = ref.read(booksRepositoryProvider);
    final AddResult result = kind == ListKind.library
        ? await repo.addToLibrary(Book(added.title, added.author),
            isbn: added.isbn)
        : await repo.addToCheck(Book(added.title, added.author));

    ref.invalidate(countsProvider);
    ref.invalidate(kind == ListKind.library ? allLibraryProvider : allCheckProvider);
    if (!mounted) return;
    await showAddResultDialog(context, result, isLibrary: kind == ListKind.library);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search',
            onPressed: () => context.push('/search'),
          ),
          IconButton(
            icon: const Icon(Icons.compare_arrows),
            tooltip: 'Compare',
            onPressed: () => context.push('/compare'),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Settings',
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: const [
          DashboardScreen(),
          BookListScreen(kind: ListKind.library),
          BookListScreen(kind: ListKind.check),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addBook,
        icon: const Icon(Icons.add),
        label: Text(_index == 1 ? 'Add book' : 'Add check'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.collections_bookmark_outlined),
              selectedIcon: Icon(Icons.collections_bookmark),
              label: 'Library'),
          NavigationDestination(
              icon: Icon(Icons.checklist),
              selectedIcon: Icon(Icons.checklist_rtl),
              label: 'Check List'),
        ],
      ),
    );
  }
}
