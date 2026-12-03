import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../tool/tokens/loader.dart';
import '../../tool/tokens/model.dart';
import '../../tool/tokens/resolve.dart';
import 'test_support.dart';

void main() {
  late ResolvedDesign design;
  late ResolvedBrand nissan;
  late ResolvedBrand infiniti;

  setUpAll(() {
    design = resolveDesign(loadTokenSet(repoTokensDir));
    nissan = design.brands.firstWhere((brand) => brand.brand == 'nissan');
    infiniti = design.brands.firstWhere((brand) => brand.brand == 'infiniti');
  });

  test('counts every token file', () {
    expect(design.fileCounts, hasLength(10));
    expect(design.totalTokens, 1812);
  });

  test('resolves Nissan from the snapshot and Infiniti from brand aliases', () {
    int argb(ResolvedTheme theme, String name) =>
        theme.schemes.firstWhere((color) => color.name == name).argb;

    expect(argb(nissan.light, 'primary'), 0xFF0061A3);
    expect(argb(nissan.dark, 'primary'), 0xFF9ECAFF);
    expect(argb(infiniti.light, 'primary'), 0xFF75584B);
    expect(argb(infiniti.dark, 'primary'), 0xFFE4BFAF);
  });

  test('keeps brand-specific radii', () {
    expect(nissan.radii.map((radius) => '${radius.name}:${radius.value}'), [
      'none:0.0',
      'extraSmall:8.0',
      'small:12.0',
      'medium:16.0',
      'large:24.0',
      'extraLarge:32.0',
      'full:9999.0',
    ]);
    expect(infiniti.radii.map((radius) => '${radius.name}:${radius.value}'), [
      'none:0.0',
      'extraSmall:2.0',
      'small:3.0',
      'medium:4.0',
      'large:8.0',
      'extraLarge:12.0',
      'full:9999.0',
    ]);
  });

  test('emits every scheme, state layer, and extended role', () {
    for (final brand in [nissan, infiniti]) {
      for (final theme in [brand.light, brand.dark]) {
        expect(theme.schemes, hasLength(46));
        expect(theme.stateLayers, hasLength(49));
        expect(theme.extended.expand((group) => group.colors), hasLength(26));
      }
    }
  });

  test('state layers keep their opacity variants', () {
    final primary = nissan.light.stateLayers.firstWhere(
      (layer) => layer.name == 'primary',
    );
    expect(primary.opacity8, 0x140161A3);
    expect(primary.opacity10, 0x1A0161A3);
    expect(primary.opacity16, 0x290161A3);
  });

  test('resolves typography with absolute line heights', () {
    final body = nissan.typeStyles['body']!['md']!;
    expect(body.fontFamily, 'NI02');
    expect(body.fontSize, 32);
    expect(body.lineHeight, 48);
    expect(body.fontWeight, 300);
    expect(body.letterSpacing, 0);

    final emphasized = nissan.typeStyles['title']!['lg-emphasized']!;
    expect(emphasized.fontWeight, 400);

    final infinitiBody = infiniti.typeStyles['body']!['md']!;
    expect(infinitiBody.fontFamily, 'II02');
  });

  test('normalizes spacing, icon sizes, and disabled opacity', () {
    expect(design.spacing.map((value) => '${value.name}:${value.value}'), [
      'p0:4.0',
      'p1:8.0',
      'p2:12.0',
      'p3:16.0',
      'p4:24.0',
      'p5:32.0',
      'p6:48.0',
      'p7:64.0',
      'p8:96.0',
    ]);
    expect(design.iconSizes.map((value) => '${value.name}:${value.value}'), [
      'small:24.0',
      'medium:36.0',
      'large:44.0',
      'xLarge:56.0',
    ]);
    expect(design.disabledText.value, 0.38);
    expect(design.disabledSurface.value, 0.12);
  });

  test('reports every unresolved Infiniti alias', () {
    expect(design.unresolvedAliases, hasLength(46));
    expect(
      design.unresolvedAliases.where((alias) => alias.mode == 'light'),
      hasLength(23),
    );
    expect(
      design.unresolvedAliases.where((alias) => alias.mode == 'dark'),
      hasLength(23),
    );
    expect(
      design.unresolvedAliases.every(
        (alias) => alias.path.startsWith('extended/'),
      ),
      isTrue,
    );
    expect(
      design.unresolvedAliases.map((alias) => alias.target).toSet(),
      containsAll([
        'Opacity/White/60',
        'Red/60',
        'Blue/40',
        'Warm Red opacity/Red60 Opacity-16',
      ]),
    );
  });

  test('reports Nissan mismatches without changing Nissan values', () {
    expect(design.nissanMismatches, hasLength(7));
    expect(
      design.nissanMismatches
          .where((mismatch) => mismatch.mode == 'light')
          .map((mismatch) => mismatch.path),
      containsAll([
        'schemes/error',
        'schemes/error-container',
        'schemes/on-error-container',
      ]),
    );
    expect(
      design.nissanMismatches
          .where((mismatch) => mismatch.mode == 'dark')
          .map((mismatch) => mismatch.path),
      containsAll([
        'schemes/error',
        'schemes/on-error',
        'schemes/error-container',
        'schemes/on-error-container',
      ]),
    );
  });

  test('reports Infiniti coverage by group', () {
    GroupCoverage coverage(String mode, String group) => design.infinitiCoverage
        .firstWhere((value) => value.mode == mode && value.group == group);

    final schemes = coverage('light', 'schemes');
    expect(schemes.total, 46);
    expect(schemes.resolved, 46);
    expect(schemes.unresolved, 0);

    final stateLayers = coverage('light', 'state-layers');
    expect(stateLayers.total, 147);
    expect(stateLayers.resolved, 147);
    expect(stateLayers.unresolved, 0);

    final extended = coverage('light', 'extended');
    expect(extended.total, 26);
    expect(extended.resolved, 2);
    expect(extended.unresolved, 23);
    expect(extended.noAlias, 1);
  });

  test('rejects a typescale font that disagrees with the brand layer', () {
    final temp = createTempProject();
    addTearDown(() => temp.deleteSync(recursive: true));
    final file = File(
      p.join(temp.path, 'tokens', 'typescale', 'nissan.tokens.json'),
    );
    file.writeAsStringSync(
      file.readAsStringSync().replaceFirst(
        r'"$value": "NI02"',
        r'"$value": "II02"',
      ),
    );

    expect(
      () => resolveDesign(loadTokenSet(p.join(temp.path, 'tokens'))),
      throwsA(
        isA<TokenException>().having(
          (error) => error.message,
          'message',
          contains('brand layer font-family'),
        ),
      ),
    );
  });
}
