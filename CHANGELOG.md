## Unreleased

* Split the generated API into a token layer and a theme layer.
* Add `DesignSystemBrand`, `DesignSystemThemeMode`, `DesignSystemThemeData`, and
  `DesignSystemThemeFactory`.
* `DesignSystemTheme` now wraps theme data and exposes the active brand, mode,
  brightness, tokens, and token groups through `Theme.of(context)`.
* Split generation output into `--token-output` and `--theme-output`
  directories, with theme imports computed relative to the token output.

## 0.1.0

* Generate Nissan and Infiniti design tokens from the Figma Variables export.
* Expose Material 3 scheme roles, state layers, extended colors, type roles,
  spacing, corner radii, icon sizes, and opacity percentages.
* Add `DesignSystemTheme`, a `ThemeExtension` for context-based token access.
* Add `dart run tool/tokens.dart` with a `--check` drift gate and a JSON
  resolution report.
