import 'package:flutter/material.dart';

import '../../data/models.dart';

/// The action a user picks after checking a book.
enum CheckBookChoice { addLibrary, addWishlist, amazon }

/// Shows the options after checking a book. When the book already exists in
/// the user's data, only Amazon/Cancel are offered (with a note on where it
/// lives). Returns the chosen action or null for cancel.
Future<CheckBookChoice?> showCheckBookOptions(
  BuildContext context, {
  required Book book,
  bool inLibrary = false,
  bool inWishlist = false,
}) {
  final exists = inLibrary || inWishlist;
  return showModalBottomSheet<CheckBookChoice>(
    context: context,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.menu_book),
            title: Text(book.display),
            subtitle: Text(
              exists ? _where(inLibrary, inWishlist) : 'Not in Library or Wishlist',
            ),
          ),
          if (!exists) ...[
            ListTile(
              leading: const Icon(Icons.collections_bookmark_outlined),
              title: const Text('Add to Library'),
              onTap: () => Navigator.pop(ctx, CheckBookChoice.addLibrary),
            ),
            ListTile(
              leading: const Icon(Icons.checklist),
              title: const Text('Add to Wishlist'),
              onTap: () => Navigator.pop(ctx, CheckBookChoice.addWishlist),
            ),
          ],
          ListTile(
            leading: const Icon(Icons.shopping_bag_outlined),
            title: const Text('Search on Amazon'),
            onTap: () => Navigator.pop(ctx, CheckBookChoice.amazon),
          ),
          ListTile(
            leading: const Icon(Icons.close),
            title: const Text('Cancel'),
            onTap: () => Navigator.pop(ctx),
          ),
        ],
      ),
    ),
  );
}

String _where(bool inLibrary, bool inWishlist) {
  if (inLibrary && inWishlist) {
    return 'Already in your library and on your wishlist';
  }
  if (inLibrary) return 'Already in your library';
  return 'Already on your wishlist';
}
