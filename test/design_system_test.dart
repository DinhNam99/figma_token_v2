import 'package:figma_code/figma_code.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('exposes brand color anchors', () {
    expect(NissanTokens.light.colors.primary, const Color(0xFF0061A3));
    expect(NissanTokens.dark.colors.primary, const Color(0xFF9ECAFF));
    expect(InfinitiTokens.light.colors.primary, const Color(0xFF75584B));
    expect(InfinitiTokens.dark.colors.primary, const Color(0xFFE4BFAF));
  });

  test('preserves alpha on state layers and extended surfaces', () {
    expect(
      NissanTokens.light.stateLayers.primary.opacity8,
      const Color(0x140161A3),
    );
    expect(
      NissanTokens.light.stateLayers.primary.opacity10,
      const Color(0x1A0161A3),
    );
    expect(
      NissanTokens.light.stateLayers.primary.opacity16,
      const Color(0x290161A3),
    );
    expect(
      NissanTokens.light.extended.surface.drivingStateBright,
      const Color(0x99FFFFFF),
    );
  });

  test('emits brand-specific radii and shared numeric scales', () {
    expect(NissanTokens.light.radii.medium, 16);
    expect(InfinitiTokens.light.radii.medium, 4);
    expect(NissanTokens.light.spacing.p4, 24);
    expect(NissanTokens.light.iconSizes.small, 24);
    expect(NissanTokens.light.opacity.disabledText, 0.38);
    expect(NissanTokens.light.opacity.disabledSurface, 0.12);
  });

  test('emits type roles with absolute line heights', () {
    final body = NissanTokens.light.textStyles.body.md;
    expect(body.fontFamily, 'packages/figma_code/NI02');
    expect(body.fontSize, 32);
    expect(body.height, 48 / 32);
    expect(body.fontWeight, FontWeight.w300);
    expect(body.letterSpacing, 0);

    expect(
      NissanTokens.light.textStyles.display.lgEmphasized.fontWeight,
      FontWeight.w400,
    );
    expect(
      InfinitiTokens.light.textStyles.body.md.fontFamily,
      'packages/figma_code/II02',
    );
  });

  test('maps non-emphasized roles into the 15-slot TextTheme', () {
    final styles = NissanTokens.light.textStyles;
    final theme = styles.textTheme;

    expect(theme.displayLarge, styles.display.lg);
    expect(theme.displayMedium, styles.display.md);
    expect(theme.displaySmall, styles.display.sm);
    expect(theme.headlineLarge, styles.headline.lg);
    expect(theme.bodyMedium, styles.body.md);
    expect(theme.labelSmall, styles.label.sm);
  });

  test('every brand and mode exposes the same public shape', () {
    final themes = [
      NissanTokens.light,
      NissanTokens.dark,
      InfinitiTokens.light,
      InfinitiTokens.dark,
    ];

    for (final tokens in themes) {
      expect(tokens.colors.primary, isA<Color>());
      expect(tokens.stateLayers.primary.opacity8, isA<Color>());
      expect(tokens.extended.danger.danger, isA<Color>());
      expect(tokens.textStyles.body.md, isA<TextStyle>());
      expect(tokens.spacing.p0, 4);
      expect(tokens.radii.full, 9999);
      expect(tokens.iconSizes.xLarge, 56);
      expect(tokens.opacity.disabledText, closeTo(0.38, 0.0001));
    }
  });
}
