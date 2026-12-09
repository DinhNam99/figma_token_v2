// GENERATED CODE - DO NOT EDIT.
// Regenerate with: dart run tool/tokens.dart

import 'package:flutter/material.dart' show Brightness;

import '../tokens/infiniti.dart';
import '../tokens/nissan.dart';
import 'theme_data.dart';
import 'theme_enums.dart';
import '../tokens/types.dart';

/// Maps a brand and theme mode to the matching design tokens.
abstract final class DesignSystemThemeFactory {
  const DesignSystemThemeFactory._();

  /// Returns the token bundle for [brand] and [mode].
  static DesignSystemTokens tokensFor({
    required DesignSystemBrand brand,
    required DesignSystemThemeMode mode,
  }) {
    return switch ((brand, mode)) {
      (DesignSystemBrand.nissan, DesignSystemThemeMode.light) =>
        NissanTokens.light,
      (DesignSystemBrand.nissan, DesignSystemThemeMode.dark) =>
        NissanTokens.dark,
      (DesignSystemBrand.infiniti, DesignSystemThemeMode.light) =>
        InfinitiTokens.light,
      (DesignSystemBrand.infiniti, DesignSystemThemeMode.dark) =>
        InfinitiTokens.dark,
    };
  }

  /// Builds the theme data wrapper for [brand] and [mode].
  static DesignSystemThemeData create({
    required DesignSystemBrand brand,
    required DesignSystemThemeMode mode,
  }) {
    return DesignSystemThemeData(
      brand: brand,
      mode: mode,
      tokens: tokensFor(brand: brand, mode: mode),
    );
  }

  /// Builds the theme data wrapper from Flutter's [Brightness].
  static DesignSystemThemeData fromBrightness({
    required DesignSystemBrand brand,
    required Brightness brightness,
  }) {
    return create(
      brand: brand,
      mode: brightness == Brightness.dark
          ? DesignSystemThemeMode.dark
          : DesignSystemThemeMode.light,
    );
  }
}
