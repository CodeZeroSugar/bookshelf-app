/// Validates ISBN-13/EAN-13 and ISBN-10 strings and normalizes them for
/// lookup (hyphens/spaces stripped).
class Isbn {
  /// Returns the normalized ISBN (13 or 10 digits) or null if invalid.
  static String? normalize(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9Xx]'), '');
    if (digits.length == 13 && isValidIsbn13(digits)) return digits;
    if (digits.length == 10 && isValidIsbn10(digits)) return digits.toUpperCase();
    return null;
  }

  static bool isValidIsbn13(String s) {
    if (s.length != 13 || !RegExp(r'^[0-9]+$').hasMatch(s)) return false;
    var sum = 0;
    for (var i = 0; i < 12; i++) {
      final d = int.parse(s[i]);
      sum += i.isEven ? d : d * 3;
    }
    return (10 - sum % 10) % 10 == int.parse(s[12]);
  }

  static bool isValidIsbn10(String s) {
    s = s.toUpperCase();
    if (s.length != 10 || !RegExp(r'^[0-9]{9}[0-9X]$').hasMatch(s)) return false;
    var sum = 0;
    for (var i = 0; i < 9; i++) {
      sum += int.parse(s[i]) * (10 - i);
    }
    final last = s[9] == 'X' ? 10 : int.parse(s[9]);
    return (sum + last) % 11 == 0;
  }
}
