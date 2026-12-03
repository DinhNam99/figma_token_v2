import 'model.dart';

/// Converts a token key into a lowerCamelCase Dart identifier.
///
/// `surface-container-low` -> `surfaceContainerLow`
/// `lg-emphasized` -> `lgEmphasized`
/// `_Opacity-disabled` -> `opacityDisabled`
/// `Bright gradient-5` -> `brightGradient5`
String toIdentifier(String raw) {
  final segments = raw
      .split(RegExp(r'[^A-Za-z0-9]+'))
      .where((segment) => segment.isNotEmpty)
      .toList(growable: false);
  if (segments.isEmpty) {
    throw TokenException('Cannot derive an identifier from "$raw"');
  }

  final first = segments.first;
  var result = first[0].toLowerCase() + first.substring(1);
  for (final segment in segments.skip(1)) {
    result += segment[0].toUpperCase() + segment.substring(1);
  }

  if (RegExp(r'^[0-9]').hasMatch(result)) {
    result = 'v$result';
  }
  if (_reservedWords.contains(result)) {
    throw TokenException(
      'Token "$raw" maps to the reserved Dart word "$result"; rename the token',
    );
  }
  return result;
}

/// Converts a token key into an UpperCamelCase type name.
String toTypeName(String raw) {
  final identifier = toIdentifier(raw);
  return identifier[0].toUpperCase() + identifier.substring(1);
}

/// Fails when two tokens in the same namespace collapse to one identifier.
void ensureUnique(Iterable<String> names, String namespace) {
  final seen = <String>{};
  for (final name in names) {
    if (!seen.add(name)) {
      throw TokenException(
        'Duplicate identifier "$name" in $namespace; rename one of the tokens',
      );
    }
  }
}

/// Splits a Figma variable name (e.g. `Schemes/Primary/40`) into a key that is
/// insensitive to the camelCase vs kebab-case difference between token files.
String canonicalKey(Iterable<String> segments) => segments
    .map((segment) => segment.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), ''))
    .join('/');

const _reservedWords = {
  'assert',
  'break',
  'case',
  'catch',
  'class',
  'const',
  'continue',
  'default',
  'do',
  'else',
  'enum',
  'extends',
  'false',
  'final',
  'finally',
  'for',
  'if',
  'in',
  'is',
  'new',
  'null',
  'rethrow',
  'return',
  'super',
  'switch',
  'this',
  'throw',
  'true',
  'try',
  'var',
  'void',
  'while',
  'with',
  'yield',
};
