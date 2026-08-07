import 'package:flutter/material.dart';

import '../data/models.dart';

/// Dialog listing close matches found while adding a book, asking whether to
/// add it anyway. Returns true to add, false to cancel.
Future<bool> showCloseMatchConfirmDialog(
  BuildContext context, {
  required List<Book> matches,
  required bool isLibrary,
}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Close match found'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(isLibrary
              ? 'A similar book is already in your library:'
              : 'A similar book is already on your wishlist:'),
          const SizedBox(height: 8),
          for (final m in matches)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(m.display),
            ),
          const SizedBox(height: 8),
          Text('Add it anyway?'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Add anyway'),
        ),
      ],
    ),
  ).then((confirmed) => confirmed ?? false);
}
