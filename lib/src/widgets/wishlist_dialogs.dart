import 'package:flutter/material.dart';

import '../data/models.dart';

/// Prompts for a new named wishlist. Returns the trimmed name, or null if
/// cancelled.
Future<String?> showCreateWishlistDialog(BuildContext context) {
  return showDialog<String>(
    context: context,
    builder: (_) => const _CreateWishlistDialog(),
  );
}

/// Lists the named wishlists and returns the chosen id, or null if cancelled.
Future<int?> showWishlistPickerDialog(
  BuildContext context, {
  required List<WishlistCount> wishlists,
  String? title,
}) {
  return showDialog<int>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title ?? 'Choose a wishlist'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final w in wishlists)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(w.name),
              onTap: () => Navigator.pop(ctx, w.id),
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

class _CreateWishlistDialog extends StatefulWidget {
  const _CreateWishlistDialog();

  @override
  State<_CreateWishlistDialog> createState() => _CreateWishlistDialogState();
}

class _CreateWishlistDialogState extends State<_CreateWishlistDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Name is required');
      return;
    }
    Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New wishlist'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: 'Name',
          errorText: _error,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Create')),
      ],
    );
  }
}
