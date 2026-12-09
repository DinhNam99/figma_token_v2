// GENERATED CODE - DO NOT EDIT.
// Regenerate with: dart run tool/tokens.dart

import 'package:flutter/material.dart';

import 'theme_data.dart';
import 'theme_enums.dart';
import '../tokens/types.dart';

/// Exposes the active [DesignSystemThemeData] through [ThemeData.extensions].
///
/// Register one instance per [ThemeData]:
///
/// ```dart
/// final data = DesignSystemThemeFactory.create(
///   brand: DesignSystemBrand.nissan,
///   mode: DesignSystemThemeMode.light,
/// );
/// ThemeData(extensions: [DesignSystemTheme(data: data)]);
/// ```
class DesignSystemTheme extends ThemeExtension<DesignSystemTheme> {
  const DesignSystemTheme({required this.data});

  final DesignSystemThemeData data;

  DesignSystemBrand get brand => data.brand;
  DesignSystemThemeMode get mode => data.mode;
  Brightness get brightness => data.brightness;
  DesignSystemTokens get tokens => data.tokens;
  DesignSystemColors get colors => data.colors;
  DesignSystemStateLayers get stateLayers => data.stateLayers;
  DesignSystemExtendedColors get extended => data.extended;
  DesignSystemTextStyles get textStyles => data.textStyles;
  TextTheme get textTheme => data.textTheme;
  DesignSystemSpacing get spacing => data.spacing;
  DesignSystemRadii get radii => data.radii;
  DesignSystemIconSizes get iconSizes => data.iconSizes;
  DesignSystemOpacity get opacity => data.opacity;

  /// Returns the extension if it is registered, otherwise `null`.
  static DesignSystemTheme? maybeOf(BuildContext context) =>
      Theme.of(context).extension<DesignSystemTheme>();

  /// Returns the registered extension.
  static DesignSystemTheme of(BuildContext context) {
    final theme = maybeOf(context);
    assert(
      theme != null,
      'DesignSystemTheme is not registered in ThemeData.extensions',
    );
    return theme!;
  }

  @override
  DesignSystemTheme copyWith({DesignSystemThemeData? data}) =>
      DesignSystemTheme(data: data ?? this.data);

  @override
  DesignSystemTheme lerp(
    covariant ThemeExtension<DesignSystemTheme>? other,
    double t,
  ) {
    if (other is! DesignSystemTheme) return this;
    return t < 0.5 ? this : other;
  }
}
