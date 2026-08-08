import 'package:flutter/material.dart';

/// Versioned release notes, drafted from the repository history.
class ChangelogScreen extends StatelessWidget {
  const ChangelogScreen({super.key});

  static const _entries = [
    (
      '1.0.0',
      'Initial release',
      [
        'Library and Wishlist with duplicate and close-match detection',
        'Barcode scanning (EAN-13/UPC-A) with Open Library lookup',
        'Named wishlists with multi-select add and remove',
        'Compare: matches and missing, grouped by wishlist',
        'Search your library and wishlist',
        'Amazon price search from any book',
        'Export (JSON, CSV, Text) and strict JSON import',
        'App icon and literary Playfair Display title',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Changelog')),
      body: ListView(
        children: [
          for (final (version, title, notes) in _entries)
            ExpansionTile(
              title: Text('$version — $title'),
              initiallyExpanded: true,
              children: [
                for (final note in notes)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.check, size: 16),
                    title: Text(note),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
