# figma_code

Nissan and Infiniti design tokens for Flutter, generated from the Figma
Variables export in [`tokens/`](tokens/).

The package exposes the semantic layer only: Material 3 scheme roles, state
layers, extended colors, type roles, spacing, radii, icon sizes, and opacity
percentages. Primitive palettes and raw ramps are intentionally not exported.

## Usage

```dart
import 'package:figma_code/figma_code.dart';

// Resolve the token bundle through the theme layer.
final data = DesignSystemThemeFactory.create(
  brand: DesignSystemBrand.nissan,
  mode: isDark
      ? DesignSystemThemeMode.dark
      : DesignSystemThemeMode.light,
);

final tokens = data.tokens;
final primary = tokens.colors.primary;
final overlay = tokens.stateLayers.primary.opacity8;
final danger = tokens.extended.danger.danger;
final body = tokens.textStyles.body.md;
final gap = tokens.spacing.p4;
final radius = tokens.radii.medium;
```

To expose the same theme through `Theme.of(context)`, register the extension:

```dart
final light = DesignSystemThemeFactory.create(
  brand: DesignSystemBrand.nissan,
  mode: DesignSystemThemeMode.light,
);
final dark = DesignSystemThemeFactory.create(
  brand: DesignSystemBrand.nissan,
  mode: DesignSystemThemeMode.dark,
);

MaterialApp(
  theme: ThemeData(
    textTheme: light.textTheme,
    extensions: [DesignSystemTheme(data: light)],
  ),
  darkTheme: ThemeData(
    textTheme: dark.textTheme,
    extensions: [DesignSystemTheme(data: dark)],
  ),
  home: const HomePage(),
);

// Inside a widget:
final theme = DesignSystemTheme.of(context);
final tokens = theme.tokens;
final brand = theme.brand;
final mode = theme.mode;
```

## Layers

The generated API keeps the token and theme layers separate:

- **Token layer** — `DesignSystemTokens` plus the brand-specific
  `NissanTokens` / `InfinitiTokens` bundles in `tokens/types.dart`,
  `tokens/nissan.dart`, and `tokens/infiniti.dart`. These files contain values
  only.
- **Theme enums** — `DesignSystemBrand` and `DesignSystemThemeMode` in
  `theme/theme_enums.dart`.
- **Theme data** — `DesignSystemThemeData`, a brand/mode wrapper around a
  `DesignSystemTokens` bundle, with convenience getters for each token group, in
  `theme/theme_data.dart`.
- **Theme factory** — `DesignSystemThemeFactory`, which maps every brand/mode
  pair to its token bundle and wraps the result, in `theme/theme_factory.dart`.
- **Theme extension** — `DesignSystemTheme`, a Flutter `ThemeExtension` that
  exposes the active brand, mode, brightness, tokens, and token groups through
  `Theme.of(context)`, in `theme/theme_extension.dart`.

## Regenerating

`tokens/` is a read-only export from Figma; never hand-edit it.

```bash
flutter pub get
dart run tool/tokens.dart            # regenerate both generated layers
dart run tool/tokens.dart --check    # fail if committed output is stale
```

The token and theme layers have separate output options:

```bash
dart run tool/tokens.dart \
  --token-output lib/src/generated/tokens \
  --theme-output lib/src/generated/theme
```

Both options may point at the same directory; the theme imports are adjusted to
the relative location automatically. Generated files are committed. The
generator also writes a resolution report to `build/token_report.json`, which
lists unresolved aliases, Nissan/Figma mismatches, Infiniti coverage, and the
generated file names for each layer.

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
  package that owns the token output directory (read from the nearest
  `pubspec.yaml`). The font assets themselves are **not** bundled here; that
  package must declare them or Flutter falls back to the platform font.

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
flutter test test/design_system_test.dart # public API, factory, value anchors
flutter test test/widget/design_system_theme_test.dart # theme extension
```

The generator lives in [`tool/tokens/`](tool/tokens/) and uses only Dart (no
`build_runner`, no Node). Unknown token files, groups, or `$type` values are
structural errors: extend the registry and emitters deliberately when the design
system grows.

## Documentation

- [`GLOSSARY.md`](GLOSSARY.md) — domain language (brand, mode, state layer, ...).
- [`docs/adr/`](docs/adr/) — why token bundles are compile-time constants, how
  the theme layer selects them, why generated output is committed, and how token
  authority is decided.
