import 'package:flutter_test/flutter_test.dart';

import 'package:bookshelf/src/core/matching.dart';

void main() {
  group('normalize', () {
    test('mirrors the desktop behavior', () {
      expect(normalize('The Old Truck'), 'the old truck');
      expect(normalize('the old truck'), 'the old truck');
      expect(normalize('The Old Truck!'), 'the old truck');
      expect(normalize('The    Old   Truck'), 'the old truck');
      expect(normalize('What Can You Do with a Paleta?'), 'what can you do with a paleta');
      expect(normalize('Swirl by Swirl'), 'swirl by swirl');
      expect(normalize('Bee-bim Bop!'), 'bee bim bop');
      expect(normalize('We\'re Going on a Leaf Hunt'), 'we re going on a leaf hunt');
    });
    test('empty stays empty', () {
      expect(normalize(''), '');
      expect(normalize('   '), '');
    });
  });

  group('levenshtein', () {
    test('known distances', () {
      expect(levenshtein('kitten', 'sitting'), 3);
      expect(levenshtein('', 'abc'), 3);
      expect(levenshtein('abc', 'abc'), 0);
      expect(levenshtein('abc', 'abd'), 1);
    });
  });

  group('similarity', () {
    test('identity is 1', () {
      expect(similarity('the old truck', 'the old truck'), 1.0);
    });
    test('similar strings score high', () {
      final s = similarity('little blu truck', 'little blue truck');
      expect(s, greaterThan(0.8));
    });
  });

  group('closeMatches', () {
    test('exact match ranks first', () {
      final titles = ['little blue truck', 'the old truck', 'swimmy'];
      final result = closeMatches('the old truck', titles);
      expect(result.first, 'the old truck');
    });

    test('filters by threshold and limits', () {
      final titles = [
        'little blue truck',
        'the very hungry caterpillar',
        'swimmy',
        'yellow time',
        'the mitten',
        'brave irene',
      ];
      final result = closeMatches('little blu truck', titles);
      expect(result, contains('little blue truck'));
      expect(result.length, lessThanOrEqualTo(5));
    });

    test('no matches returns empty', () {
      expect(closeMatches('zzzz', ['aaaa', 'bbbb']), isEmpty);
    });
  });

  group('isDuplicateTitle', () {
    test('matches typos', () {
      expect(isDuplicateTitle('litle blue truck', 'little blue truck'), isTrue);
      expect(isDuplicateTitle('swimyy', 'swimmy'), isTrue);
    });

    test('matches leading/trailing word variations', () {
      expect(isDuplicateTitle('blue truck', 'little blue truck'), isTrue);
      expect(isDuplicateTitle('little blue truck', 'little blue truck a board book'),
          isTrue);
    });

    test('rejects single-word containment', () {
      for (final t in ['blue', 'truck', 'little']) {
        expect(isDuplicateTitle(t, 'little blue truck'), isFalse,
            reason: '$t should not be a duplicate of Little Blue Truck');
      }
    });

    test('rejects distinct rhyming titles', () {
      for (final t in [
        'raccoon on the moon',
        'crow in the snow',
        'who is on the farm',
      ]) {
        expect(isDuplicateTitle('room on the broom', t), isFalse,
            reason: '$t should not be a duplicate of Room on the Broom');
      }
    });

    test('exact matches are excluded', () {
      expect(isDuplicateTitle('little blue truck', 'little blue truck'), isFalse);
    });
  });

  group('duplicateMatches', () {
    test('filters normalized titles', () {
      final titles = [
        'little blue truck',
        'raccoon on the moon',
        'blue truck',
      ];
      final result = duplicateMatches('litle blue truck', titles);
      expect(result, containsAll(['little blue truck', 'blue truck']));
      expect(result, isNot(contains('raccoon on the moon')));
    });
  });
}
