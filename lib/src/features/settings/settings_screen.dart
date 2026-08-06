import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/export.dart';
import '../../core/import.dart';
import '../../core/providers.dart';
import '../../data/models.dart';

enum _ExportList { library, check, missing }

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
            child: Text('Export', style: theme.textTheme.titleSmall),
          ),
          for (final list in _ExportList.values)
            _exportRow(context, ref, list),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text('Import', style: theme.textTheme.titleSmall),
          ),
          ListTile(
            leading: const Icon(Icons.file_open),
            title: const Text('Import JSON into library'),
            subtitle: const Text('Strict format: title required, no unknown keys'),
            onTap: () => _import(context, ref, isLibrary: true),
          ),
          ListTile(
            leading: const Icon(Icons.file_open),
            title: const Text('Import JSON into check list'),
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
            title: const Text('Clear check list'),
            onTap: () => _clear(context, ref, 'check'),
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever),
            title: const Text('Clear everything'),
            subtitle: const Text('Deletes library and check list'),
            onTap: () => _clear(context, ref, 'all'),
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

  Widget _exportRow(BuildContext context, WidgetRef ref, _ExportList list) {
    final label = switch (list) {
      _ExportList.library => 'Library',
      _ExportList.check => 'Check list',
      _ExportList.missing => 'Missing',
    };
    return ListTile(
      leading: const Icon(Icons.ios_share),
      title: Text('Export $label'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(onPressed: () => _export(context, ref, list, 'json'), child: const Text('JSON')),
          TextButton(onPressed: () => _export(context, ref, list, 'csv'), child: const Text('CSV')),
        ],
      ),
    );
  }

  Future<void> _export(
      BuildContext context, WidgetRef ref, _ExportList list, String format) async {
    final repo = ref.read(booksRepositoryProvider);
    final List<Book> books = switch (list) {
      _ExportList.library => (await repo.allLibrary()).map((e) => e.book).toList(),
      _ExportList.check => (await repo.allCheckAgainst()).map((e) => e.book).toList(),
      _ExportList.missing => (await repo.missing()).map((e) => e.book).toList(),
    };
    final name = switch (list) {
      _ExportList.library => 'library',
      _ExportList.check => 'check_list',
      _ExportList.missing => 'missing',
    };
    final content = format == 'json' ? encodeJson(books) : encodeCsv(books);
    final mime = format == 'json' ? 'application/json' : 'text/csv';
    final file = XFile.fromData(
      utf8.encode(content),
      mimeType: mime,
      name: '$name.$format',
    );
    await SharePlus.instance.share(
      ShareParams(files: [file], subject: 'Bookshelf $name export'),
    );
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
          'check' => 'This removes all books from the check-against list.',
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
}
