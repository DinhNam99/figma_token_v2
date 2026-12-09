import 'resolve.dart';

/// Builds the machine-readable resolution report.
Map<String, Object?> buildReport(
  ResolvedDesign design, {
  required List<String> tokenFiles,
  required List<String> themeFiles,
  required String fontPackage,
}) {
  final inputs = design.fileCounts.entries.toList()
    ..sort((a, b) => a.key.compareTo(b.key));
  final coverage = [...design.infinitiCoverage]
    ..sort((a, b) {
      final byMode = a.mode.compareTo(b.mode);
      return byMode != 0 ? byMode : a.group.compareTo(b.group);
    });

  return {
    'inputs': {for (final entry in inputs) entry.key: entry.value},
    'totalTokens': design.totalTokens,
    'generatedFiles': {
      'tokens': tokenFiles.toList()..sort(),
      'theme': themeFiles.toList()..sort(),
    },
    'fontPackage': fontPackage,
    'unresolvedAliases': [
      for (final alias in design.unresolvedAliases)
        {
          'mode': alias.mode,
          'path': alias.path,
          'target': alias.target,
          'targetSet': alias.targetSet,
          'fallbackHex': alias.fallbackHex,
        },
    ],
    'nissanMismatches': [
      for (final mismatch in design.nissanMismatches)
        {
          'mode': mismatch.mode,
          'path': mismatch.path,
          'target': mismatch.target,
          'snapshotHex': mismatch.snapshotHex,
          'targetHex': mismatch.targetHex,
        },
    ],
    'infinitiCoverage': [
      for (final group in coverage)
        {
          'brand': group.brand,
          'mode': group.mode,
          'group': group.group,
          'total': group.total,
          'aliased': group.aliased,
          'resolved': group.resolved,
          'unresolved': group.unresolved,
          'noAlias': group.noAlias,
        },
    ],
  };
}
