/// Raised when the token files cannot be turned into a valid design system.
class TokenException implements Exception {
  TokenException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The kinds of token files the generator understands.
enum TokenKind {
  primitive,
  brandLayer,
  semantic,
  typeScale,
  typePrimitive,
  number,
}

/// A token file that the generator expects to find under `tokens/`.
class TokenFileSpec {
  const TokenFileSpec(this.relativePath, this.kind, {this.brand, this.mode});

  final String relativePath;
  final TokenKind kind;
  final String? brand;
  final String? mode;
}

/// The complete set of supported token files.
///
/// Any additional `.tokens.json` file under `tokens/` is a structural error.
/// See AGENTS.md before adding a new file here.
const tokenFileSpecs = <TokenFileSpec>[
  TokenFileSpec(
    'color/primitive/nissan_primitive.tokens.json',
    TokenKind.primitive,
    brand: 'nissan',
  ),
  TokenFileSpec(
    'color/primitive/infiniti_primitive.tokens.json',
    TokenKind.primitive,
    brand: 'infiniti',
  ),
  TokenFileSpec(
    'color/primitive/brand/nissan_brand.tokens.json',
    TokenKind.brandLayer,
    brand: 'nissan',
  ),
  TokenFileSpec(
    'color/primitive/brand/infiniti_brand.tokens.json',
    TokenKind.brandLayer,
    brand: 'infiniti',
  ),
  TokenFileSpec(
    'color/semantic/light.tokens.json',
    TokenKind.semantic,
    mode: 'light',
  ),
  TokenFileSpec(
    'color/semantic/dark.tokens.json',
    TokenKind.semantic,
    mode: 'dark',
  ),
  TokenFileSpec(
    'typescale/nissan.tokens.json',
    TokenKind.typeScale,
    brand: 'nissan',
  ),
  TokenFileSpec(
    'typescale/infiniti.tokens.json',
    TokenKind.typeScale,
    brand: 'infiniti',
  ),
  TokenFileSpec('typescale/value.tokens.json', TokenKind.typePrimitive),
  TokenFileSpec('number/value.tokens.json', TokenKind.number),
];

/// A single design token leaf.
class Token {
  Token({
    required this.path,
    required this.type,
    required this.value,
    required this.extensions,
    required this.source,
  });

  final List<String> path;
  final String type;
  final Object? value;
  final Map<String, Object?> extensions;

  /// Relative path of the token file this token came from.
  final String source;

  String get pointer => path.join('/');

  String? get aliasTarget {
    final alias = extensions['com.figma.aliasData'];
    if (alias is Map) {
      final target = alias['targetVariableName'];
      if (target is String && target.isNotEmpty) return target;
    }
    return null;
  }

  String? get aliasSet {
    final alias = extensions['com.figma.aliasData'];
    if (alias is Map) {
      final set = alias['targetVariableSetName'];
      if (set is String && set.isNotEmpty) return set;
    }
    return null;
  }
}

/// A parsed token file.
class TokenFile {
  TokenFile(this.spec, this.tokens);

  final TokenFileSpec spec;
  final List<Token> tokens;
}

/// All parsed token files, keyed by their registry path.
class TokenSet {
  TokenSet(this.files);

  final Map<String, TokenFile> files;

  List<Token> fileTokens(String relativePath) => files[relativePath]!.tokens;
}
