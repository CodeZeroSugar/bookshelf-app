import 'package:flutter/material.dart';

import '../data/models.dart';

/// A list row for a book, showing "Title by Author" with an optional subtitle
/// (e.g. the date it was added to the library). When [showSelector] is true a
/// radial dot indicates [selected] for multi-select modes.
class BookTile extends StatelessWidget {
  final Book book;
  final String? subtitle;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool showSelector;
  final bool selected;

  const BookTile({
    super.key,
    required this.book,
    this.subtitle,
    this.onTap,
    this.onLongPress,
    this.showSelector = false,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: showSelector
          ? Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: selected ? theme.colorScheme.primary : null,
            )
          : null,
      title: Text(book.title, style: theme.textTheme.titleMedium),
      subtitle: book.author.isEmpty
          ? subtitle == null
              ? null
              : Text(subtitle!)
          : Text(subtitle == null ? book.author : '$subtitle · ${book.author}'),
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}
