# figma_code

Nissan and Infiniti design tokens for Flutter, generated from the Figma
Variables export in [`tokens/`](tokens/).

The package exposes the semantic layer only: Material 3 scheme roles, state
layers, extended colors, type roles, spacing, radii, icon sizes, and opacity
percentages. Primitive palettes and raw ramps are intentionally not exported.

## Usage

```dart
import 'package:figma_code/figma_code.dart';

// Brand is chosen at build time; mode is chosen at runtime.
final tokens = isDark ? NissanTokens.dark : NissanTokens.light;

final primary = tokens.colors.primary;
final overlay = tokens.stateLayers.primary.opacity8;
final danger = tokens.extended.danger.danger;
final body = tokens.textStyles.body.md;
final gap = tokens.spacing.p4;
final radius = tokens.radii.medium;
```

To expose the same tokens through `Theme.of(context)`, register the extension:

```dart
MaterialApp(
  theme: ThemeData(
    textTheme: NissanTokens.light.textStyles.textTheme,
    extensions: const [DesignSystemTheme(tokens: NissanTokens.light)],
  ),
  darkTheme: ThemeData(
    textTheme: NissanTokens.dark.textStyles.textTheme,
    extensions: const [DesignSystemTheme(tokens: NissanTokens.dark)],
  ),
  home: const HomePage(),
);

// Inside a widget:
final tokens = DesignSystemTheme.of(context).tokens;
```

## Regenerating

`tokens/` is a read-only export from Figma; never hand-edit it.

```bash
flutter pub get
dart run tool/tokens.dart            # regenerate lib/src/generated
dart run tool/tokens.dart --check    # fail if committed output is stale
```

Generated files are committed. The generator also writes a resolution report to
`build/token_report.json`, which lists unresolved aliases, Nissan/Figma
mismatches, and Infiniti coverage.

## Brand and mode

- **Nissan** is authoritative: values come from the semantic snapshot
  (`color/semantic/light.tokens.json`, `dark.tokens.json`).
- **Infiniti** is derived by resolving semantic alias targets against the
  Infiniti brand layer. Schemes and state layers resolve fully; 23 extended
  colors per mode fall back to the mode-independent snapshot values because
  their Figma variable sets are not part of this export. Treat the Infiniti
  theme as experimental until per-brand semantic exports exist.
- Brand differences are real, not cosmetic: `NissanTokens.light.radii.medium`
  is `16`, `InfinitiTokens` is `4`; the primary colors differ by brand.
- The `NI02` / `II02` font families are emitted with `package:` set to the
  package that owns the output directory (read from the nearest `pubspec.yaml`).
  The font assets themselves are **not** bundled here; that package must declare
  them or Flutter falls back to the platform font.

## Development

```bash
dart format --set-exit-if-changed .
flutter analyze
flutter test
dart run tool/tokens.dart --check
```

Test suites:

```bash
flutter test test/tool/loader_test.dart    # token parsing and validation
flutter test test/tool/resolve_test.dart   # brand/mode resolution rules
flutter test test/tool/cli_test.dart       # generation, --check, idempotence
flutter test test/design_system_test.dart # public API and value anchors
```

The generator lives in [`tool/tokens/`](tool/tokens/) and uses only Dart (no
`build_runner`, no Node). Unknown token files, groups, or `$type` values are
structural errors: extend the registry and emitters deliberately when the design
system grows.

## Documentation

- [`GLOSSARY.md`](GLOSSARY.md) — domain language (brand, mode, state layer, ...).
- [`docs/adr/`](docs/adr/) — why brand is compile-time, why generated output is
  committed, and how token authority is decided.
