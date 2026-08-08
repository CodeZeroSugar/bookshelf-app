import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'dashboard/dashboard_screen.dart';
import 'lists/book_actions.dart';
import 'lists/book_list_screen.dart';
import 'lists/list_kind.dart';
import 'lists/wishlist_tab.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;

  static const _titles = ['Bookshelf', 'Library', 'Wishlist'];

  Future<void> _addBook() async {
    await addBookFlow(context, ref, isLibrary: _index == 1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: _index == 0
            ? null
            : BackButton(onPressed: () => setState(() => _index = 0)),
        title: Text(
          _titles[_index],
          style: _index == 0
              ? Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontFamily: 'PlayfairDisplay',
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w700,
                  fontSize: 26,
                  letterSpacing: 0.5,
                )
              : null,
        ),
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
        children: [
          DashboardScreen(
            onOpenLibrary: () => setState(() => _index = 1),
            onOpenWishlist: () => setState(() => _index = 2),
          ),
          const BookListScreen(kind: ListKind.library),
          const WishlistTab(),
        ],
      ),
      floatingActionButton: _index == 0
          ? null
          : FloatingActionButton.extended(
              onPressed: _addBook,
              icon: const Icon(Icons.add),
              label: Text(_index == 1 ? 'Add book' : 'Add to wishlist'),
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
              label: 'Wishlist'),
        ],
      ),
    );
  }
}
