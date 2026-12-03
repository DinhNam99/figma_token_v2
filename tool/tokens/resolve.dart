import 'model.dart';
import 'names.dart';

/// A resolved color token.
class ResolvedColor {
  const ResolvedColor({
    required this.name,
    required this.path,
    required this.argb,
    required this.hex,
  });

  final String name;
  final String path;
  final int argb;
  final String hex;
}

/// A resolved state layer role with its three opacity variants.
class ResolvedStateLayer {
  const ResolvedStateLayer({
    required this.name,
    required this.opacity8,
    required this.opacity10,
    required this.opacity16,
  });

  final String name;
  final int opacity8;
  final int opacity10;
  final int opacity16;
}

/// A resolved group of extended colors.
class ResolvedExtendedGroup {
  const ResolvedExtendedGroup({
    required this.name,
    required this.typeName,
    required this.colors,
  });

  final String name;
  final String typeName;
  final List<ResolvedColor> colors;
}

/// A resolved type role.
class TypeStyleData {
  const TypeStyleData({
    required this.category,
    required this.variant,
    required this.fontFamily,
    required this.fontSize,
    required this.lineHeight,
    required this.fontWeight,
    required this.letterSpacing,
  });

  final String category;
  final String variant;
  final String fontFamily;
  final double fontSize;
  final double lineHeight;
  final int fontWeight;
  final double letterSpacing;
}

/// A resolved numeric token (spacing, radius, icon size, opacity).
class ResolvedNumber {
  const ResolvedNumber(this.name, this.value);

  final String name;
  final double value;
}

class ResolvedTheme {
  const ResolvedTheme({
    required this.mode,
    required this.schemes,
    required this.stateLayers,
    required this.extended,
  });

  final String mode;
  final List<ResolvedColor> schemes;
  final List<ResolvedStateLayer> stateLayers;
  final List<ResolvedExtendedGroup> extended;
}

class ResolvedBrand {
  const ResolvedBrand({
    required this.brand,
    required this.className,
    required this.light,
    required this.dark,
    required this.typeStyles,
    required this.radii,
  });

  final String brand;
  final String className;
  final ResolvedTheme light;
  final ResolvedTheme dark;

  /// Category (display, headline, ...) to variant (lg, lg-emphasized, ...).
  final Map<String, Map<String, TypeStyleData>> typeStyles;
  final List<ResolvedNumber> radii;
}

class UnresolvedAlias {
  const UnresolvedAlias({
    required this.mode,
    required this.path,
    required this.target,
    required this.targetSet,
    required this.fallbackHex,
  });

  final String mode;
  final String path;
  final String target;
  final String? targetSet;
  final String fallbackHex;
}

class NissanMismatch {
  const NissanMismatch({
    required this.mode,
    required this.path,
    required this.target,
    required this.snapshotHex,
    required this.targetHex,
  });

  final String mode;
  final String path;
  final String target;
  final String snapshotHex;
  final String targetHex;
}

class GroupCoverage {
  const GroupCoverage({
    required this.brand,
    required this.mode,
    required this.group,
    required this.total,
    required this.aliased,
    required this.resolved,
    required this.unresolved,
    required this.noAlias,
  });

  final String brand;
  final String mode;
  final String group;
  final int total;
  final int aliased;
  final int resolved;
  final int unresolved;
  final int noAlias;
}

class ResolvedDesign {
  const ResolvedDesign({
    required this.fileCounts,
    required this.brands,
    required this.spacing,
    required this.iconSizes,
    required this.disabledText,
    required this.disabledSurface,
    required this.unresolvedAliases,
    required this.nissanMismatches,
    required this.infinitiCoverage,
    required this.totalTokens,
  });

  final Map<String, int> fileCounts;
  final List<ResolvedBrand> brands;
  final List<ResolvedNumber> spacing;
  final List<ResolvedNumber> iconSizes;
  final ResolvedNumber disabledText;
  final ResolvedNumber disabledSurface;
  final List<UnresolvedAlias> unresolvedAliases;
  final List<NissanMismatch> nissanMismatches;
  final List<GroupCoverage> infinitiCoverage;
  final int totalTokens;
}

const _brands = ['nissan', 'infiniti'];
const _semanticGroups = {'schemes', 'state-layers', 'extended'};
const _brandGroups = {'font-family', 'Schemes', 'State Layers', 'Numbers'};
const _typeCategories = ['display', 'headline', 'title', 'body', 'label'];
const _typeVariants = [
  'lg',
  'lg-emphasized',
  'md',
  'md-emphasized',
  'sm',
  'sm-emphasized',
];
const _typeProperties = {
  'font-family',
  'font-weight',
  'font-size',
  'line-height',
  'letter-spacing',
};
const _opacityVariants = {
  'opacity-8': 'opacity8',
  'opacity-10': 'opacity10',
  'opacity-16': 'opacity16',
};
const _radiusOrder = [
  'none',
  'extraSmall',
  'small',
  'medium',
  'large',
  'extraLarge',
  'full',
];

/// Validates the token set and resolves it into brand/mode themes.
ResolvedDesign resolveDesign(TokenSet set) {
  final fileCounts = <String, int>{
    for (final entry in set.files.entries) entry.key: entry.value.tokens.length,
  };

  _validatePrimitives(_file(set, TokenKind.primitive, brand: 'nissan'));
  _validatePrimitives(_file(set, TokenKind.primitive, brand: 'infiniti'));
  _validateTypePrimitives(_file(set, TokenKind.typePrimitive));

  final semantic = {
    'light': _file(set, TokenKind.semantic, mode: 'light'),
    'dark': _file(set, TokenKind.semantic, mode: 'dark'),
  };
  _validateSemantic(semantic['light']!);
  _validateSemantic(semantic['dark']!);
  _validateSamePaths(
    semantic['light']!.tokens,
    semantic['dark']!.tokens,
    'semantic light/dark',
  );

  final brandLayers = <String, TokenFile>{
    for (final brand in _brands)
      brand: _file(set, TokenKind.brandLayer, brand: brand),
  };
  final layers = <String, Map<String, Token>>{};
  for (final brand in _brands) {
    _validateBrandLayer(brandLayers[brand]!);
    layers[brand] = _canonicalLayer(brandLayers[brand]!, brand);
  }

  final typeScales = <String, TokenFile>{
    for (final brand in _brands)
      brand: _file(set, TokenKind.typeScale, brand: brand),
  };
  final typeStyles = <String, Map<String, Map<String, TypeStyleData>>>{};
  for (final brand in _brands) {
    typeStyles[brand] = _typeStyles(typeScales[brand]!);
  }
  _validateSamePaths(
    typeScales['nissan']!.tokens,
    typeScales['infiniti']!.tokens,
    'typescale nissan/infiniti',
  );
  for (final brand in _brands) {
    _validateFontFamily(brand, layers[brand]!, typeStyles[brand]!);
  }

  final nissanRadii = _radii(layers['nissan']!, 'nissan');
  final infinitiRadii = _radii(layers['infiniti']!, 'infiniti');
  if (nissanRadii.map((value) => value.name).join(',') !=
      infinitiRadii.map((value) => value.name).join(',')) {
    throw TokenException('Nissan and Infiniti radii have different names');
  }

  final numbers = _numberScales(_file(set, TokenKind.number));
  final unresolved = <UnresolvedAlias>[];
  final mismatches = <NissanMismatch>[];
  final coverage = <GroupCoverage>[];

  final resolvedBrands = <ResolvedBrand>[];
  for (final brand in _brands) {
    final light = _resolveTheme(
      brand: brand,
      mode: 'light',
      tokens: semantic['light']!.tokens,
      layer: layers[brand]!,
      unresolved: unresolved,
      mismatches: mismatches,
      coverage: coverage,
    );
    final dark = _resolveTheme(
      brand: brand,
      mode: 'dark',
      tokens: semantic['dark']!.tokens,
      layer: layers[brand]!,
      unresolved: unresolved,
      mismatches: mismatches,
      coverage: coverage,
    );
    resolvedBrands.add(
      ResolvedBrand(
        brand: brand,
        className: '${toTypeName(brand)}Tokens',
        light: light,
        dark: dark,
        typeStyles: typeStyles[brand]!,
        radii: brand == 'nissan' ? nissanRadii : infinitiRadii,
      ),
    );
  }

  unresolved.sort(_compareUnresolved);
  mismatches.sort(_compareMismatch);

  final disabled = numbers['disabled']!;

  return ResolvedDesign(
    fileCounts: fileCounts,
    brands: resolvedBrands,
    spacing: numbers['spacing']!,
    iconSizes: numbers['icon']!,
    disabledText: disabled.firstWhere(
      (value) => value.name == 'disabledText',
      orElse: () => throw TokenException('Missing "disabled-text" token'),
    ),
    disabledSurface: disabled.firstWhere(
      (value) => value.name == 'disabledSurface',
      orElse: () => throw TokenException('Missing "disabled-surface" token'),
    ),
    unresolvedAliases: List.unmodifiable(unresolved),
    nissanMismatches: List.unmodifiable(mismatches),
    infinitiCoverage: List.unmodifiable(coverage),
    totalTokens: fileCounts.values.fold(0, (sum, count) => sum + count),
  );
}

TokenFile _file(TokenSet set, TokenKind kind, {String? brand, String? mode}) {
  for (final file in set.files.values) {
    final spec = file.spec;
    if (spec.kind == kind &&
        (brand == null || spec.brand == brand) &&
        (mode == null || spec.mode == mode)) {
      return file;
    }
  }
  throw TokenException('Missing token file for $kind/$brand/$mode');
}

void _validatePrimitives(TokenFile file) {
  for (final token in file.tokens) {
    if (token.type != 'color') {
      throw TokenException(
        '${token.source}: "${token.pointer}" must be a color',
      );
    }
    colorArgb(token);
  }
}

void _validateTypePrimitives(TokenFile file) {
  const allowed = {
    'font-family',
    'font-weight',
    'font-size',
    'line-height',
    'letter-spacing',
  };
  for (final token in file.tokens) {
    if (!allowed.contains(token.path.first)) {
      throw TokenException(
        '${token.source}: unsupported type primitive "${token.pointer}"',
      );
    }
  }
}

void _validateSemantic(TokenFile file) {
  for (final token in file.tokens) {
    final group = token.path.first;
    if (group == 'dark-mode') {
      if (token.path.length != 1 || token.type != 'number') {
        throw TokenException('${token.source}: invalid "dark-mode" token');
      }
      continue;
    }
    if (!_semanticGroups.contains(group)) {
      throw TokenException(
        '${token.source}: unsupported semantic group "$group"',
      );
    }
    if (token.type != 'color') {
      throw TokenException(
        '${token.source}: "${token.pointer}" must be a color',
      );
    }
    switch (group) {
      case 'schemes':
        if (token.path.length != 2) {
          throw TokenException(
            '${token.source}: scheme "${token.pointer}" must have depth 2',
          );
        }
        break;
      case 'state-layers':
        if (token.path.length != 3 ||
            !_opacityVariants.containsKey(token.path[2])) {
          throw TokenException(
            '${token.source}: invalid state layer "${token.pointer}"',
          );
        }
        break;
      case 'extended':
        if (token.path.length != 3) {
          throw TokenException(
            '${token.source}: extended color "${token.pointer}" must have '
            'depth 3',
          );
        }
        break;
    }
    colorArgb(token);
  }
}

void _validateBrandLayer(TokenFile file) {
  var hasFontFamily = false;
  for (final token in file.tokens) {
    final group = token.path.first;
    if (!_brandGroups.contains(group)) {
      throw TokenException(
        '${file.spec.relativePath}: unsupported brand group "$group"',
      );
    }
    if (group == 'font-family') {
      if (token.path.length != 1 || token.type != 'string') {
        throw TokenException(
          '${file.spec.relativePath}: invalid font-family token',
        );
      }
      hasFontFamily = true;
    } else if (group == 'Numbers') {
      if (token.type != 'number') {
        throw TokenException(
          '${file.spec.relativePath}: "${token.pointer}" must be a number',
        );
      }
    } else if (token.type != 'color') {
      throw TokenException(
        '${file.spec.relativePath}: "${token.pointer}" must be a color',
      );
    }
  }
  if (!hasFontFamily) {
    throw TokenException(
      '${file.spec.relativePath}: missing font-family token',
    );
  }
}

Map<String, Token> _canonicalLayer(TokenFile file, String brand) {
  final map = <String, Token>{};
  for (final token in file.tokens) {
    final key = canonicalKey(token.path);
    final existing = map[key];
    if (existing != null) {
      throw TokenException(
        '$brand brand layer: "${existing.pointer}" and "${token.pointer}" '
        'collapse to the same lookup key "$key"',
      );
    }
    map[key] = token;
  }
  return map;
}

void _validateFontFamily(
  String brand,
  Map<String, Token> layer,
  Map<String, Map<String, TypeStyleData>> styles,
) {
  final token = layer[canonicalKey(const ['font-family'])];
  if (token == null) {
    throw TokenException('$brand brand layer: missing font-family token');
  }
  final family = _stringValue(token);
  for (final category in styles.values) {
    for (final style in category.values) {
      if (style.fontFamily != family) {
        throw TokenException(
          '$brand typescale uses font family "${style.fontFamily}" but the '
          'brand layer font-family is "$family"',
        );
      }
    }
  }
}

void _validateSamePaths(List<Token> a, List<Token> b, String label) {
  final setA = a.map((token) => token.pointer).toSet();
  final setB = b.map((token) => token.pointer).toSet();
  final missing = setA.difference(setB);
  final extra = setB.difference(setA);
  if (missing.isNotEmpty || extra.isNotEmpty) {
    throw TokenException(
      '$label paths do not match'
      '${missing.isEmpty ? '' : '; missing: ${missing.join(', ')}'}'
      '${extra.isEmpty ? '' : '; extra: ${extra.join(', ')}'}',
    );
  }
}

Map<String, Map<String, TypeStyleData>> _typeStyles(TokenFile file) {
  final grouped = <String, Map<String, Map<String, Token>>>{};
  for (final token in file.tokens) {
    if (token.path.length != 3) {
      throw TokenException(
        '${file.spec.relativePath}: invalid type role "${token.pointer}"',
      );
    }
    final category = token.path[0];
    final variant = token.path[1];
    final property = token.path[2];
    if (!_typeCategories.contains(category)) {
      throw TokenException(
        '${file.spec.relativePath}: unknown type category "$category"',
      );
    }
    if (!_typeVariants.contains(variant)) {
      throw TokenException(
        '${file.spec.relativePath}: unknown type variant "$variant"',
      );
    }
    if (!_typeProperties.contains(property)) {
      throw TokenException(
        '${file.spec.relativePath}: unknown type property "$property"',
      );
    }
    grouped
            .putIfAbsent(category, () => {})
            .putIfAbsent(variant, () => {})[property] =
        token;
  }

  final result = <String, Map<String, TypeStyleData>>{};
  for (final category in _typeCategories) {
    final variants = grouped[category];
    if (variants == null) {
      throw TokenException(
        '${file.spec.relativePath}: missing type category "$category"',
      );
    }
    final styles = <String, TypeStyleData>{};
    for (final variant in _typeVariants) {
      final properties = variants[variant];
      if (properties == null) {
        throw TokenException(
          '${file.spec.relativePath}: missing type role "$category/$variant"',
        );
      }
      final keys = properties.keys.toSet();
      if (keys.length != _typeProperties.length ||
          !keys.containsAll(_typeProperties)) {
        throw TokenException(
          '${file.spec.relativePath}: type role "$category/$variant" must '
          'define exactly ${_typeProperties.join(', ')}',
        );
      }
      final family = _stringValue(properties['font-family']!);
      final weight = _intValue(properties['font-weight']!);
      final fontSize = _doubleValue(properties['font-size']!);
      final lineHeight = _doubleValue(properties['line-height']!);
      final letterSpacing = _doubleValue(properties['letter-spacing']!);
      if (fontSize <= 0 || lineHeight <= 0) {
        throw TokenException(
          '${file.spec.relativePath}: "$category/$variant" has a non-positive '
          'font size or line height',
        );
      }
      if (weight < 100 || weight > 900 || weight % 100 != 0) {
        throw TokenException(
          '${file.spec.relativePath}: "$category/$variant" has invalid font '
          'weight $weight',
        );
      }
      styles[variant] = TypeStyleData(
        category: category,
        variant: variant,
        fontFamily: family,
        fontSize: fontSize,
        lineHeight: lineHeight,
        fontWeight: weight,
        letterSpacing: letterSpacing,
      );
    }
    result[category] = styles;
  }
  return result;
}

List<ResolvedNumber> _radii(Map<String, Token> layer, String brand) {
  final values = <String, double>{};
  for (final token in layer.values) {
    if (token.path.length != 2 || token.path.first != 'Numbers') continue;
    final key = token.path[1];
    if (!key.startsWith('corner_')) {
      throw TokenException(
        '$brand brand layer: unexpected Numbers token "$key"',
      );
    }
    values[toIdentifier(key.substring('corner_'.length))] = _doubleValue(token);
  }
  if (values.length != _radiusOrder.length ||
      !_radiusOrder.every(values.containsKey)) {
    throw TokenException(
      '$brand brand layer: expected radii ${_radiusOrder.join(', ')}',
    );
  }
  return [for (final name in _radiusOrder) ResolvedNumber(name, values[name]!)];
}

Map<String, List<ResolvedNumber>> _numberScales(TokenFile file) {
  final result = <String, List<ResolvedNumber>>{
    'spacing': [],
    'corner-radius': [],
    'icon': [],
    'disabled': [],
  };
  const allowed = {'spacing', 'corner-radius', 'icon', 'disabled'};
  for (final token in file.tokens) {
    final group = token.path.first;
    if (!allowed.contains(group)) {
      throw TokenException(
        '${file.spec.relativePath}: unsupported number group "$group"',
      );
    }
    if (token.path.length != 2) {
      throw TokenException(
        '${file.spec.relativePath}: invalid number token "${token.pointer}"',
      );
    }
    final name = toIdentifier(token.path[1]);
    var value = _doubleValue(token);
    if (group == 'disabled') {
      value = value / 100;
    }
    result[group]!.add(ResolvedNumber(name, value));
  }

  for (final group in allowed) {
    final values = result[group]!;
    ensureUnique(values.map((value) => value.name), 'number group "$group"');
    values.sort((a, b) {
      final byValue = a.value.compareTo(b.value);
      return byValue != 0 ? byValue : a.name.compareTo(b.name);
    });
  }

  final disabled = result['disabled']!;
  if (disabled.length != 2 ||
      !disabled.any((value) => value.name == 'disabledText') ||
      !disabled.any((value) => value.name == 'disabledSurface')) {
    throw TokenException(
      '${file.spec.relativePath}: expected disabled-text and disabled-surface',
    );
  }
  return result;
}

ResolvedTheme _resolveTheme({
  required String brand,
  required String mode,
  required List<Token> tokens,
  required Map<String, Token> layer,
  required List<UnresolvedAlias> unresolved,
  required List<NissanMismatch> mismatches,
  required List<GroupCoverage> coverage,
}) {
  final counters = <String, _CoverageCounter>{};
  _CoverageCounter? counter(String group) => brand == 'infiniti'
      ? counters.putIfAbsent(group, _CoverageCounter.new)
      : null;

  final schemes = <ResolvedColor>[];
  for (final token in tokens.where((token) => token.path.first == 'schemes')) {
    final result = _resolveColor(
      token: token,
      brand: brand,
      mode: mode,
      layer: layer,
      unresolved: unresolved,
      mismatches: mismatches,
      counter: counter('schemes'),
    );
    schemes.add(
      ResolvedColor(
        name: toIdentifier(token.path[1]),
        path: token.pointer,
        argb: result.argb,
        hex: result.hex,
      ),
    );
  }
  schemes.sort((a, b) => a.name.compareTo(b.name));
  ensureUnique(schemes.map((value) => value.name), 'schemes');

  final stateGroups = <String, Map<String, int>>{};
  for (final token in tokens.where(
    (token) => token.path.first == 'state-layers',
  )) {
    final result = _resolveColor(
      token: token,
      brand: brand,
      mode: mode,
      layer: layer,
      unresolved: unresolved,
      mismatches: mismatches,
      counter: counter('state-layers'),
    );
    final role = toIdentifier(token.path[1]);
    final opacity = _opacityVariants[token.path[2]]!;
    stateGroups.putIfAbsent(role, () => {})[opacity] = result.argb;
  }
  final stateLayers = <ResolvedStateLayer>[];
  for (final entry in stateGroups.entries) {
    stateLayers.add(
      ResolvedStateLayer(
        name: entry.key,
        opacity8:
            entry.value['opacity8'] ??
            (throw TokenException(
              '$brand $mode state layer "${entry.key}" is missing opacity-8',
            )),
        opacity10:
            entry.value['opacity10'] ??
            (throw TokenException(
              '$brand $mode state layer "${entry.key}" is missing opacity-10',
            )),
        opacity16:
            entry.value['opacity16'] ??
            (throw TokenException(
              '$brand $mode state layer "${entry.key}" is missing opacity-16',
            )),
      ),
    );
  }
  stateLayers.sort((a, b) => a.name.compareTo(b.name));
  ensureUnique(stateLayers.map((value) => value.name), 'state layers');

  final extendedGroups = <String, List<ResolvedColor>>{};
  for (final token in tokens.where((token) => token.path.first == 'extended')) {
    final result = _resolveColor(
      token: token,
      brand: brand,
      mode: mode,
      layer: layer,
      unresolved: unresolved,
      mismatches: mismatches,
      counter: counter('extended'),
    );
    final group = toIdentifier(token.path[1]);
    extendedGroups
        .putIfAbsent(group, () => [])
        .add(
          ResolvedColor(
            name: toIdentifier(token.path[2]),
            path: token.pointer,
            argb: result.argb,
            hex: result.hex,
          ),
        );
  }
  final extended = <ResolvedExtendedGroup>[];
  for (final entry in extendedGroups.entries) {
    entry.value.sort((a, b) => a.name.compareTo(b.name));
    ensureUnique(
      entry.value.map((value) => value.name),
      'extended group "${entry.key}"',
    );
    extended.add(
      ResolvedExtendedGroup(
        name: entry.key,
        typeName: 'DesignSystemExtended${toTypeName(entry.key)}',
        colors: entry.value,
      ),
    );
  }
  extended.sort((a, b) => a.name.compareTo(b.name));
  ensureUnique(extended.map((value) => value.name), 'extended groups');

  if (brand == 'infiniti') {
    for (final group in ['schemes', 'state-layers', 'extended']) {
      final value = counters[group] ?? _CoverageCounter();
      coverage.add(
        GroupCoverage(
          brand: brand,
          mode: mode,
          group: group,
          total: value.total,
          aliased: value.aliased,
          resolved: value.resolved,
          unresolved: value.unresolved,
          noAlias: value.noAlias,
        ),
      );
    }
  }

  return ResolvedTheme(
    mode: mode,
    schemes: schemes,
    stateLayers: stateLayers,
    extended: extended,
  );
}

class _ResolvedColorValue {
  const _ResolvedColorValue(this.argb, this.hex);

  final int argb;
  final String hex;
}

_ResolvedColorValue _resolveColor({
  required Token token,
  required String brand,
  required String mode,
  required Map<String, Token> layer,
  required List<UnresolvedAlias> unresolved,
  required List<NissanMismatch> mismatches,
  required _CoverageCounter? counter,
}) {
  final snapshot = _ResolvedColorValue(colorArgb(token), colorHex(token));
  final target = token.aliasTarget;

  if (counter != null) {
    counter.total++;
    if (target == null) {
      counter.noAlias++;
    } else {
      counter.aliased++;
    }
  }
  if (target == null) return snapshot;

  final resolved = layer[canonicalKey(target.split('/'))];
  if (brand == 'nissan') {
    if (resolved != null) {
      final targetArgb = colorArgb(resolved);
      if (targetArgb != snapshot.argb) {
        mismatches.add(
          NissanMismatch(
            mode: mode,
            path: token.pointer,
            target: target,
            snapshotHex: snapshot.hex,
            targetHex: colorHex(resolved),
          ),
        );
      }
    }
    return snapshot;
  }

  if (resolved != null) {
    counter?.resolved++;
    return _ResolvedColorValue(colorArgb(resolved), colorHex(resolved));
  }

  counter?.unresolved++;
  unresolved.add(
    UnresolvedAlias(
      mode: mode,
      path: token.pointer,
      target: target,
      targetSet: token.aliasSet,
      fallbackHex: snapshot.hex,
    ),
  );
  return snapshot;
}

class _CoverageCounter {
  int total = 0;
  int aliased = 0;
  int resolved = 0;
  int unresolved = 0;
  int noAlias = 0;
}

/// Converts a Figma color token value to an opaque/alpha 8-bit ARGB integer.
int colorArgb(Token token) {
  if (token.type != 'color') {
    throw TokenException('${token.source}: "${token.pointer}" is not a color');
  }
  final value = token.value;
  if (value is! Map) {
    throw TokenException(
      '${token.source}: color "${token.pointer}" must be an object',
    );
  }
  final components = value['components'];
  if (components is! List || components.length < 3) {
    throw TokenException(
      '${token.source}: color "${token.pointer}" is missing sRGB components',
    );
  }
  final alpha = value['alpha'];
  if (alpha != null && alpha is! num) {
    throw TokenException(
      '${token.source}: color "${token.pointer}" has an invalid alpha',
    );
  }

  int channel(Object? raw, String name) {
    if (raw is! num) {
      throw TokenException(
        '${token.source}: color "${token.pointer}" has an invalid $name',
      );
    }
    return (raw.toDouble() * 255).round().clamp(0, 255);
  }

  final red = channel(components[0], 'red component');
  final green = channel(components[1], 'green component');
  final blue = channel(components[2], 'blue component');
  final alphaByte = ((alpha is num ? alpha.toDouble() : 1.0) * 255)
      .round()
      .clamp(0, 255);
  return (alphaByte << 24) | (red << 16) | (green << 8) | blue;
}

/// The original Figma hex string for a color token, if present.
String colorHex(Token token) {
  final value = token.value;
  if (value is Map) {
    final hex = value['hex'];
    if (hex is String && hex.isNotEmpty) return hex;
  }
  final argb = colorArgb(token);
  return '#${argb.toRadixString(16).padLeft(8, '0').toUpperCase()}';
}

String _stringValue(Token token) {
  if (token.type != 'string' || token.value is! String) {
    throw TokenException(
      '${token.source}: "${token.pointer}" must be a string',
    );
  }
  return token.value! as String;
}

int _intValue(Token token) {
  if (token.type != 'number' || token.value is! num) {
    throw TokenException(
      '${token.source}: "${token.pointer}" must be a number',
    );
  }
  final value = (token.value! as num).toDouble();
  if (value != value.roundToDouble()) {
    throw TokenException(
      '${token.source}: "${token.pointer}" must be a whole number',
    );
  }
  return value.toInt();
}

double _doubleValue(Token token) {
  if (token.type != 'number' || token.value is! num) {
    throw TokenException(
      '${token.source}: "${token.pointer}" must be a number',
    );
  }
  return (token.value! as num).toDouble();
}

int _compareUnresolved(UnresolvedAlias a, UnresolvedAlias b) {
  final byMode = a.mode.compareTo(b.mode);
  return byMode != 0 ? byMode : a.path.compareTo(b.path);
}

int _compareMismatch(NissanMismatch a, NissanMismatch b) {
  final byMode = a.mode.compareTo(b.mode);
  return byMode != 0 ? byMode : a.path.compareTo(b.path);
}
