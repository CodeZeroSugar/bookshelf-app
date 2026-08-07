/// Validates ISBN-13/EAN-13 and ISBN-10 strings and normalizes them for
/// lookup (hyphens/spaces stripped). A scanned UPC-A is converted to its
/// ISBN-13 "Bookland" form so it can be looked up like any other ISBN.
class Isbn {
  /// Returns the normalized ISBN (13 or 10 digits) or null if invalid.
  static String? normalize(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9Xx]'), '');
    if (digits.length == 13 && isValidIsbn13(digits)) return digits;
    if (digits.length == 10 && isValidIsbn10(digits)) return digits.toUpperCase();
    if (digits.length == 12) return upcToIsbn13(digits);
    if (digits.length == 13 && digits.startsWith('0')) {
      return upcToIsbn13(digits.substring(1));
    }
    return null;
  }

  static bool isValidIsbn13(String s) {
    if (s.length != 13 || !RegExp(r'^[0-9]+$').hasMatch(s)) return false;
    return _isbn13CheckDigit(s.substring(0, 12)) == s[12];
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

  /// Converts a 12-digit UPC-A to its ISBN-13 form. A book's UPC-A is its
  /// EAN-13 with the leading "9" dropped (the check digit is the EAN-13 check
  /// digit), so this re-adds the "9" and validates the result as an ISBN-13.
  /// Returns null if it does not validate.
  static String? upcToIsbn13(String upc) {
    final digits = upc.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length != 12) return null;
    final isbn13 = '9$digits';
    return isValidIsbn13(isbn13) ? isbn13 : null;
  }

  static String _isbn13CheckDigit(String first12) {
    var sum = 0;
    for (var i = 0; i < 12; i++) {
      final d = int.parse(first12[i]);
      sum += i.isEven ? d : d * 3;
    }
    return '${(10 - sum % 10) % 10}';
  }
}
