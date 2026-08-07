import 'package:flutter/material.dart';

import '../data/models.dart';

/// Shows the outcome of adding a book: added, duplicate (already owned), and
/// any check-against hit.
Future<void> showAddResultDialog(
  BuildContext context,
  AddResult res, {
  required bool isLibrary,
}) {
  final lines = <String>[];
  final title = res.existing?.book.title ?? res.hit?.checkTitle ?? 'Book';

  if (res.added == 1) {
    lines.add('Added to ${isLibrary ? 'your library' : 'the wishlist'}.');
  }
  if (res.existing != null) {
    final e = res.existing!;
    final author = e.book.author.isEmpty ? '' : ' (by ${e.book.author})';
    final list = isLibrary ? 'your library' : 'your wishlist';
    lines.add(
        '"$title" is already in $list$author, added ${e.addedAt.toLocal().year}-${_two(e.addedAt.toLocal().month)}-${_two(e.addedAt.toLocal().day)}.');
  }
  if (res.hit != null) {
    lines.add(
        'MATCH: "$title" is on your wishlist${res.hit!.checkAuthor.isEmpty ? '' : ' (${res.hit!.checkAuthor})'}.');
  }

  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(res.added == 1 ? 'Added' : 'Already present'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [for (final l in lines) Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: Text(l))],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

String _two(int n) => n.toString().padLeft(2, '0');
