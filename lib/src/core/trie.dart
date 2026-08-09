import '../data/models.dart';
import 'matching.dart';

/// Character-level trie over the words of normalized titles. Each node maps a
/// letter to the next node and records the entry ids whose words pass through
/// it, so a prefix lookup returns every entry with a word starting with that
/// prefix.
class TitleTrie {
  final _Node _root = _Node();

  TitleTrie.build(Iterable<CheckEntry> entries) {
    for (final e in entries) {
      for (final word in normalize(e.book.title).split(' ')) {
        if (word.isNotEmpty) _insert(word, e.id);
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

/// Hybrid wishlist search: trie prefix/word autocomplete first, merged with
/// fuzzy close-match suggestions (deduplicated, appended after the trie hits).
/// An empty query returns everything.
List<CheckEntry> searchWishlistEntries(
    List<CheckEntry> entries, TitleTrie trie, String query) {
  final norm = normalize(query);
  if (norm.isEmpty) return entries;

  final words = norm.split(' ').where((w) => w.isNotEmpty).toList();
  Set<int>? trieIds;
  for (final w in words) {
    final ids = trie.search(w);
    trieIds = trieIds == null ? ids : trieIds.intersection(ids);
    if (trieIds.isEmpty) break;
  }
  final trieHits = [
    for (final e in entries)
      if (trieIds?.contains(e.id) ?? false) e,
  ];

  final norms = entries.map((e) => normalize(e.book.title)).toList();
  final fuzzy =
      closeMatches(norm, norms, limit: norms.isEmpty ? 1 : norms.length);
  final fuzzyHits = [
    for (final m in fuzzy)
      for (final e in entries)
        if (normalize(e.book.title) == m && !trieIds!.contains(e.id)) e,
  ];

  return [...trieHits, ...fuzzyHits];
}
