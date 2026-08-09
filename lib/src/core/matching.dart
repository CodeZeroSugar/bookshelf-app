import 'dart:math' as math;

/// Lowercases a title, strips punctuation, and collapses whitespace so that
/// "The Old Truck!", "the old truck", and "The    Old Truck" all match.
String normalize(String title) {
  final lowered = title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9 ]'), ' ');
  return lowered
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .join(' ');
}

/// Damerau–Levenshtein-style edit distance (classic Levenshtein is enough for
/// close-match suggestions).
int levenshtein(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;

  final prev = List<int>.generate(b.length + 1, (i) => i);
  final curr = List<int>.filled(b.length + 1, 0);
  for (var i = 1; i <= a.length; i++) {
    curr[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
      curr[j] = math.min(
        math.min(curr[j - 1] + 1, prev[j] + 1),
        prev[j - 1] + cost,
      );
    }
    prev.setAll(0, curr);
  }
  return curr[b.length];
}

/// Similarity in [0,1] based on edit distance over the longer string.
double similarity(String a, String b) {
  if (a == b) return 1.0;
  final maxLen = math.max(a.length, b.length);
  if (maxLen == 0) return 1.0;
  return 1.0 - levenshtein(a, b) / maxLen;
}

/// Ranks [titles] (already normalized) by similarity to [query] (already
/// normalized), returning the top [limit] that clear [minSimilarity].
/// Exact normalized equality is always ranked first.
List<String> closeMatches(
  String query,
  List<String> titles, {
  int limit = 5,
  double minSimilarity = 0.5,
}) {
  final scored = <(double, String)>[];
  for (final t in titles) {
    if (t == query) {
      scored.add((1.0, t));
      continue;
    }
    final s = similarity(query, t);
    if (s >= minSimilarity) {
      scored.add((s, t));
    }
  }
  scored.sort((a, b) {
    final c = b.$1.compareTo(a.$1);
    return c != 0 ? c : a.$2.compareTo(b.$2);
  });
  return scored.take(limit).map((e) => e.$2).toList();
}

/// Tight same-book check for add-validation: near-identical titles (typo-level
/// similarity) or one title being the other with extra leading/trailing words
/// (a 2+ word sequence of one contained within the other). Exact matches are
/// handled elsewhere.
bool isDuplicateTitle(String a, String b) {
  if (a == b) return false;
  if (similarity(a, b) >= 0.8) return true;
  return _containsWordSequence(a, b) || _containsWordSequence(b, a);
}

/// Normalized titles that would count as the same book as [query].
List<String> duplicateMatches(String query, List<String> titles) =>
    [for (final t in titles) if (isDuplicateTitle(query, t)) t];

/// Whether [a] (at least two words) appears in order inside [b].
bool _containsWordSequence(String a, String b) {
  final wa = a.split(' ');
  final wb = b.split(' ');
  if (wa.length < 2 || wa.length > wb.length) return false;
  for (var i = 0; i + wa.length <= wb.length; i++) {
    var match = true;
    for (var j = 0; j < wa.length; j++) {
      if (wb[i + j] != wa[j]) {
        match = false;
        break;
      }
    }
    if (match) return true;
  }
  return false;
}
