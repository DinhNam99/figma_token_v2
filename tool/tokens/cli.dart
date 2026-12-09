import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:path/path.dart' as p;

import 'emit.dart';
import 'loader.dart';
import 'model.dart';
import 'report.dart';
import 'resolve.dart';

/// Runs the token generator. Returns the process exit code.
///
/// 0 = success, 1 = generated output is stale (only with `--check`),
/// 2 = structural error or invalid invocation.
Future<int> runCli(
  List<String> argv, {
  Directory? root,
  void Function(String message)? log,
}) async {
  final void Function(String message) print = log ?? stdout.writeln;
  final parser = ArgParser()
    ..addFlag(
      'check',
      negatable: false,
      help: 'Fail when generated files drift.',
    )
    ..addFlag('verbose', abbr: 'v', negatable: false, help: 'Print details.')
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Show this help.')
    ..addOption(
      'report',
      defaultsTo: p.join('build', 'token_report.json'),
      help: 'Path for the resolution report.',
    )
    ..addSeparator('Token output:')
    ..addOption(
      'token-output',
      defaultsTo: p.join('lib', 'src', 'generated', 'tokens'),
      help: 'Directory for generated token files.',
    )
    ..addSeparator('Theme output:')
    ..addOption(
      'theme-output',
      defaultsTo: p.join('lib', 'src', 'generated', 'theme'),
      help: 'Directory for generated theme files.',
    );

  ArgResults args;
  try {
    args = parser.parse(argv);
  } on FormatException catch (error) {
    print('error: ${error.message}');
    print(parser.usage);
    return 2;
  }
  if (args.flag('help')) {
    print(parser.usage);
    return 0;
  }
  if (args.rest.isNotEmpty) {
    print('error: unexpected arguments: ${args.rest.join(' ')}');
    print(parser.usage);
    return 2;
  }

  final projectRoot = root ?? Directory.current;
  final tokenOutputDir = _resolveDirectory(
    args.option('token-output')!,
    projectRoot,
  );
  final themeOutputDir = _resolveDirectory(
    args.option('theme-output')!,
    projectRoot,
  );
  final reportFile = _resolveFile(args.option('report')!, projectRoot);
  final check = args.flag('check');
  final verbose = args.flag('verbose');

  try {
    final set = loadTokenSet(p.join(projectRoot.path, 'tokens'));
    final design = resolveDesign(set);
    final fontPackage = _readPackageName(tokenOutputDir);
    final tokenFiles = emitTokenFiles(design, fontPackage: fontPackage);
    final themeFiles = emitThemeFiles(
      tokenImportPrefix: _relativeDirectory(themeOutputDir, tokenOutputDir),
    );
    final tokenNames = _sortedNames(tokenFiles);
    final themeNames = _sortedNames(themeFiles);
    final sections = p.equals(tokenOutputDir.path, themeOutputDir.path)
        ? [
            _OutputSection(
              directory: tokenOutputDir,
              files: {...tokenFiles, ...themeFiles},
            ),
          ]
        : [
            _OutputSection(
              directory: tokenOutputDir,
              files: tokenFiles,
              label: 'token',
            ),
            _OutputSection(
              directory: themeOutputDir,
              files: themeFiles,
              label: 'theme',
            ),
          ];

    final report = buildReport(
      design,
      tokenFiles: tokenNames,
      themeFiles: themeNames,
      fontPackage: fontPackage,
    );
    reportFile.parent.createSync(recursive: true);
    reportFile.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(report)}\n',
    );
    if (design.unresolvedAliases.isNotEmpty) {
      print(
        'warning: ${design.unresolvedAliases.length} Infiniti aliases fell '
        'back to snapshot values (see '
        '${p.relative(reportFile.path, from: projectRoot.path)}).',
      );
    }
    if (design.nissanMismatches.isNotEmpty) {
      print(
        'warning: ${design.nissanMismatches.length} Nissan semantic colors '
        'differ from their brand-layer aliases (see '
        '${p.relative(reportFile.path, from: projectRoot.path)}).',
      );
    }

    if (check) {
      final temp = Directory.systemTemp.createTempSync('figma_code_tokens_');
      try {
        final tempDirs = <Directory>[];
        for (var index = 0; index < sections.length; index++) {
          final tempDir = Directory(p.join(temp.path, 'output$index'));
          _writeFiles(tempDir, sections[index].files);
          tempDirs.add(tempDir);
        }
        await _formatFiles([
          for (var index = 0; index < sections.length; index++)
            for (final name in sections[index].names)
              p.join(tempDirs[index].path, name),
        ]);
        final drift = <String>[];
        for (var index = 0; index < sections.length; index++) {
          drift.addAll(
            _findDrift(
              sections[index].directory,
              tempDirs[index],
              sections[index].names,
              print,
            ),
          );
        }
        if (verbose) _printSummary(print, design, sections);
        if (drift.isNotEmpty) {
          print('error: generated output is out of date:');
          for (final message in drift) {
            print('  - $message');
          }
          return 1;
        }
        print('Generated output is up to date.');
        return 0;
      } finally {
        temp.deleteSync(recursive: true);
      }
    }

    for (final section in sections) {
      section.directory.createSync(recursive: true);
      _deleteStaleFiles(section.directory, section.names);
      _writeFiles(section.directory, section.files);
    }
    await _formatFiles([
      for (final section in sections)
        for (final name in section.names) p.join(section.directory.path, name),
    ]);
    if (verbose) _printSummary(print, design, sections);
    for (final section in sections) {
      final location = p.relative(section.directory.path);
      final files = section.names.length;
      final kind = section.label;
      print(
        kind == null
            ? 'Generated $files files in $location.'
            : 'Generated $files $kind files in $location.',
      );
    }
    return 0;
  } on TokenException catch (error) {
    print('error: $error');
    return 2;
  } on FileSystemException catch (error) {
    print(
      'error: ${error.message}${error.path == null ? '' : ' (${error.path})'}',
    );
    return 2;
  } on ProcessException catch (error) {
    print('error: could not run dart format: ${error.message}');
    return 2;
  }
}

void _writeFiles(Directory dir, Map<String, String> files) {
  dir.createSync(recursive: true);
  for (final entry in files.entries) {
    File(p.join(dir.path, entry.key)).writeAsStringSync(entry.value);
  }
}

Future<void> _formatFiles(List<String> files) async {
  if (files.isEmpty) return;
  final executable = Platform.resolvedExecutable;
  final dart = p.basename(executable) == 'dart' ? executable : 'dart';
  final result = await Process.run(dart, ['format', ...files]);
  if (result.exitCode != 0) {
    throw TokenException(
      'dart format failed:\n${result.stdout}\n${result.stderr}',
    );
  }
}

List<String> _findDrift(
  Directory expected,
  Directory actual,
  List<String> names,
  void Function(String message) print,
) {
  final drift = <String>[];
  for (final name in names) {
    final expectedFile = File(p.join(expected.path, name));
    if (!expectedFile.existsSync()) {
      drift.add('missing $name');
      continue;
    }
    final expectedBytes = expectedFile.readAsBytesSync();
    final actualBytes = File(p.join(actual.path, name)).readAsBytesSync();
    if (!_sameBytes(expectedBytes, actualBytes)) {
      drift.add('$name differs');
    }
  }
  if (expected.existsSync()) {
    final expectedNames = expected
        .listSync()
        .whereType<File>()
        .map((file) => p.basename(file.path))
        .where((name) => name.endsWith('.dart'))
        .toSet();
    for (final extra in expectedNames.difference(names.toSet())) {
      drift.add('unexpected $extra');
    }
  }
  if (drift.isNotEmpty) {
    for (final message in drift) {
      print('drift: $message');
    }
  }
  return drift;
}

bool _sameBytes(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var index = 0; index < a.length; index++) {
    if (a[index] != b[index]) return false;
  }
  return true;
}

void _deleteStaleFiles(Directory dir, List<String> names) {
  final expected = names.toSet();
  for (final entity in dir.listSync()) {
    if (entity is File &&
        entity.path.endsWith('.dart') &&
        !expected.contains(p.basename(entity.path))) {
      entity.deleteSync();
    }
  }
}

void _printSummary(
  void Function(String message) print,
  ResolvedDesign design,
  List<_OutputSection> sections,
) {
  print(
    'input files: ${design.fileCounts.length} (${design.totalTokens} tokens)',
  );
  for (final entry in design.fileCounts.entries) {
    print('  ${entry.key}: ${entry.value}');
  }
  for (final section in sections) {
    final label = section.label ?? 'output';
    print('$label output: ${p.relative(section.directory.path)}');
    print('$label files: ${section.names.join(', ')}');
  }
  print('unresolved aliases: ${design.unresolvedAliases.length}');
  print('nissan mismatches: ${design.nissanMismatches.length}');
  for (final group in design.infinitiCoverage) {
    print(
      'infiniti/${group.mode}/${group.group}: '
      '${group.resolved}/${group.total} resolved, '
      '${group.unresolved} unresolved, ${group.noAlias} unaliased',
    );
  }
}

Directory _resolveDirectory(String path, Directory root) =>
    Directory(p.isAbsolute(path) ? path : p.join(root.path, path));

File _resolveFile(String path, Directory root) =>
    File(p.isAbsolute(path) ? path : p.join(root.path, path));

/// Returns the relative path from [from] to [to] using Dart import separators.
String _relativeDirectory(Directory from, Directory to) {
  final relative = p.relative(to.absolute.path, from: from.absolute.path);
  return relative == '.' ? '' : p.split(relative).join('/');
}

List<String> _sortedNames(Map<String, String> files) =>
    files.keys.toList()..sort();

class _OutputSection {
  _OutputSection({required this.directory, required this.files, this.label});

  final Directory directory;
  final Map<String, String> files;
  final String? label;

  List<String> get names => _sortedNames(files);
}

/// Finds the package that owns [outputDir] and returns its pubspec name.
///
/// Generated `TextStyle` values use this name as their `package` argument so
/// Flutter resolves the brand font from the package that ships the tokens.
String _readPackageName(Directory outputDir) {
  var current = outputDir.absolute;
  while (true) {
    final pubspec = File(p.join(current.path, 'pubspec.yaml'));
    if (pubspec.existsSync()) {
      final match = RegExp(
        r'''^name:\s*['"]?([A-Za-z_][A-Za-z0-9_]*)['"]?\s*$''',
        multiLine: true,
      ).firstMatch(pubspec.readAsStringSync());
      if (match == null) {
        throw TokenException('${pubspec.path}: missing a valid "name:" field');
      }
      return match.group(1)!;
    }
    final parent = current.parent;
    if (parent.path == current.path) break;
    current = parent;
  }
  throw TokenException(
    'Could not find pubspec.yaml above ${outputDir.path}; '
    'cannot determine TextStyle.package',
  );
}
