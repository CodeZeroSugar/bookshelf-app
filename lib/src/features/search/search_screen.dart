import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/amazon.dart';
import '../../core/providers.dart';
import '../../data/models.dart';
import '../../widgets/add_result_dialog.dart';
import '../../widgets/book_tile.dart';
import '../../widgets/close_match_confirm_dialog.dart';
import '../../widgets/wishlist_dialogs.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  bool _searched = false;

  Book? _libraryExact;
  List<Book> _libraryClose = [];
  Book? _checkExact;
  List<Book> _checkClose = [];

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () => _search(q));
  }

  Future<void> _search(String q) async {
    final repo = ref.read(booksRepositoryProvider);
    final (libExact, libClose) = await repo.lookupInLibrary(q);
    final (checkExact, checkClose) = await repo.lookupInCheck(q);
    if (!mounted) return;
    setState(() {
      _searched = true;
      _libraryExact = libExact;
      _libraryClose = libClose;
      _checkExact = checkExact;
      _checkClose = checkClose;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search books…',
            border: InputBorder.none,
          ),
          onChanged: _onChanged,
        ),
      ),
      body: !_searched
          ? const Center(child: Text('Type to search your library and wishlist'))
          : ListView(
              children: [
                _section(
                  context,
                  'Library',
                  _libraryExact == null ? _libraryClose : [_libraryExact!],
                  exact: _libraryExact != null,
                  onBook: (b) => _libraryActions(context, b),
                ),
                _section(
                  context,
                  'Wishlist',
                  _checkExact == null ? _checkClose : [_checkExact!],
                  exact: _checkExact != null,
                  onBook: (b) => _checkActions(context, b),
                  onLongPress: (b) => _wishlistLongPress(b),
                ),
              ],
            ),
    );
  }

  Widget _section(
    BuildContext context,
    String title,
    List<Book> books, {
    required bool exact,
    required void Function(Book) onBook,
    void Function(Book)? onLongPress,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(
            '$title${exact ? '' : ' — close matches'}',
            style: theme.textTheme.titleSmall,
          ),
        ),
        if (books.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text('No matches', style: theme.textTheme.bodySmall),
          )
        else
          for (final b in books)
            BookTile(
              book: b,
              onTap: () => onBook(b),
              onLongPress: onLongPress == null ? null : () => onLongPress(b),
            ),
      ],
    );
  }

  Future<void> _wishlistLongPress(Book book) async {
    final lists = await ref.read(wishlistCountsProvider.future);
    if (!mounted) return;
    var chosen = await showWishlistPickerDialog(
      context,
      wishlists: lists,
      title: 'Add "${book.title}" to a wishlist',
    );
    if (chosen == createNewWishlistId && mounted) {
      chosen = await createWishlistFlow(context, ref);
    }
    if (chosen == null || !mounted) return;
    await ref
        .read(booksRepositoryProvider)
        .addBookToWishlist(chosen, book.title);
    ref.invalidate(wishlistCountsProvider);
    ref.invalidate(wishlistMembershipsProvider);
    final updated = await ref.read(wishlistCountsProvider.future);
    if (!mounted) return;
    final name =
        updated.firstWhere((l) => l.id == chosen, orElse: () => updated.first).name;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Added to "$name"')),
    );
  }

  Future<void> _libraryActions(BuildContext context, Book book) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.collections_bookmark),
              title: Text(book.display),
              subtitle: const Text('In your library'),
            ),
            ListTile(
              leading: const Icon(Icons.shopping_bag_outlined),
              title: const Text('Search on Amazon'),
              onTap: () => Navigator.pop(ctx, 'amazon'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Remove from library'),
              onTap: () => Navigator.pop(ctx, 'remove'),
            ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    if (action == 'amazon') {
      final ok = await openAmazonSearch(book);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Could not open Amazon')));
      }
      return;
    }
    await ref.read(booksRepositoryProvider).removeFromLibrary(book.title);
    _invalidate();
    _search(_controller.text);
  }

  Future<void> _checkActions(BuildContext context, Book book) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.checklist),
              title: Text(book.display),
              subtitle: const Text('On your wishlist'),
            ),
            ListTile(
              leading: const Icon(Icons.shopping_bag_outlined),
              title: const Text('Search on Amazon'),
              onTap: () => Navigator.pop(ctx, 'amazon'),
            ),
            ListTile(
              leading: const Icon(Icons.library_add_outlined),
              title: const Text('I own this — add to library'),
              onTap: () => Navigator.pop(ctx, 'own'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Remove from wishlist'),
              onTap: () => Navigator.pop(ctx, 'remove'),
            ),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    final repo = ref.read(booksRepositoryProvider);
    if (action == 'own') {
      final libraryBook = Book(book.title, book.author);
      final close = await repo.closeMatchesInLibrary(libraryBook);
      if (close.isNotEmpty && context.mounted) {
        final confirmed = await showCloseMatchConfirmDialog(
          context,
          matches: close,
          isLibrary: true,
        );
        if (!confirmed || !mounted) return;
      }
      final res = await repo.addToLibrary(libraryBook);
      if (!context.mounted) return;
      await showAddResultDialog(context, res, isLibrary: true);
    } else if (action == 'remove') {
      await repo.removeFromCheck(book.title);
    } else if (action == 'amazon') {
      final ok = await openAmazonSearch(book);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Could not open Amazon')));
      }
      return;
    }
    if (!mounted) return;
    _invalidate();
    _search(_controller.text);
  }

  void _invalidate() {
    ref.invalidate(allLibraryProvider);
    ref.invalidate(allCheckProvider);
    ref.invalidate(countsProvider);
    ref.invalidate(matchesProvider);
    ref.invalidate(missingProvider);
  }
}
