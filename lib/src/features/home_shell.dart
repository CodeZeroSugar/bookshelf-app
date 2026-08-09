import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'dashboard/dashboard_screen.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _index == 0
          ? AppBar(
              title: Text(
                'Bookshelf',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontFamily: 'PlayfairDisplay',
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w700,
                      fontSize: 26,
                      letterSpacing: 0.5,
                    ),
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
            )
          : null,
      body: IndexedStack(
        index: _index,
        children: [
          DashboardScreen(
            onOpenLibrary: () => setState(() => _index = 1),
            onOpenWishlist: () => setState(() => _index = 2),
          ),
          BookListScreen(
            kind: ListKind.library,
            onBackToHome: () => setState(() => _index = 0),
          ),
          WishlistTab(onBackToHome: () => setState(() => _index = 0)),
        ],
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
