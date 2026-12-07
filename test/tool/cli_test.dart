import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../tool/tokens/cli.dart';
import 'test_support.dart';

void main() {
  test('generates both brands and is idempotent', () async {
    final temp = createTempProject();
    addTearDown(() => temp.deleteSync(recursive: true));
    final logs = <String>[];

    expect(await runCli([], root: temp, log: logs.add), 0);
    expect(logs.join('\n'), contains('Generated 4 files'));

    final output = Directory(p.join(temp.path, 'lib', 'src', 'generated'));
    final files = [
      'types.dart',
      'nissan.dart',
      'infiniti.dart',
      'design_system_theme.dart',
    ];
    for (final name in files) {
      expect(File(p.join(output.path, name)).existsSync(), isTrue);
    }
    final nissanSource = File(
      p.join(output.path, 'nissan.dart'),
    ).readAsStringSync();
    expect(nissanSource, contains("package: 'figma_code'"));
    expect(nissanSource, contains("fontFamily: 'NI02'"));
    final firstRun = {
      for (final name in files)
        name: File(p.join(output.path, name)).readAsBytesSync(),
    };

    expect(await runCli([], root: temp, log: logs.add), 0);
    for (final name in files) {
      expect(
        File(p.join(output.path, name)).readAsBytesSync(),
        firstRun[name],
        reason: '$name is not deterministic',
      );
    }
  });

  test('uses the output package name in TextStyle.package', () async {
    final temp = createTempProject();
    addTearDown(() => temp.deleteSync(recursive: true));
    final pubspec = File(p.join(temp.path, 'pubspec.yaml'));
    pubspec.writeAsStringSync(
      pubspec.readAsStringSync().replaceFirst(
        'name: figma_code',
        'name: custom_tokens',
      ),
    );

    expect(await runCli([], root: temp, log: (_) {}), 0);

    final nissanSource = File(
      p.join(temp.path, 'lib', 'src', 'generated', 'nissan.dart'),
    ).readAsStringSync();
    expect(nissanSource, contains("package: 'custom_tokens'"));

    final report = File(
      p.join(temp.path, 'build', 'token_report.json'),
    ).readAsStringSync();
    expect(report, contains('"fontPackage": "custom_tokens"'));
  });

  test('check mode succeeds on fresh output and fails on drift', () async {
    final temp = createTempProject();
    addTearDown(() => temp.deleteSync(recursive: true));
    final logs = <String>[];

    expect(await runCli([], root: temp, log: logs.add), 0);
    expect(await runCli(['--check'], root: temp, log: logs.add), 0);

    final nissan = File(
      p.join(temp.path, 'lib', 'src', 'generated', 'nissan.dart'),
    );
    nissan.writeAsStringSync('${nissan.readAsStringSync()}\n');
    expect(await runCli(['--check'], root: temp, log: logs.add), 1);
    expect(logs.join('\n'), contains('nissan.dart differs'));

    expect(await runCli([], root: temp, log: logs.add), 0);
    expect(await runCli(['--check'], root: temp, log: logs.add), 0);
  });

  test('removes stale generated files', () async {
    final temp = createTempProject();
    addTearDown(() => temp.deleteSync(recursive: true));
    final stale = File(
      p.join(temp.path, 'lib', 'src', 'generated', 'stale.dart'),
    )..createSync(recursive: true);
    expect(stale.existsSync(), isTrue);

    expect(await runCli([], root: temp, log: (_) {}), 0);
    expect(stale.existsSync(), isFalse);
  });

  test('writes a resolution report', () async {
    final temp = createTempProject();
    addTearDown(() => temp.deleteSync(recursive: true));

    expect(await runCli([], root: temp, log: (_) {}), 0);
    final report = File(p.join(temp.path, 'build', 'token_report.json'));
    expect(report.existsSync(), isTrue);
    final contents = report.readAsStringSync();
    expect(contents, contains('"unresolvedAliases"'));
    expect(contents, contains('"infinitiCoverage"'));
  });

  test('honors custom output and report paths', () async {
    final temp = createTempProject();
    addTearDown(() => temp.deleteSync(recursive: true));
    final logs = <String>[];

    final exit = await runCli(
      ['--output', 'generated', '--report', 'reports/tokens.json'],
      root: temp,
      log: logs.add,
    );
    expect(exit, 0);
    expect(
      File(p.join(temp.path, 'generated', 'nissan.dart')).existsSync(),
      isTrue,
    );
    expect(
      File(p.join(temp.path, 'reports', 'tokens.json')).existsSync(),
      isTrue,
    );
    expect(logs.join('\n'), contains('warning:'));
    expect(logs.join('\n'), contains('reports/tokens.json'));
  });

  test('returns 2 for a structural error', () async {
    final temp = Directory.systemTemp.createTempSync('figma_code_test_');
    addTearDown(() => temp.deleteSync(recursive: true));
    final logs = <String>[];

    expect(await runCli([], root: temp, log: logs.add), 2);
    expect(logs.join('\n'), contains('Token directory not found'));
  });

  test('returns 2 for invalid arguments', () async {
    final logs = <String>[];
    expect(await runCli(['--nope'], log: logs.add), 2);
    expect(logs.join('\n'), contains('error:'));
  });

  test('committed output is up to date', () async {
    final logs = <String>[];
    final exit = await runCli(
      ['--check'],
      root: Directory(repoRoot),
      log: logs.add,
    );
    expect(
      exit,
      0,
      reason:
          'Run dart run tool/tokens.dart and commit the result.\n'
          '${logs.join('\n')}',
    );
  });
}
