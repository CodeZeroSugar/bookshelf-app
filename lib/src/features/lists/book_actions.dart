import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/amazon.dart';
import '../../core/providers.dart';
import '../../data/models.dart';
import '../../widgets/add_book_sheet.dart';
import '../../widgets/add_result_dialog.dart';
import '../../widgets/close_match_confirm_dialog.dart';
import '../../widgets/close_match_picker.dart';
import '../../widgets/wishlist_dialogs.dart';

/// Bottom-sheet actions for a book row: Search on Amazon, Edit, Remove.
Future<void> showBookActions(
  BuildContext context,
  WidgetRef ref,
  Book book, {
  String? isbn,
  DateTime? addedAt,
  required bool isLibrary,
}) async {
  final action = await showModalBottomSheet<String>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.menu_book),
            title: Text(book.display),
            subtitle: addedAt == null
                ? null
                : Text(
                    'added ${_formatDate(addedAt)}',
                    style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                          color: Theme.of(ctx).colorScheme.outline,
                        ),
                  ),
          ),
          ListTile(
            leading: const Icon(Icons.shopping_bag_outlined),
            title: const Text('Search on Amazon'),
            onTap: () => Navigator.pop(ctx, 'amazon'),
          ),
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text('Edit'),
            onTap: () => Navigator.pop(ctx, 'edit'),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: Text(isLibrary ? 'Remove from library' : 'Remove from wishlist'),
            onTap: () => Navigator.pop(ctx, 'remove'),
          ),
        ],
      ),
    ),
  );

  if (action == null || !context.mounted) return;
  switch (action) {
    case 'amazon':
      final ok = await openAmazonSearch(book, isbn: isbn);
      if (!ok && context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Could not open Amazon')));
      }
    case 'edit':
      await _edit(context, ref, book, isLibrary: isLibrary);
    case 'remove':
      await _remove(context, ref, book, isLibrary: isLibrary);
  }
}

Future<void> _edit(
  BuildContext context,
  WidgetRef ref,
  Book book, {
  required bool isLibrary,
}) async {
  final edited = await showDialog<(String, String)>(
    context: context,
    builder: (ctx) => EditBookDialog(
      title: book.title,
      author: book.author,
    ),
  );
  if (edited == null || !context.mounted) return;

  final repo = ref.read(booksRepositoryProvider);
  final updated = Book(edited.$1, edited.$2);
  var (status, close) = isLibrary
      ? await repo.updateLibrary(book, updated)
      : await repo.updateCheck(book, updated);

  if (status == EditStatus.notFound && context.mounted && close.isNotEmpty) {
    final picked = await CloseMatchPicker.show(
      context,
      query: book.title,
      matches: close,
      verb: 'edit',
    );
    if (picked != null) {
      final current = Book(picked.title, picked.author);
      (status, close) = isLibrary
          ? await repo.updateLibrary(current, updated)
          : await repo.updateCheck(current, updated);
    }
  }

  if (!context.mounted) return;
  switch (status) {
    case EditStatus.duplicate:
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A book with that title already exists')),
      );
      return;
    case EditStatus.emptyTitle:
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Title is required')));
      return;
    case EditStatus.notFound:
    case EditStatus.ok:
      break;
  }
  _invalidate(ref);
}

Future<void> _remove(
  BuildContext context,
  WidgetRef ref,
  Book book, {
  required bool isLibrary,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Remove "${book.title}"?'),
      content: Text(isLibrary
          ? 'This removes it from your library.'
          : 'This removes it from your wishlist.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Remove')),
      ],
    ),
  );
  if (confirmed != true) return;

  final repo = ref.read(booksRepositoryProvider);
  final (removed, close) = isLibrary
      ? await repo.removeFromLibrary(book.title)
      : await repo.removeFromCheck(book.title);

  if (!removed && context.mounted && close.isNotEmpty) {
    final picked = await CloseMatchPicker.show(
      context,
      query: book.title,
      matches: close,
      verb: 'remove',
    );
    if (picked != null) {
      await (isLibrary
          ? repo.removeFromLibrary(picked.title)
          : repo.removeFromCheck(picked.title));
    }
  }

  if (!context.mounted) return;
  _invalidate(ref);
}

void _invalidate(WidgetRef ref) {
  ref.invalidate(allLibraryProvider);
  ref.invalidate(allCheckProvider);
  ref.invalidate(countsProvider);
  ref.invalidate(matchesProvider);
  ref.invalidate(missingProvider);
  ref.invalidate(allWishlistsProvider);
  ref.invalidate(wishlistCountsProvider);
  ref.invalidate(wishlistMembershipsProvider);
}

String _formatDate(DateTime dt) {
  final l = dt.toLocal();
  return '${l.year}-${l.month.toString().padLeft(2, '0')}-${l.day.toString().padLeft(2, '0')}';
}

/// Runs the full add-a-book flow (sheet, duplicate/close-match/library gates,
/// insert, result dialog). For the wishlist, [targetWishlistId] when set adds
/// the book directly to that named wishlist (with a close-match gate scoped to
/// it) instead of offering the "add to a named wishlist too?" picker.
Future<void> addBookFlow(
  BuildContext context,
  WidgetRef ref, {
  required bool isLibrary,
  int? targetWishlistId,
}) async {
  final label = isLibrary ? 'Add to library' : 'Add to wishlist';
  final added = await AddBookSheet.show(context, label);
  if (added == null || !context.mounted) return;
  await addKnownBook(
    context,
    ref,
    book: Book(added.title, added.author),
    isbn: added.isbn,
    isLibrary: isLibrary,
    targetWishlistId: targetWishlistId,
  );
}

/// Adds a book whose title/author are already known (e.g. from a scan or the
/// dashboard check): duplicate/close-match/library gates, insert, optional
/// named-wishlist handling, then the result dialog.
Future<void> addKnownBook(
  BuildContext context,
  WidgetRef ref, {
  required Book book,
  String? isbn,
  required bool isLibrary,
  int? targetWishlistId,
}) async {
  final repo = ref.read(booksRepositoryProvider);

  if (!isLibrary) {
    final (inLibrary, _) = await repo.lookupInLibrary(book.title);
    if (inLibrary != null && context.mounted) {
      final proceed = await showLibraryHitConfirmDialog(context, book: inLibrary);
      if (!proceed || !context.mounted) return;
    }
  }

  final close = isLibrary
      ? await repo.closeMatchesInLibrary(book)
      : await repo.closeMatchesInCheck(book);
  if (close.isNotEmpty && context.mounted) {
    final confirmed = await showCloseMatchConfirmDialog(
        context, matches: close, isLibrary: isLibrary);
    if (!confirmed || !context.mounted) return;
  }

  if (!isLibrary && targetWishlistId != null) {
    final namedClose =
        await repo.closeMatchesInWishlist(targetWishlistId, book);
    if (namedClose.isNotEmpty && context.mounted) {
      final confirmed = await showCloseMatchConfirmDialog(
          context, matches: namedClose, isLibrary: false);
      if (!confirmed || !context.mounted) return;
    }
  }

  final result = isLibrary
      ? await repo.addToLibrary(book, isbn: isbn)
      : await repo.addToCheck(book);

  ref.invalidate(countsProvider);
  ref.invalidate(isLibrary ? allLibraryProvider : allCheckProvider);

  if (!isLibrary && targetWishlistId != null) {
    await repo.addBookToWishlist(targetWishlistId, book.title);
    ref.invalidate(wishlistCountsProvider);
    ref.invalidate(wishlistMembershipsProvider);
    if (result.added != 1) return;
  } else if (!isLibrary && result.added == 1) {
    final lists = await ref.read(wishlistCountsProvider.future);
    if (context.mounted && lists.isNotEmpty) {
      var chosen = await showWishlistPickerDialog(
        context,
        wishlists: lists,
        title: 'Add to a named wishlist too?',
      );
      if (chosen == createNewWishlistId && context.mounted) {
        chosen = await createWishlistFlow(context, ref);
      }
      if (chosen != null && context.mounted) {
        await repo.addBookToWishlist(chosen, book.title);
        ref.invalidate(wishlistCountsProvider);
        ref.invalidate(wishlistMembershipsProvider);
      }
    }
  }

  if (!context.mounted) return;
  await showAddResultDialog(context, result, isLibrary: isLibrary);
}

/// Dialog for editing a book's title and/or author. The title is required.
class EditBookDialog extends StatefulWidget {
  final String title;
  final String author;

  const EditBookDialog({super.key, required this.title, required this.author});

  @override
  State<EditBookDialog> createState() => _EditBookDialogState();
}

class _EditBookDialogState extends State<EditBookDialog> {
  late final TextEditingController _title =
      TextEditingController(text: widget.title);
  late final TextEditingController _author =
      TextEditingController(text: widget.author);
  String? _titleError;

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _titleError = 'Title is required');
      return;
    }
    Navigator.pop(context, (title, _author.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit book'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _title,
            autofocus: true,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: 'Title',
              errorText: _titleError,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _author,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            decoration: const InputDecoration(
              labelText: 'Author (empty clears)',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
