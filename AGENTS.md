# AGENTS.md

## What this repo is

A Flutter package (`figma_code`) that exposes Nissan and Infiniti design tokens
generated from the Figma Variables export in `tokens/`. The public API is
generated into `lib/src/generated/` and committed; consumers import
`package:figma_code/figma_code.dart` and never touch Figma JSON at runtime.

The generator is a pure-Dart CLI in `tool/tokens/` (no `build_runner`, no Node).
It parses the ten supported token files, resolves brand/mode values, emits
Dart, formats it, and writes `build/token_report.json`.

## Commands

```bash
flutter pub get
dart run tool/tokens.dart            # regenerate token and theme outputs
dart run tool/tokens.dart --check    # fail if committed output is stale
dart format --set-exit-if-changed .
flutter analyze
flutter test
```

Focused tests:

```bash
flutter test test/tool/loader_test.dart
flutter test test/tool/resolve_test.dart
flutter test test/tool/cli_test.dart
flutter test test/design_system_test.dart
flutter test test/widget/design_system_theme_test.dart
```

`pubspec.yaml` pins a Dart beta (`^3.10.0-290.4.beta`, shipped by Flutter
3.38.0). Do not relax it to work around a local SDK; `--check` depends on the
same formatter that produced the committed files.

## Generated code

The generator keeps the token layer and the theme layer in separate files and
separate output directories:

- **Token layer** (`lib/src/generated/tokens/`)
  - `types.dart` — token classes and `DesignSystemTokens`.
  - `nissan.dart`, `infiniti.dart` — `NissanTokens` / `InfinitiTokens` with
    `light` and `dark`.
- **Theme layer** (`lib/src/generated/theme/`)
  - `theme_enums.dart` — `DesignSystemBrand` and `DesignSystemThemeMode`.
  - `theme_data.dart` — `DesignSystemThemeData`, the brand/mode wrapper around
    `DesignSystemTokens`.
  - `theme_factory.dart` — `DesignSystemThemeFactory`, the brand/mode-to-token
    mapping.
  - `theme_extension.dart` — `DesignSystemTheme`, a single-field
    `ThemeExtension` with snap `lerp` and token-group getters.
- `lib/design_system.dart` — hand-written public barrel; `lib/figma_code.dart`
  re-exports it.

The CLI writes tokens with `--token-output` and theme files with
`--theme-output`; both default under `lib/src/generated/`. Theme files import
the token files by a computed relative path, including when both outputs share a
directory.

Never edit generated files by hand. After changing `tokens/` or the generator,
run `dart run tool/tokens.dart`, then `--check`, tests, and commit the result.
The CLI deletes stale `.dart` files in each output directory.

## Token source and authority

`tokens/` is a read-only Figma export. It contains a stale `.metadata`
(`project_type: package`) and its own `.gitignore`, but **no `pubspec.yaml`** —
never run Dart/Flutter commands inside it.

Source-of-truth rules (implemented in `tool/tokens/resolve.dart`):

- **Nissan** values are the semantic snapshot literals (authoritative). Their
  error-palette aliases disagree with the brand layer by design; the generator
  reports 3 mismatches in light and 4 in dark. Do not "fix" these silently.
- **Infiniti** resolves semantic aliases against the Infiniti brand layer.
  Schemes (46) and state layers (147) resolve fully; 23 extended colors per mode
  fall back to the snapshot because their Figma sets (`Opacity`, `Fixed Colors`,
  `Common Colors`) are not exported. Infiniti is marked experimental in docs.
- **State layers** come from semantic files; they are an exact duplicate of the
  brand `State Layers` after camel/kebab normalization. Do not emit both.
- **Corner radii** come from brand `Numbers.corner_*` (Nissan `8/12/16/24/32`,
  Infiniti `2/3/4/8/12`), not `number/value` `corner-radius`.
- **Spacing, icon sizes, opacity** come from `number/value`; `disabled` values
  are percentages (38, 12) converted to `0.38`, `0.12`.
- Primitives are parsed for validation but never exported; the public API is
  semantic-only.

Token files are a DTCG subset: `$type`, `$value`, `$extensions`, with Figma
metadata in `com.figma.*`. Aliases live in
`$extensions.com.figma.aliasData.targetVariableName`; the lookup key ignores
case and separators (`Schemes/Primary/40` matches `Schemes/Primary/40`,
`State Layers/onPrimary/...` matches `state-layers/on-primary/...`).

## Emission rules

- Colors become precomputed 8-bit ARGB `const Color(0xAARRGGBB)`; alpha and
  channels are rounded from Figma floats (max 1/255 drift, documented in the
  generated header). State-layer alpha `0.08` becomes `0x14`.
- Identifiers: kebab/space → camel, leading `_` dropped, digit-leading names get
  a `v` prefix, Dart keywords fail. Identical names in one namespace are
  structural errors (`toIdentifier` / `ensureUnique` in `tool/tokens/names.dart`).
- Type roles emit `TextStyle` with `height: lineHeight / fontSize` (absolute
  Figma px, not a multiplier). Weights 300/400 map to `FontWeight.w300/w400`.
  `TextTheme` maps only the 15 non-emphasized roles; emphasized styles stay
  opt-in. Every style also sets `package:` to the package that owns the output
  directory (nearest `pubspec.yaml`); the `NI02` / `II02` fonts are referenced,
  not bundled.
- Unknown token file, group, `$type`, or missing property is a hard error
  (exit 2), not a warning. `--check` returns 1 only on drift.

## Adding a token category

1. Register the file/group in `tool/tokens/model.dart` (and validation in
   `resolve.dart`).
2. Resolve it into a brand/mode structure and add it to `ResolvedDesign`.
3. Add the type class and brand emission in `tool/tokens/emit.dart`.
4. Run the generator, update value-anchor tests, and commit the generated diff.

Brand/mode pair files must keep identical key trees; the resolver enforces this
for semantic light/dark and the two typescales. The `tokens/` files are large
machine exports: make targeted edits only when the design team asks, and never
reorder or reformat them.

## Docs

- `README.md` — usage and regeneration.
- `GLOSSARY.md` — domain terms (brand, mode, state layer, alias target, ...).
- `docs/adr/0001-*` — brand/mode model and snapshot authority.
- `docs/adr/0002-*` — Dart CLI codegen and committed output.
