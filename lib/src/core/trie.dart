import '../data/models.dart';
import 'matching.dart';

/// Character-level trie over the words of normalized titles. Each node maps a
/// letter to the next node and records the ids whose words pass through it, so
/// a prefix lookup returns every entry with a word starting with that prefix.
class TitleTrie {
  final _Node _root = _Node();

  TitleTrie.buildFrom(Iterable<(int, String)> idTitlePairs) {
    for (final (id, title) in idTitlePairs) {
      for (final word in normalize(title).split(' ')) {
        if (word.isNotEmpty) _insert(word, id);
      }
    }
  }

  void _insert(String word, int id) {
    var node = _root;
    node.ids.add(id);
    for (final ch in word.split('')) {
      node = node.children.putIfAbsent(ch, () => _Node());
      node.ids.add(id);
    }
  }

  /// Entry ids whose titles contain a word starting with [prefix].
  Set<int> search(String prefix) {
    var node = _root;
    for (final ch in prefix.split('')) {
      final next = node.children[ch];
      if (next == null) return const {};
      node = next;
    }
    return node.ids;
  }
}

class _Node {
  final Map<String, _Node> children = {};
  final Set<int> ids = {};
}

/// Hybrid search over any list of items with an id and a title: trie
/// prefix/word autocomplete first, merged with fuzzy close-match suggestions
/// (deduplicated, appended after the trie hits). An empty query returns
/// everything.
List<T> hybridSearch<T>(
  List<T> items,
  String Function(T) titleOf,
  int Function(T) idOf,
  TitleTrie trie,
  String query,
) {
  final norm = normalize(query);
  if (norm.isEmpty) return items;

  final words = norm.split(' ').where((w) => w.isNotEmpty).toList();
  Set<int>? trieIds;
  for (final w in words) {
    final ids = trie.search(w);
    trieIds = trieIds == null ? ids : trieIds.intersection(ids);
    if (trieIds.isEmpty) break;
  }
  final trieHits = [
    for (final e in items)
      if (trieIds?.contains(idOf(e)) ?? false) e,
  ];

  final titles = items.map((e) => normalize(titleOf(e))).toList();
  final fuzzy = closeMatches(norm, titles,
      limit: titles.isEmpty ? 1 : titles.length);
  final byNorm = <String, List<T>>{};
  for (final e in items) {
    byNorm.putIfAbsent(normalize(titleOf(e)), () => <T>[]).add(e);
  }
  final fuzzyHits = [
    for (final m in fuzzy)
      for (final e in byNorm[m] ?? <T>[])
        if (!trieIds!.contains(idOf(e))) e,
  ];

  return [...trieHits, ...fuzzyHits];
}

/// Convenience wrapper for wishlist entries.
TitleTrie wishlistTrie(Iterable<CheckEntry> entries) =>
    TitleTrie.buildFrom([for (final e in entries) (e.id, e.book.title)]);

/// Convenience wrapper for wishlist entries.
List<CheckEntry> searchWishlistEntries(
    List<CheckEntry> entries, TitleTrie trie, String query) {
  return hybridSearch(
    entries,
    (e) => e.book.title,
    (e) => e.id,
    trie,
    query,
  );
}
