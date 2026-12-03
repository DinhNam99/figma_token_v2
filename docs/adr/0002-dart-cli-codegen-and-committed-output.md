# A Dart CLI generates committed Dart; `--check` detects drift

The token export is small enough (1,812 leaves, 10 files) that a plain Dart CLI
is simpler than `build_runner` or a Node/Style Dictionary pipeline: one
toolchain, no codegen plugin lifecycle, and the generator is testable as normal
Dart. Generated files live in `lib/src/generated/` and are committed so package
consumers need no codegen step and code review can see token diffs. The CLI
formats its output with `dart format` and `--check` regenerates to a temp
directory and compares bytes, which makes drift a CI-friendly failure.

Status: accepted

Considered options: `build_runner` (adds a second generated-artifact mechanism
for one task), Style Dictionary (adds Node plus a translation layer when the
DTCG subset used here is straightforward).

Consequences: `dart run tool/tokens.dart` must be run after changing `tokens/`;
generated files must never be hand-edited. The check relies on the repository's
Dart formatter version, so the Dart SDK constraint in `pubspec.yaml` is part of
the generated-output contract.
