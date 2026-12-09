// GENERATED CODE - DO NOT EDIT.
// Regenerate with: dart run tool/tokens.dart

import 'package:flutter/material.dart';

import 'theme_enums.dart';
import '../tokens/types.dart';

/// A brand and theme mode paired with its resolved [DesignSystemTokens].
class DesignSystemThemeData {
  const DesignSystemThemeData({
    required this.brand,
    required this.mode,
    required this.tokens,
  });

  final DesignSystemBrand brand;
  final DesignSystemThemeMode mode;
  final DesignSystemTokens tokens;

  /// The Flutter brightness that corresponds to [mode].
  Brightness get brightness => switch (mode) {
    DesignSystemThemeMode.light => Brightness.light,
    DesignSystemThemeMode.dark => Brightness.dark,
  };

  DesignSystemColors get colors => tokens.colors;
  DesignSystemStateLayers get stateLayers => tokens.stateLayers;
  DesignSystemExtendedColors get extended => tokens.extended;
  DesignSystemTextStyles get textStyles => tokens.textStyles;
  TextTheme get textTheme => tokens.textStyles.textTheme;
  DesignSystemSpacing get spacing => tokens.spacing;
  DesignSystemRadii get radii => tokens.radii;
  DesignSystemIconSizes get iconSizes => tokens.iconSizes;
  DesignSystemOpacity get opacity => tokens.opacity;
}
