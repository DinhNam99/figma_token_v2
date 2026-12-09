# Brand is compile-time, mode is runtime; snapshots win for Nissan

Semantic color files are not brand-neutral: `color/semantic/light.tokens.json`
contains Nissan-resolved values (`schemes/primary` is `#0061A3`) whose aliases
point into a brand variable set. Infiniti values can only be recovered by
resolving those aliases against the Infiniti brand layer, which is incomplete
for 23 extended colors per mode. We therefore model brand as a compile-time
dimension (`NissanTokens` / `InfinitiTokens`) and mode as a runtime dimension
(`.light` / `.dark`), use the snapshot as authoritative for Nissan, and resolve
aliases for Infiniti with a reported fallback. This keeps Nissan pixel-exact
while making Infiniti usable today without pretending the two are symmetrical.

Status: accepted; brand selection is extended by ADR 0003

Consequences: Nissan error-palette values intentionally differ from the brand
layer targets (three tokens in light, four in dark); the generator reports them
instead of reconciling them. Infiniti remains marked experimental until Figma
exports semantic light/dark per brand.
