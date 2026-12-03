import 'package:figma_code/figma_code.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('exposes tokens through ThemeData.extensions', (tester) async {
    DesignSystemTheme? resolved;

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          extensions: const [DesignSystemTheme(tokens: NissanTokens.dark)],
        ),
        home: Builder(
          builder: (context) {
            resolved = DesignSystemTheme.of(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(resolved, isNotNull);
    expect(resolved!.tokens.colors.primary, NissanTokens.dark.colors.primary);
    expect(
      resolved!.tokens.textStyles.body.md,
      NissanTokens.dark.textStyles.body.md,
    );
  });

  test('copyWith replaces tokens', () {
    const theme = DesignSystemTheme(tokens: NissanTokens.light);
    final copy = theme.copyWith(tokens: NissanTokens.dark);
    expect(copy.tokens, NissanTokens.dark);
    expect(theme.copyWith().tokens, NissanTokens.light);
  });

  test('lerp snaps to the nearest token set', () {
    const light = DesignSystemTheme(tokens: NissanTokens.light);
    const dark = DesignSystemTheme(tokens: NissanTokens.dark);

    expect(light.lerp(dark, 0.49).tokens, NissanTokens.light);
    expect(light.lerp(dark, 0.5).tokens, NissanTokens.dark);
    expect(light.lerp(null, 0.9).tokens, NissanTokens.light);
  });
}
