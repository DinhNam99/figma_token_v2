import 'package:figma_code/figma_code.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('exposes theme data through ThemeData.extensions', (
    tester,
  ) async {
    DesignSystemTheme? resolved;
    final data = DesignSystemThemeFactory.create(
      brand: DesignSystemBrand.nissan,
      mode: DesignSystemThemeMode.dark,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: [DesignSystemTheme(data: data)]),
        home: Builder(
          builder: (context) {
            resolved = DesignSystemTheme.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(resolved, isNotNull);
    expect(resolved!.brand, DesignSystemBrand.nissan);
    expect(resolved!.mode, DesignSystemThemeMode.dark);
    expect(resolved!.brightness, Brightness.dark);
    expect(resolved!.tokens.colors.primary, NissanTokens.dark.colors.primary);
    expect(resolved!.colors.primary, NissanTokens.dark.colors.primary);
    expect(resolved!.textStyles.body.md, NissanTokens.dark.textStyles.body.md);
    expect(
      resolved!.textTheme.bodyMedium,
      NissanTokens.dark.textStyles.body.md,
    );
  });

  testWidgets('maybeOf returns null when the extension is absent', (
    tester,
  ) async {
    DesignSystemTheme? resolved;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            resolved = DesignSystemTheme.maybeOf(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(resolved, isNull);
  });

  test('copyWith replaces theme data', () {
    final light = DesignSystemThemeFactory.create(
      brand: DesignSystemBrand.nissan,
      mode: DesignSystemThemeMode.light,
    );
    final dark = DesignSystemThemeFactory.create(
      brand: DesignSystemBrand.nissan,
      mode: DesignSystemThemeMode.dark,
    );
    final theme = DesignSystemTheme(data: light);

    final copy = theme.copyWith(data: dark);
    expect(copy.data, same(dark));
    expect(theme.copyWith().data, same(light));
  });

  test('lerp snaps to the nearest theme data', () {
    final light = DesignSystemTheme(
      data: DesignSystemThemeFactory.create(
        brand: DesignSystemBrand.nissan,
        mode: DesignSystemThemeMode.light,
      ),
    );
    final dark = DesignSystemTheme(
      data: DesignSystemThemeFactory.create(
        brand: DesignSystemBrand.nissan,
        mode: DesignSystemThemeMode.dark,
      ),
    );

    expect(light.lerp(dark, 0.49).tokens, NissanTokens.light);
    expect(light.lerp(dark, 0.5).tokens, NissanTokens.dark);
    expect(light.lerp(null, 0.9).tokens, NissanTokens.light);
  });
}
