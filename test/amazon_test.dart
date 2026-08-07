import 'package:bookshelf/src/core/amazon.dart';
import 'package:bookshelf/src/data/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses ISBN when available', () {
    final uri = amazonSearchUri(
      const Book('Swimmy', 'Leo Lionni'),
      isbn: '9780306406157',
    );
    expect(uri.toString(), 'https://www.amazon.com/s?k=9780306406157');
  });

  test('falls back to title and author', () {
    final uri = amazonSearchUri(const Book('Swimmy', 'Leo Lionni'));
    expect(uri.toString(), 'https://www.amazon.com/s?k=Swimmy+Leo+Lionni');
  });

  test('omits empty author', () {
    final uri = amazonSearchUri(const Book('Swimmy', ''));
    expect(uri.toString(), 'https://www.amazon.com/s?k=Swimmy');
  });
}
