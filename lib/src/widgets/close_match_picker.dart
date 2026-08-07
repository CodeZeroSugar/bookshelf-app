import 'package:flutter/material.dart';

import '../data/models.dart';

/// Dialog listing close matches so the user can pick one, e.g. after a typo.
/// Returns the picked [Book] or null if cancelled.
class CloseMatchPicker {
  static Future<Book?> show(
    BuildContext context, {
    required String query,
    required List<Book> matches,
    required String verb,
  }) {
    return showDialog<Book>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('No exact match for "$query"'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Close matches — pick one to $verb:'),
            const SizedBox(height: 8),
            for (final m in matches)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(m.display),
                onTap: () => Navigator.pop(ctx, m),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
