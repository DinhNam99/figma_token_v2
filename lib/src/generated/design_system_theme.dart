// GENERATED CODE - DO NOT EDIT.
// Regenerate with: dart run tool/tokens.dart
//
// Colors are precomputed as 8-bit ARGB values (alpha and channels rounded),
// so a token can differ from its Figma float value by at most 1/255.

import 'package:flutter/material.dart';

import 'types.dart';

/// Exposes the active [DesignSystemTokens] through [ThemeData.extensions].
///
/// Register one instance per brightness in `ThemeData`:
///
/// ```dart
/// ThemeData(
///   extensions: const [DesignSystemTheme(tokens: NissanTokens.light)],
/// )
/// ```
class DesignSystemTheme extends ThemeExtension<DesignSystemTheme> {
  const DesignSystemTheme({required this.tokens});

  final DesignSystemTokens tokens;

  static DesignSystemTheme of(BuildContext context) {
    final theme = Theme.of(context).extension<DesignSystemTheme>();
    assert(
      theme != null,
      'DesignSystemTheme is not registered in ThemeData.extensions',
    );
    return theme!;
  }

  @override
  DesignSystemTheme copyWith({DesignSystemTokens? tokens}) =>
      DesignSystemTheme(tokens: tokens ?? this.tokens);

  @override
  DesignSystemTheme lerp(
    covariant ThemeExtension<DesignSystemTheme>? other,
    double t,
  ) {
    if (other is! DesignSystemTheme) return this;
    return t < 0.5 ? this : other;
  }
}
