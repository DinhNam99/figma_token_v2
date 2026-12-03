import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'model.dart';

const _supportedTypes = {'color', 'number', 'string'};

/// Loads and structurally validates every token file under [tokensDir].
TokenSet loadTokenSet(String tokensDir) {
  final dir = Directory(tokensDir);
  if (!dir.existsSync()) {
    throw TokenException('Token directory not found: $tokensDir');
  }

  final specs = {for (final spec in tokenFileSpecs) spec.relativePath: spec};
  final actual = <String>{};
  for (final entity in dir.listSync(recursive: true, followLinks: false)) {
    if (entity is! File || !entity.path.endsWith('.tokens.json')) continue;
    final relative = p.relative(entity.path, from: tokensDir);
    actual.add(relative.split(p.separator).join('/'));
  }

  final missing = specs.keys.where((path) => !actual.contains(path)).toList()
    ..sort();
  final extra = actual.where((path) => !specs.containsKey(path)).toList()
    ..sort();
  if (missing.isNotEmpty) {
    throw TokenException(
      'Missing token files:\n${missing.map((path) => '  - $path').join('\n')}',
    );
  }
  if (extra.isNotEmpty) {
    throw TokenException(
      'Unsupported token files (add them to tokenFileSpecs first):\n'
      '${extra.map((path) => '  - $path').join('\n')}',
    );
  }

  final files = <String, TokenFile>{};
  for (final spec in tokenFileSpecs) {
    final file = File(p.joinAll([tokensDir, ...spec.relativePath.split('/')]));
    final tokens = _parseFile(file, spec);
    _validateModeFlag(spec, tokens);
    files[spec.relativePath] = TokenFile(spec, tokens);
  }
  return TokenSet(files);
}

List<Token> _parseFile(File file, TokenFileSpec spec) {
  Object? decoded;
  try {
    decoded = jsonDecode(file.readAsStringSync());
  } on FormatException catch (error) {
    throw TokenException(
      '${spec.relativePath}: invalid JSON (${error.message})',
    );
  }
  if (decoded is! Map) {
    throw TokenException('${spec.relativePath}: root must be a JSON object');
  }

  final tokens = <Token>[];
  final seen = <String>{};
  _walk(decoded.cast<String, Object?>(), const [], spec, tokens, seen);
  if (tokens.isEmpty) {
    throw TokenException('${spec.relativePath}: contains no tokens');
  }
  return tokens;
}

void _walk(
  Map<String, Object?> node,
  List<String> path,
  TokenFileSpec spec,
  List<Token> tokens,
  Set<String> seen,
) {
  if (node.containsKey(r'$value') || node.containsKey(r'$type')) {
    if (!node.containsKey(r'$value')) {
      throw TokenException(
        '${spec.relativePath}: token "${path.join('/')}" has \$type but no \$value',
      );
    }
    final type = node[r'$type'];
    if (type is! String || !_supportedTypes.contains(type)) {
      throw TokenException(
        '${spec.relativePath}: token "${path.join('/')}" has unsupported '
        '\$type "$type" (expected ${_supportedTypes.join(', ')})',
      );
    }

    final unexpected = node.keys
        .where((key) => !key.startsWith(r'$'))
        .toList(growable: false);
    if (unexpected.isNotEmpty) {
      throw TokenException(
        '${spec.relativePath}: token "${path.join('/')}" contains nested '
        'groups (${unexpected.join(', ')}) next to \$value',
      );
    }

    final pointer = path.join('/');
    if (!seen.add(pointer)) {
      throw TokenException('${spec.relativePath}: duplicate token "$pointer"');
    }

    final extensionsValue = node[r'$extensions'];
    final extensions = extensionsValue is Map
        ? extensionsValue.cast<String, Object?>()
        : const <String, Object?>{};

    tokens.add(
      Token(
        path: path,
        type: type,
        value: node[r'$value'],
        extensions: extensions,
        source: spec.relativePath,
      ),
    );
    return;
  }

  for (final entry in node.entries) {
    if (entry.key.startsWith(r'$')) continue;
    final child = entry.value;
    if (child is! Map) {
      throw TokenException(
        '${spec.relativePath}: "${[...path, entry.key].join('/')}" must be an '
        'object (found ${child.runtimeType})',
      );
    }
    _walk(
      child.cast<String, Object?>(),
      [...path, entry.key],
      spec,
      tokens,
      seen,
    );
  }
}

void _validateModeFlag(TokenFileSpec spec, List<Token> tokens) {
  if (spec.kind != TokenKind.semantic) return;
  final flag = tokens
      .where((token) => token.pointer == 'dark-mode')
      .firstOrNull;
  if (flag == null) {
    throw TokenException('${spec.relativePath}: missing "dark-mode" flag');
  }
  if (flag.type != 'number' || flag.value is! num) {
    throw TokenException('${spec.relativePath}: "dark-mode" must be a number');
  }
  final expected = spec.mode == 'dark' ? 1 : 0;
  if ((flag.value as num).toInt() != expected) {
    throw TokenException(
      '${spec.relativePath}: "dark-mode" is ${flag.value}, expected $expected',
    );
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull {
    final iterator = this.iterator;
    return iterator.moveNext() ? iterator.current : null;
  }
}
