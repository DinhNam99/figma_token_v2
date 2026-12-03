import 'package:flutter_test/flutter_test.dart';

import '../../tool/tokens/model.dart';
import '../../tool/tokens/names.dart';

void main() {
  group('toIdentifier', () {
    const cases = {
      'surface-container-low': 'surfaceContainerLow',
      'on-primary': 'onPrimary',
      'lg-emphasized': 'lgEmphasized',
      'Bright gradient-5': 'brightGradient5',
      'Bright gradient-99': 'brightGradient99',
      '_Opacity-disabled': 'opacityDisabled',
      'corner_extra_small': 'cornerExtraSmall',
      'opacity-8': 'opacity8',
      'x-large': 'xLarge',
      'Neutral Variant': 'neutralVariant',
      'NI02': 'nI02',
    };

    for (final entry in cases.entries) {
      test('${entry.key} -> ${entry.value}', () {
        expect(toIdentifier(entry.key), entry.value);
      });
    }

    test('prefixes digit-leading identifiers', () {
      expect(toIdentifier('5'), 'v5');
    });

    test('rejects reserved words', () {
      expect(() => toIdentifier('class'), throwsA(isA<TokenException>()));
    });

    test('rejects keys without alphanumeric characters', () {
      expect(() => toIdentifier('---'), throwsA(isA<TokenException>()));
    });
  });

  group('toTypeName', () {
    test('produces UpperCamelCase', () {
      expect(toTypeName('gradient-bright'), 'GradientBright');
      expect(toTypeName('nissan'), 'Nissan');
    });
  });

  group('ensureUnique', () {
    test('accepts distinct names', () {
      ensureUnique(['a', 'b'], 'test');
    });

    test('rejects collisions', () {
      expect(
        () => ensureUnique(['a', 'a'], 'test'),
        throwsA(
          isA<TokenException>().having(
            (error) => error.message,
            'message',
            contains('Duplicate identifier'),
          ),
        ),
      );
    });
  });

  group('canonicalKey', () {
    test('ignores casing and separators', () {
      expect(
        canonicalKey(['State Layers', 'onPrimary', 'Light', 'opacity-8']),
        canonicalKey(['state-layers', 'on-primary', 'light', 'opacity-8']),
      );
    });
  });
}
