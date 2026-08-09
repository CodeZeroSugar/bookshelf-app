import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/export.dart';
import '../../core/import.dart';
import '../../core/providers.dart';
import '../../data/models.dart';

const _importHelpText = 'A JSON file of books. "title" is required and '
    'non-empty; "author" is optional. Unknown fields are rejected, so a '
    'single bad entry fails the whole import.';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text('Appearance', style: theme.textTheme.titleSmall),
          ),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: const Text('Theme'),
            subtitle: Text(_themeLabel(ref.watch(themeModeProvider))),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _chooseTheme(context, ref),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text('Export', style: theme.textTheme.titleSmall),
          ),
          ListTile(
            leading: const Icon(Icons.ios_share),
            title: const Text('Export Library'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _exportLibrary(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.ios_share),
            title: const Text('Export Wishlist'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _exportWishlist(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.ios_share),
            title: const Text('Export Missing'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _exportMissing(context, ref),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Row(
              children: [
                Text('Import', style: theme.textTheme.titleSmall),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.info_outline, size: 18),
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Import format',
                  onPressed: () => _showImportHelp(context),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.file_open),
            title: const Text('Import JSON into library'),
            subtitle: const Text('Strict format: title required, no unknown keys'),
            onTap: () => _import(context, ref, isLibrary: true),
          ),
          ListTile(
            leading: const Icon(Icons.file_open),
            title: const Text('Import JSON into wishlist'),
            subtitle: const Text('Same format as the desktop export'),
            onTap: () => _import(context, ref, isLibrary: false),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text('Danger zone', style: theme.textTheme.titleSmall),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('Clear library'),
            onTap: () => _clear(context, ref, 'library'),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('Clear wishlist'),
            onTap: () => _clear(context, ref, 'check'),
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever),
            title: const Text('Clear everything'),
            subtitle: const Text('Deletes library and wishlist'),
            onTap: () => _clear(context, ref, 'all'),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text('About', style: theme.textTheme.titleSmall),
          ),
          ListTile(
            leading: const Icon(Icons.star_outline),
            title: const Text('Rate Bookshelf'),
            subtitle: const _VersionText(),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.auto_stories_outlined),
            title: const Text('More about Bookshelf'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Help and Feedback'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/help'),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text('Bookshelf · offline · data stays on this device',
                style: theme.textTheme.bodySmall),
          ),
        ],
      ),
    );
  }

  Future<void> _exportLibrary(BuildContext context, WidgetRef ref) async {
    final result = await _showExportOptions(context, 'Export Library');
    if (result == null || !context.mounted) return;
    final books = (await ref.read(booksRepositoryProvider).allLibrary())
        .map((e) => e.book)
        .toList();
    if (!context.mounted) return;
    await _shareExport(context, books, baseName: 'library', format: result.$1);
  }

  Future<void> _exportMissing(BuildContext context, WidgetRef ref) async {
    final result = await _showExportOptions(context, 'Export Missing');
    if (result == null || !context.mounted) return;
    final books = (await ref.read(booksRepositoryProvider).missing())
        .map((e) => e.book)
        .toList();
    if (!context.mounted) return;
    await _shareExport(context, books, baseName: 'missing', format: result.$1);
  }

  Future<void> _exportWishlist(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(booksRepositoryProvider);
    final counts = await ref.read(wishlistCountsProvider.future);
    final allCount = (await ref.read(countsProvider.future)).check;
    if (!context.mounted) return;
    final result = await _showExportOptions(
      context,
      'Export Wishlist',
      wishlistCounts: counts,
      allCount: allCount,
    );
    if (result == null || !context.mounted) return;

    final wishlistId = result.$2;
    final List<Book> books;
    var baseName = 'wishlist';
    if (wishlistId != null) {
      final name = counts.firstWhere((c) => c.id == wishlistId).name;
      books = (await repo.booksInWishlist(wishlistId))
          .map((e) => e.book)
          .toList();
      baseName = 'wishlist_${_slugify(name)}';
    } else {
      books =
          (await repo.allCheckAgainst()).map((e) => e.book).toList();
    }
    if (!context.mounted) return;
    await _shareExport(context, books, baseName: baseName, format: result.$1);
  }

  /// Combined export-options window: an optional wishlist selector plus
  /// JSON/CSV/Cancel. Returns (format, wishlistId) where wishlistId is null
  /// for the All list, or null if cancelled. No selector is shown when there
  /// are no named wishlists (the All list is the only option).
  Future<(String, int?)?> _showExportOptions(
    BuildContext context,
    String title, {
    List<WishlistCount> wishlistCounts = const [],
    int allCount = 0,
  }) {
    return showDialog<(String, int?)>(
      context: context,
      builder: (ctx) => _ExportOptionsDialog(
        title: title,
        wishlistCounts: wishlistCounts,
        allCount: allCount,
      ),
    );
  }

  Future<void> _shareExport(BuildContext context, List<Book> books,
      {required String baseName, required String format}) async {
    final content = switch (format) {
      'json' => encodeJson(books),
      'csv' => encodeCsv(books),
      _ => encodeText(books),
    };
    final mime = format == 'json'
        ? 'application/json'
        : format == 'csv'
            ? 'text/csv'
            : 'text/plain';
    final file = XFile.fromData(
      utf8.encode(content),
      mimeType: mime,
      name: '$baseName.$format',
    );
    await SharePlus.instance.share(
      ShareParams(files: [file], subject: 'Bookshelf $baseName export'),
    );
  }

  String _slugify(String name) {
    final slug = name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    return slug.isEmpty ? 'wishlist' : slug;
  }

  Future<void> _import(
      BuildContext context, WidgetRef ref, {required bool isLibrary}) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.isEmpty) return;
    final path = result.files.single.path;
    if (path == null) return;

    final String content;
    try {
      content = await File(path).readAsString();
    } catch (e) {
      if (context.mounted) _toast(context, 'Could not read file: $e');
      return;
    }

    final List<Book> books;
    try {
      books = parseBooksJson(content);
    } on ImportException catch (e) {
      if (context.mounted) _toast(context, e.message);
      return;
    }

    final repo = ref.read(booksRepositoryProvider);
    var added = 0;
    var skipped = 0;
    for (final b in books) {
      final AddResult res;
      if (isLibrary) {
        res = await repo.addToLibrary(b);
      } else {
        res = await repo.addToCheck(b);
      }
      added += res.added;
      skipped += res.skipped;
    }
    _invalidate(ref);
    if (context.mounted) {
      _toast(context, 'Imported $added, skipped $skipped already-present');
    }
  }

  Future<void> _clear(BuildContext context, WidgetRef ref, String scope) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear data?'),
        content: Text(switch (scope) {
          'library' => 'This removes all books from your library.',
          'check' => 'This removes all books from your wishlist.',
          _ => 'This removes everything from both lists.',
        }),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(booksRepositoryProvider).clear(scope);
    _invalidate(ref);
  }

  void _invalidate(WidgetRef ref) {
    ref.invalidate(allLibraryProvider);
    ref.invalidate(allCheckProvider);
    ref.invalidate(countsProvider);
    ref.invalidate(matchesProvider);
    ref.invalidate(missingProvider);
  }

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _chooseTheme(BuildContext context, WidgetRef ref) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => _ChooseThemeDialog(
        initial: ref.read(themeModeProvider),
      ),
    );
  }

  String _themeLabel(ThemeMode mode) => switch (mode) {
        ThemeMode.light => 'Light',
        ThemeMode.dark => 'Dark',
        ThemeMode.system => 'System',
      };

  Future<void> _showImportHelp(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Import format'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(_importHelpText),
              const SizedBox(height: 12),
              Text(
                encodeJson(const [
                  Book('The Old Truck', 'Jerome and Jarrett Pumphrey'),
                  Book('Swirl by Swirl', ''),
                ]),
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

/// Combined export-options dialog: an optional wishlist selector (the All
/// list plus any named wishlists) with JSON/CSV/Cancel buttons. Pops with
/// (format, wishlistId) where wishlistId is null for the All list.
class _ExportOptionsDialog extends StatefulWidget {
  final String title;
  final List<WishlistCount> wishlistCounts;
  final int allCount;

  const _ExportOptionsDialog({
    required this.title,
    required this.wishlistCounts,
    required this.allCount,
  });

  @override
  State<_ExportOptionsDialog> createState() => _ExportOptionsDialogState();
}

class _ExportOptionsDialogState extends State<_ExportOptionsDialog> {
  static const _all = -1;
  int _selected = _all;
  bool get _showSelector => widget.wishlistCounts.isNotEmpty;

  void _export(String format) {
    Navigator.pop(
      context,
      (format, _selected == _all ? null : _selected),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(widget.title),
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
      actionsPadding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_showSelector) ...[
              Text('Which wishlist?', style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              _row(
                title: 'All Wishlist Books',
                subtitle: '${widget.allCount} books',
                value: _all,
              ),
              for (final w in widget.wishlistCounts)
                _row(
                  title: w.name,
                  subtitle: '${w.count} ${w.count == 1 ? 'book' : 'books'}',
                  value: w.id,
                ),
              const SizedBox(height: 12),
            ],
            Text('Choose an export format', style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(onPressed: () => _export('json'), child: const Text('JSON')),
                TextButton(onPressed: () => _export('csv'), child: const Text('CSV')),
                FilledButton(onPressed: () => _export('txt'), child: const Text('Text')),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
      ],
    );
  }

  Widget _row({
    required String title,
    required String subtitle,
    required int value,
  }) {
    final theme = Theme.of(context);
    final selected = _selected == value;
    return ListTile(
      dense: true,
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: selected ? theme.colorScheme.primary : null,
      ),
      onTap: () => setState(() => _selected = value),
    );
  }
}

/// The installed app version, rendered as "Current version: x".
class _VersionText extends StatelessWidget {
  const _VersionText();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        final info = snapshot.data;
        if (info == null) return const SizedBox.shrink();
        final v = info.buildNumber.isEmpty
            ? info.version
            : '${info.version} (${info.buildNumber})';
        return Text('Current version: $v');
      },
    );
  }
}

/// Light/dark/system picker. Applies the selection on OK only.
class _ChooseThemeDialog extends ConsumerStatefulWidget {
  final ThemeMode initial;

  const _ChooseThemeDialog({required this.initial});

  @override
  ConsumerState<_ChooseThemeDialog> createState() => _ChooseThemeDialogState();
}

class _ChooseThemeDialogState extends ConsumerState<_ChooseThemeDialog> {
  late ThemeMode _selected = widget.initial;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('Choose theme'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final mode in ThemeMode.values)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(switch (mode) {
                ThemeMode.light => 'Light',
                ThemeMode.dark => 'Dark',
                ThemeMode.system => 'System (follow device)',
              }),
              trailing: Icon(
                _selected == mode
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: _selected == mode ? theme.colorScheme.primary : null,
              ),
              onTap: () => setState(() => _selected = mode),
            ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            ref.read(themeModeProvider.notifier).set(_selected);
            Navigator.pop(context);
          },
          child: const Text('OK'),
        ),
      ],
    );
  }
}
