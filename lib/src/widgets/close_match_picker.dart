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
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: matches.length,
                itemBuilder: (_, i) => ListTile(
                  title: Text(matches[i].display),
                  onTap: () => Navigator.pop(ctx, matches[i]),
                ),
              ),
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
