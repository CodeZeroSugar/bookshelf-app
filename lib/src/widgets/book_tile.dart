import 'package:flutter/material.dart';

import '../data/models.dart';

/// A list row for a book, showing "Title by Author" with an optional subtitle
/// (e.g. the date it was added to the library).
class BookTile extends StatelessWidget {
  final Book book;
  final String? subtitle;
  final VoidCallback? onTap;

  const BookTile({
    super.key,
    required this.book,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      title: Text(book.title, style: theme.textTheme.titleMedium),
      subtitle: book.author.isEmpty
          ? subtitle == null
              ? null
              : Text(subtitle!)
          : Text(subtitle == null ? book.author : '$subtitle · ${book.author}'),
      onTap: onTap,
    );
  }
}
