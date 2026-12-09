# Design Tokens

This context turns the Figma Variables export in `tokens/` into Flutter design
tokens for the Nissan and Infiniti brands.

## Language

**Token**:
A single design decision exported from Figma, stored as a `$type` / `$value`
pair with `$extensions` metadata.
_Avoid_: Variable, style

**Token file**:
One `.tokens.json` export under `tokens/`. The generator supports exactly the
ten files registered in `tool/tokens/model.dart`.
_Avoid_: Dataset, config

**Primitive palette**:
A raw color ramp such as `Nim Blue/40` or `infiniti neutral/20`. Primitives are
parsed for validation but never exported.
_Avoid_: Base color, raw token

**Brand layer**:
The brand-specific resolved layer (`nissan_brand.tokens.json`,
`infiniti_brand.tokens.json`) that supplies palettes, state layers, radii, and
alias targets.
_Avoid_: Brand theme, brand tokens

**Semantic token**:
A product-facing role from the semantic files (`schemes`, `state-layers`,
`extended`). Only semantic tokens appear in the public API.
_Avoid_: Alias token, design token (when a role is meant)

**Brand**:
Nissan or Infiniti, represented by `DesignSystemBrand`. The token bundles stay
compile-time constants; the theme factory selects one from the enum.
_Avoid_: Theme, product

**Mode**:
Light or dark, represented by `DesignSystemThemeMode`. Mode is a runtime
dimension selected through `ThemeData` or `Brightness`.
_Avoid_: Scheme, appearance, Flutter `ThemeMode`

**State layer**:
A color role rendered at 8%, 10%, or 16% opacity as an interaction overlay.
_Avoid_: Overlay, hover color

**Opacity variant**:
One of the three fixed state-layer opacities (`opacity8`, `opacity10`,
`opacity16`).
_Avoid_: Level, strength

**Type role**:
One of the 30 typography roles (five categories × six variants), each with
family, size, line height, weight, and letter spacing.
_Avoid_: Text style, font token

**Alias target**:
The Figma variable named in `com.figma.aliasData.targetVariableName` that a
semantic token points at.
_Avoid_: Reference, link

**Unresolved alias**:
An alias target that does not exist in any exported token file. Resolution falls
back to the semantic snapshot and records the fallback in the report.
_Avoid_: Missing token, broken reference

**Token bundle**:
One brand/mode `DesignSystemTokens` instance (`NissanTokens.light`, ...).
_Avoid_: Generated theme, output, theme file

**Theme data**:
`DesignSystemThemeData`, the wrapper pairing a brand and theme mode with its
resolved token bundle.
_Avoid_: Theme, tokens

**Theme factory**:
`DesignSystemThemeFactory`, the only place that maps a brand/mode pair to a
token bundle.
_Avoid_: Registry, resolver

**Theme extension**:
`DesignSystemTheme`, the Flutter `ThemeExtension` that exposes the active theme
data and its token groups through `Theme.of(context)`.
_Avoid_: InheritedWidget, provider

**Snapshot**:
The literal `$value` stored in the semantic file for a given mode. It is
authoritative for Nissan.
_Avoid_: Cache, export value
