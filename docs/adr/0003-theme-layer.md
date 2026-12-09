# Separate the theme layer from the generated token bundles

The generated token files expose one `DesignSystemTokens` value per brand and
mode. Applications also need a single API that selects a brand and mode,
wraps the result, and exposes it through Flutter's `ThemeData`. Putting that
selection logic in the token files would mix values with runtime policy and make
the generated token classes harder to use directly.

We therefore generate four theme-layer components alongside the token layer:

- `DesignSystemBrand` and `DesignSystemThemeMode` enums.
- `DesignSystemThemeData`, which pairs a brand and mode with its token bundle.
- `DesignSystemThemeFactory`, the only mapping from a brand/mode pair to tokens.
- `DesignSystemTheme`, a `ThemeExtension` that exposes the active theme data and
  its token groups through `Theme.of(context)`.

Token bundles remain compile-time constants and can still be used directly. The
factory adds runtime brand selection; this extends the earlier brand/mode model
in ADR 0001 without changing token authority or resolution rules.

Status: accepted

Consequences: applications may select the brand at runtime through the enum, or
keep it fixed and call the factory with one brand. Theme consumers read values
from `DesignSystemTheme`; they do not duplicate the brand/mode mapping.
