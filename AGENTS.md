# AGENTS.md

## What this repo is

A Flutter package named `figma_code` that is still the `flutter create` template:
`lib/figma_code.dart` only exports a placeholder `Calculator`, and the only test
covers it. The real substance is `tokens/` — a design-token export from Figma
Variables (DTCG format). There is no token→Dart generator, no `build_runner`, no
`example/`, no CI, and the directory is not a git repo.

## Commands

```bash
flutter pub get
dart format .            # matches default Flutter formatting
flutter analyze
flutter test
flutter test test/figma_code_test.dart          # single file
flutter test --plain-name 'adds one'            # single test by name
```

`pubspec.yaml` pins `sdk: ^3.10.0-290.4.beta` (a Dart beta, currently shipped by
Flutter 3.38.0). Older Flutter/Dart installs fail `pub get`; don't "fix" the
constraint without checking the token tooling that depends on it.

Lint config is just `package:flutter_lints/flutter.yaml` (v6) — no custom rules.

## Tokens (`tokens/`)

Never run Dart/Flutter commands inside `tokens/`. It contains a stale
`.metadata` (`project_type: package`) and its own `.gitignore`, but **no
`pubspec.yaml`** — it is a JSON-only directory.

Files follow DTCG: `$type` / `$value` / `$extensions`, with Figma metadata in
`com.figma.*` keys. Aliases are recorded as
`$extensions.com.figma.aliasData.targetVariableName`, not resolved into values.

| Path | Contents |
| --- | --- |
| `color/primitive/{nissan,infiniti}_primitive.tokens.json` | Raw brand palettes |
| `color/primitive/brand/{nissan,infiniti}_brand.tokens.json` | Brand aliases (`Schemes`, `State Layers`, `Numbers`, `font-family`) |
| `color/semantic/{light,dark}.tokens.json` | Semantic aliases (`schemes`, `state-layers`, `extended`) |
| `typescale/{nissan,infiniti}.tokens.json` | Role type styles (`display`, `headline`, `title`, `body`, `label`) |
| `typescale/value.tokens.json` | Type primitives (`font-family` NI02/II02, `font-size`, ...) |
| `number/value.tokens.json` | `spacing`, `corner-radius`, `icon`, `disabled` primitives |

Cross-file invariants:

- Two brands (Nissan, Infiniti) and two modes (light, dark). `light`/`dark` have
  identical key trees; only values and the `dark-mode` flag (`0`/`1`) and
  `$extensions.com.figma.modeName` differ. Keep them in lockstep.
- `typescale/nissan` vs `typescale/infiniti` also share keys; the font family
  differs (`NI02` vs `II02`). Edit both brands unless the change is
  intentionally brand-specific.
- Color `$value` is an object (`colorSpace`, 0–1 `components`, `alpha`, `hex`),
  not a hex string. Convert before emitting Flutter `Color`.
- Keys contain spaces, uppercase, and `_`-prefixed private groups (e.g.
  `"Nim Blue"`, `_M3 Corner 2`). Sanitize when generating identifiers; do not
  rename keys in place.
- Font sizes are unitless numbers (`120`, `24`, ...) despite being pixels.

Tokens are not declared under `flutter: assets:` and therefore are not bundled
with the package. Add an assets entry if runtime loading is intended.

## Conventions

- Files are large, machine-exported JSON with Figma variable IDs. Make targeted
  edits, not whole-file rewrites or key reordering; output is compared against
  Figma exports.
- When implementing token consumption, keep generated Dart out of `lib/` root or
  document it here — nothing exists yet, so establish the pattern rather than
  assuming one.
