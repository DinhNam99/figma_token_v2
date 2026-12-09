import 'names.dart';
import 'resolve.dart';

const _header = '''
// GENERATED CODE - DO NOT EDIT.
// Regenerate with: dart run tool/tokens.dart
//
// Colors are precomputed as 8-bit ARGB values (alpha and channels rounded),
// so a token can differ from its Figma float value by at most 1/255.
''';

const _themeHeader = '''
// GENERATED CODE - DO NOT EDIT.
// Regenerate with: dart run tool/tokens.dart
''';

/// Emits the token layer, keyed by file name.
///
/// [fontPackage] qualifies every generated `TextStyle.fontFamily` so Flutter
/// resolves the brand font from this package's assets.
Map<String, String> emitTokenFiles(
  ResolvedDesign design, {
  required String fontPackage,
}) {
  return {
    'types.dart': _emitTypes(design),
    'nissan.dart': _emitBrand(design.brands[0], fontPackage),
    'infiniti.dart': _emitBrand(design.brands[1], fontPackage),
  };
}

/// Emits the theme layer, keyed by file name.
///
/// [tokenImportPrefix] is the relative path from the theme output directory to
/// the token output directory, without a trailing slash. Use an empty string
/// when both layers share a directory.
Map<String, String> emitThemeFiles({required String tokenImportPrefix}) {
  final importPrefix = tokenImportPrefix.isEmpty
      ? ''
      : '${tokenImportPrefix.replaceAll(r'\', '/')}/';
  return {
    'theme_enums.dart': _emitThemeEnums(),
    'theme_data.dart': _emitThemeData(importPrefix),
    'theme_factory.dart': _emitThemeFactory(importPrefix),
    'theme_extension.dart': _emitThemeExtension(importPrefix),
  };
}

String _emitTypes(ResolvedDesign design) {
  final brand = design.brands.first;
  final schemes = brand.light.schemes;
  final stateLayers = brand.light.stateLayers;
  final extended = brand.light.extended;
  final categories = brand.typeStyles.keys.toList();
  final variants = brand.typeStyles[categories.first]!.keys.toList();

  final out = StringBuffer()
    ..writeln(_header)
    ..writeln("import 'package:flutter/material.dart';")
    ..writeln();

  _writeClass(
    out,
    name: 'DesignSystemTokens',
    doc: 'All design tokens for one brand and mode.',
    fields: const [
      _Field('colors', 'DesignSystemColors'),
      _Field('stateLayers', 'DesignSystemStateLayers'),
      _Field('extended', 'DesignSystemExtendedColors'),
      _Field('textStyles', 'DesignSystemTextStyles'),
      _Field('spacing', 'DesignSystemSpacing'),
      _Field('radii', 'DesignSystemRadii'),
      _Field('iconSizes', 'DesignSystemIconSizes'),
      _Field('opacity', 'DesignSystemOpacity'),
    ],
  );

  _writeClass(
    out,
    name: 'DesignSystemColors',
    doc: 'Material 3 color scheme roles for one mode.',
    fields: [for (final color in schemes) _Field(color.name, 'Color')],
  );

  _writeClass(
    out,
    name: 'StateLayerColors',
    doc: 'State layer overlay colors for one role.',
    fields: const [
      _Field('opacity8', 'Color'),
      _Field('opacity10', 'Color'),
      _Field('opacity16', 'Color'),
    ],
  );

  _writeClass(
    out,
    name: 'DesignSystemStateLayers',
    doc: 'State layer overlays for every color role.',
    fields: [
      for (final layer in stateLayers) _Field(layer.name, 'StateLayerColors'),
    ],
  );

  for (final group in extended) {
    _writeClass(
      out,
      name: group.typeName,
      doc: 'Extended colors for the "${group.name}" group.',
      fields: [for (final color in group.colors) _Field(color.name, 'Color')],
    );
  }

  _writeClass(
    out,
    name: 'DesignSystemExtendedColors',
    doc: 'Extended semantic colors that are not part of the Material scheme.',
    fields: [for (final group in extended) _Field(group.name, group.typeName)],
  );

  _writeClass(
    out,
    name: 'TypeScaleStyles',
    doc: 'The six variants of one type category.',
    fields: [
      for (final variant in variants)
        _Field(toIdentifier(variant), 'TextStyle'),
    ],
  );

  out
    ..writeln('/// One text style per design-system type role.')
    ..writeln('class DesignSystemTextStyles {')
    ..writeln('  const DesignSystemTextStyles({');
  for (final category in categories) {
    out.writeln('    required this.$category,');
  }
  out
    ..writeln('  });')
    ..writeln();
  for (final category in categories) {
    out.writeln('  final TypeScaleStyles $category;');
  }
  out
    ..writeln()
    ..writeln(
      '  /// Maps the non-emphasized roles to Flutter\'s 15 text slots.',
    )
    ..writeln('  ///')
    ..writeln('  /// Emphasized variants are intentionally not mapped; use the')
    ..writeln('  /// fields above when a role needs the emphasized weight.')
    ..writeln('  TextTheme get textTheme => TextTheme(');
  const sizes = {'lg': 'Large', 'md': 'Medium', 'sm': 'Small'};
  for (final category in categories) {
    for (final variant in ['lg', 'md', 'sm']) {
      out.writeln(
        '        $category${sizes[variant]}: $category.${toIdentifier(variant)},',
      );
    }
  }
  out
    ..writeln('      );')
    ..writeln('}')
    ..writeln();

  _writeClass(
    out,
    name: 'DesignSystemSpacing',
    doc: 'Spacing scale, shared by both brands.',
    fields: [for (final value in design.spacing) _Field(value.name, 'double')],
    extra: _standard('DesignSystemSpacing', design.spacing),
  );

  _writeClass(
    out,
    name: 'DesignSystemRadii',
    doc: 'Corner radii. Values differ between Nissan and Infiniti.',
    fields: [for (final value in brand.radii) _Field(value.name, 'double')],
  );

  _writeClass(
    out,
    name: 'DesignSystemIconSizes',
    doc: 'Icon sizes, shared by both brands.',
    fields: [
      for (final value in design.iconSizes) _Field(value.name, 'double'),
    ],
    extra: _standard('DesignSystemIconSizes', design.iconSizes),
  );

  _writeClass(
    out,
    name: 'DesignSystemOpacity',
    doc: 'Opacity percentages as values between 0 and 1.',
    fields: const [
      _Field('disabledText', 'double'),
      _Field('disabledSurface', 'double'),
    ],
    extra:
        '  static const standard = DesignSystemOpacity(\n'
        '    disabledText: ${_number(design.disabledText.value)},\n'
        '    disabledSurface: ${_number(design.disabledSurface.value)},\n'
        '  );\n',
  );

  return out.toString();
}

String _emitBrand(ResolvedBrand brand, String fontPackage) {
  final out = StringBuffer()
    ..writeln(_header)
    ..writeln("import 'package:flutter/material.dart';")
    ..writeln()
    ..writeln("import 'types.dart';")
    ..writeln()
    ..writeln('/// ${_titleCase(brand.brand)} design tokens.')
    ..writeln('abstract final class ${brand.className} {');

  for (final theme in [brand.light, brand.dark]) {
    final suffix = _titleCase(theme.mode);
    out
      ..writeln('  static const ${theme.mode} = DesignSystemTokens(')
      ..writeln('    colors: _colors$suffix,')
      ..writeln('    stateLayers: _stateLayers$suffix,')
      ..writeln('    extended: _extended$suffix,')
      ..writeln('    textStyles: _textStyles,')
      ..writeln('    spacing: DesignSystemSpacing.standard,')
      ..writeln('    radii: _radii,')
      ..writeln('    iconSizes: DesignSystemIconSizes.standard,')
      ..writeln('    opacity: DesignSystemOpacity.standard,')
      ..writeln('  );')
      ..writeln();
  }
  out
    ..writeln('}')
    ..writeln();

  _writeTextStyles(out, brand, fontPackage);
  _writeRadii(out, brand);
  for (final theme in [brand.light, brand.dark]) {
    _writeColors(out, theme);
    _writeStateLayers(out, theme);
    _writeExtended(out, theme);
  }

  return out.toString();
}

void _writeTextStyles(
  StringBuffer out,
  ResolvedBrand brand,
  String fontPackage,
) {
  out.writeln('const _textStyles = DesignSystemTextStyles(');
  for (final category in brand.typeStyles.keys) {
    out.writeln('  $category: TypeScaleStyles(');
    for (final entry in brand.typeStyles[category]!.entries) {
      out.writeln(
        '    ${toIdentifier(entry.key)}: '
        '${_textStyle(entry.value, fontPackage)},',
      );
    }
    out.writeln('  ),');
  }
  out
    ..writeln(');')
    ..writeln();
}

void _writeRadii(StringBuffer out, ResolvedBrand brand) {
  out.writeln('const _radii = DesignSystemRadii(');
  for (final radius in brand.radii) {
    out.writeln('  ${radius.name}: ${_number(radius.value)},');
  }
  out
    ..writeln(');')
    ..writeln();
}

void _writeColors(StringBuffer out, ResolvedTheme theme) {
  final suffix = _titleCase(theme.mode);
  out.writeln('const _colors$suffix = DesignSystemColors(');
  for (final color in theme.schemes) {
    out.writeln('  ${color.name}: ${_color(color.argb)},');
  }
  out
    ..writeln(');')
    ..writeln();
}

void _writeStateLayers(StringBuffer out, ResolvedTheme theme) {
  final suffix = _titleCase(theme.mode);
  out.writeln('const _stateLayers$suffix = DesignSystemStateLayers(');
  for (final layer in theme.stateLayers) {
    out
      ..writeln('  ${layer.name}: StateLayerColors(')
      ..writeln('    opacity8: ${_color(layer.opacity8)},')
      ..writeln('    opacity10: ${_color(layer.opacity10)},')
      ..writeln('    opacity16: ${_color(layer.opacity16)},')
      ..writeln('  ),');
  }
  out
    ..writeln(');')
    ..writeln();
}

void _writeExtended(StringBuffer out, ResolvedTheme theme) {
  final suffix = _titleCase(theme.mode);
  out.writeln('const _extended$suffix = DesignSystemExtendedColors(');
  for (final group in theme.extended) {
    out.writeln('  ${group.name}: ${group.typeName}(');
    for (final color in group.colors) {
      out.writeln('    ${color.name}: ${_color(color.argb)},');
    }
    out.writeln('  ),');
  }
  out
    ..writeln(');')
    ..writeln();
}

String _emitThemeEnums() {
  return '''
$_themeHeader
/// The design-system brand.
enum DesignSystemBrand { nissan, infiniti }

/// The design-system light/dark mode.
enum DesignSystemThemeMode { light, dark }
''';
}

String _emitThemeData(String importPrefix) {
  return '''
$_themeHeader
import 'package:flutter/material.dart';

import 'theme_enums.dart';
import '${importPrefix}types.dart';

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
''';
}

String _emitThemeFactory(String importPrefix) {
  return '''
$_themeHeader
import 'package:flutter/material.dart' show Brightness;

import '${importPrefix}infiniti.dart';
import '${importPrefix}nissan.dart';
import 'theme_data.dart';
import 'theme_enums.dart';
import '${importPrefix}types.dart';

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
''';
}

String _emitThemeExtension(String importPrefix) {
  return '''
$_themeHeader
import 'package:flutter/material.dart';

import 'theme_data.dart';
import 'theme_enums.dart';
import '${importPrefix}types.dart';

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
''';
}

class _Field {
  const _Field(this.name, this.type);

  final String name;
  final String type;
}

void _writeClass(
  StringBuffer out, {
  required String name,
  required String doc,
  required List<_Field> fields,
  String? extra,
}) {
  out
    ..writeln('/// $doc')
    ..writeln('class $name {')
    ..writeln('  const $name({');
  for (final field in fields) {
    out.writeln('    required this.${field.name},');
  }
  out
    ..writeln('  });')
    ..writeln();
  for (final field in fields) {
    out.writeln('  final ${field.type} ${field.name};');
  }
  if (extra != null) {
    out
      ..writeln()
      ..write(extra);
  }
  out
    ..writeln('}')
    ..writeln();
}

String _standard(String className, List<ResolvedNumber> values) {
  final buffer = StringBuffer('  static const standard = $className(\n');
  for (final value in values) {
    buffer.writeln('    ${value.name}: ${_number(value.value)},');
  }
  buffer.writeln('  );\n');
  return buffer.toString();
}

String _textStyle(TypeStyleData style, String fontPackage) {
  return 'TextStyle('
      "fontFamily: '${style.fontFamily}', "
      "package: '$fontPackage', "
      'fontSize: ${_number(style.fontSize)}, '
      'height: ${_number(style.lineHeight)} / ${_number(style.fontSize)}, '
      'fontWeight: FontWeight.w${style.fontWeight}, '
      'letterSpacing: ${_number(style.letterSpacing)})';
}

String _color(int argb) =>
    'Color(0x${argb.toRadixString(16).padLeft(8, '0').toUpperCase()})';

String _number(double value) {
  if (value == value.roundToDouble()) return value.toInt().toString();
  return value.toString();
}

String _titleCase(String value) => value[0].toUpperCase() + value.substring(1);
