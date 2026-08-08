import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers.dart';
import '../data/models.dart';
import '../widgets/add_book_sheet.dart';
import '../widgets/add_result_dialog.dart';
import '../widgets/close_match_confirm_dialog.dart';
import '../widgets/wishlist_dialogs.dart';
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

  static const _titles = ['Bookshelf', 'Library', 'Wishlist'];

  Future<void> _addBook() async {
    final kind = _index == 1 ? ListKind.library : ListKind.check;
    final label =
        kind == ListKind.library ? 'Add to library' : 'Add to wishlist';
    final added = await AddBookSheet.show(context, label);
    if (added == null || !mounted) return;

    final repo = ref.read(booksRepositoryProvider);
    final book = Book(added.title, added.author);
    final isLibrary = kind == ListKind.library;

    if (!isLibrary) {
      final (inLibrary, _) = await repo.lookupInLibrary(book.title);
      if (inLibrary != null && mounted) {
        final proceed = await showLibraryHitConfirmDialog(
          context,
          book: inLibrary,
        );
        if (!proceed || !mounted) return;
      }
    }

    final close = isLibrary
        ? await repo.closeMatchesInLibrary(book)
        : await repo.closeMatchesInCheck(book);
    if (close.isNotEmpty && mounted) {
      final confirmed = await showCloseMatchConfirmDialog(
        context,
        matches: close,
        isLibrary: isLibrary,
      );
      if (!confirmed || !mounted) return;
    }

    final AddResult result = isLibrary
        ? await repo.addToLibrary(book, isbn: added.isbn)
        : await repo.addToCheck(book);

    ref.invalidate(countsProvider);
    ref.invalidate(isLibrary ? allLibraryProvider : allCheckProvider);

    if (!isLibrary && result.added == 1) {
      final lists = await ref.read(wishlistCountsProvider.future);
      if (mounted && lists.isNotEmpty) {
        var chosen = await showWishlistPickerDialog(
          context,
          wishlists: lists,
          title: 'Add to a named wishlist too?',
        );
        if (chosen == createNewWishlistId && mounted) {
          chosen = await createWishlistFlow(context, ref);
        }
        if (chosen != null && mounted) {
          await repo.addBookToWishlist(chosen, book.title);
          ref.invalidate(wishlistCountsProvider);
          ref.invalidate(wishlistMembershipsProvider);
        }
      }
    }

    if (!mounted) return;
    await showAddResultDialog(context, result, isLibrary: isLibrary);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: _index == 0
            ? null
            : BackButton(onPressed: () => setState(() => _index = 0)),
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
