import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../tool/tokens/loader.dart';
import '../../tool/tokens/model.dart';
import 'test_support.dart';

void main() {
  group('loadTokenSet', () {
    test('loads every registered file with the expected leaf counts', () {
      final set = loadTokenSet(repoTokensDir);

      expect(set.files, hasLength(10));
      expect(
        set.fileTokens('color/primitive/nissan_primitive.tokens.json'),
        hasLength(108),
      );
      expect(
        set.fileTokens('color/primitive/infiniti_primitive.tokens.json'),
        hasLength(108),
      );
      expect(
        set.fileTokens('color/primitive/brand/nissan_brand.tokens.json'),
        hasLength(402),
      );
      expect(
        set.fileTokens('color/primitive/brand/infiniti_brand.tokens.json'),
        hasLength(402),
      );
      expect(
        set.fileTokens('color/semantic/light.tokens.json'),
        hasLength(220),
      );
      expect(set.fileTokens('color/semantic/dark.tokens.json'), hasLength(220));
      expect(set.fileTokens('typescale/nissan.tokens.json'), hasLength(150));
      expect(set.fileTokens('typescale/infiniti.tokens.json'), hasLength(150));
      expect(set.fileTokens('typescale/value.tokens.json'), hasLength(30));
      expect(set.fileTokens('number/value.tokens.json'), hasLength(22));

      final total = set.files.values.expand((file) => file.tokens).length;
      expect(total, 1812);
    });

    test('preserves Figma extensions and alias targets', () {
      final set = loadTokenSet(repoTokensDir);
      final tokens = set.fileTokens('color/semantic/light.tokens.json');
      final primary = tokens.firstWhere(
        (token) => token.pointer == 'schemes/primary',
      );

      expect(primary.aliasTarget, 'Schemes/Primary/40');
      expect(primary.aliasSet, 'Brand');
      expect(primary.extensions['com.figma.variableId'], isA<String>());
    });

    test('rejects an unregistered token file', () {
      final temp = createTempProject();
      addTearDown(() => temp.deleteSync(recursive: true));
      File(
        p.join(temp.path, 'tokens', 'extra.tokens.json'),
      ).writeAsStringSync('{}');

      expect(
        () => loadTokenSet(p.join(temp.path, 'tokens')),
        throwsA(
          isA<TokenException>().having(
            (error) => error.message,
            'message',
            contains('extra.tokens.json'),
          ),
        ),
      );
    });

    test('rejects a missing token file', () {
      final temp = createTempProject();
      addTearDown(() => temp.deleteSync(recursive: true));
      File(
        p.join(temp.path, 'tokens', 'number', 'value.tokens.json'),
      ).deleteSync();

      expect(
        () => loadTokenSet(p.join(temp.path, 'tokens')),
        throwsA(
          isA<TokenException>().having(
            (error) => error.message,
            'message',
            contains('number/value.tokens.json'),
          ),
        ),
      );
    });

    test('rejects a mismatched dark-mode flag', () {
      final temp = createTempProject();
      addTearDown(() => temp.deleteSync(recursive: true));
      final file = File(
        p.join(temp.path, 'tokens', 'color', 'semantic', 'dark.tokens.json'),
      );
      file.writeAsStringSync(
        file.readAsStringSync().replaceFirst(
          RegExp(r'"\$value"\s*:\s*1'),
          r'"$value": 0',
        ),
      );

      expect(
        () => loadTokenSet(p.join(temp.path, 'tokens')),
        throwsA(isA<TokenException>()),
      );
    });
  });
}
