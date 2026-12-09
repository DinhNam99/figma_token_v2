import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../tool/tokens/cli.dart';
import 'test_support.dart';

void main() {
  test('generates both layers and is idempotent', () async {
    final temp = createTempProject();
    addTearDown(() => temp.deleteSync(recursive: true));
    final logs = <String>[];

    expect(await runCli([], root: temp, log: logs.add), 0);
    expect(logs.join('\n'), contains('Generated 3 token files'));
    expect(logs.join('\n'), contains('Generated 4 theme files'));

    final tokenOutput = Directory(
      p.join(temp.path, 'lib', 'src', 'generated', 'tokens'),
    );
    final themeOutput = Directory(
      p.join(temp.path, 'lib', 'src', 'generated', 'theme'),
    );
    final tokenFiles = ['types.dart', 'nissan.dart', 'infiniti.dart'];
    final themeFiles = [
      'theme_enums.dart',
      'theme_data.dart',
      'theme_factory.dart',
      'theme_extension.dart',
    ];
    for (final name in tokenFiles) {
      expect(File(p.join(tokenOutput.path, name)).existsSync(), isTrue);
    }
    for (final name in themeFiles) {
      expect(File(p.join(themeOutput.path, name)).existsSync(), isTrue);
    }
    final nissanSource = File(
      p.join(tokenOutput.path, 'nissan.dart'),
    ).readAsStringSync();
    expect(nissanSource, contains("package: 'figma_code'"));
    expect(nissanSource, contains("fontFamily: 'NI02'"));

    final extensionSource = File(
      p.join(themeOutput.path, 'theme_extension.dart'),
    ).readAsStringSync();
    expect(extensionSource, contains("import '../tokens/types.dart';"));

    final firstRun = {
      for (final name in tokenFiles)
        'tokens/$name': File(p.join(tokenOutput.path, name)).readAsBytesSync(),
      for (final name in themeFiles)
        'theme/$name': File(p.join(themeOutput.path, name)).readAsBytesSync(),
    };

    expect(await runCli([], root: temp, log: logs.add), 0);
    for (final entry in firstRun.entries) {
      final parts = entry.key.split('/');
      final layer = parts[0];
      final name = parts[1];
      final directory = layer == 'tokens' ? tokenOutput : themeOutput;
      expect(
        File(p.join(directory.path, name)).readAsBytesSync(),
        entry.value,
        reason: '${entry.key} is not deterministic',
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
      p.join(temp.path, 'lib', 'src', 'generated', 'tokens', 'nissan.dart'),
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
      p.join(temp.path, 'lib', 'src', 'generated', 'tokens', 'nissan.dart'),
    );
    nissan.writeAsStringSync('${nissan.readAsStringSync()}\n');
    expect(await runCli(['--check'], root: temp, log: logs.add), 1);
    expect(logs.join('\n'), contains('nissan.dart differs'));

    expect(await runCli([], root: temp, log: logs.add), 0);
    expect(await runCli(['--check'], root: temp, log: logs.add), 0);
  });

  test('removes stale generated files in both layers', () async {
    final temp = createTempProject();
    addTearDown(() => temp.deleteSync(recursive: true));
    final staleToken = File(
      p.join(temp.path, 'lib', 'src', 'generated', 'tokens', 'stale.dart'),
    )..createSync(recursive: true);
    final staleTheme = File(
      p.join(temp.path, 'lib', 'src', 'generated', 'theme', 'stale.dart'),
    )..createSync(recursive: true);
    expect(staleToken.existsSync(), isTrue);
    expect(staleTheme.existsSync(), isTrue);

    expect(await runCli([], root: temp, log: (_) {}), 0);
    expect(staleToken.existsSync(), isFalse);
    expect(staleTheme.existsSync(), isFalse);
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
    expect(contents, contains('"generatedFiles"'));
    expect(contents, contains('"tokens"'));
    expect(contents, contains('"theme"'));
  });

  test('honors custom token, theme, and report paths', () async {
    final temp = createTempProject();
    addTearDown(() => temp.deleteSync(recursive: true));
    final logs = <String>[];

    final exit = await runCli(
      [
        '--token-output',
        'generated/tokens',
        '--theme-output',
        'generated/theme',
        '--report',
        'reports/tokens.json',
      ],
      root: temp,
      log: logs.add,
    );
    expect(exit, 0);
    expect(
      File(
        p.join(temp.path, 'generated', 'tokens', 'nissan.dart'),
      ).existsSync(),
      isTrue,
    );
    expect(
      File(
        p.join(temp.path, 'generated', 'theme', 'theme_extension.dart'),
      ).existsSync(),
      isTrue,
    );
    expect(
      File(p.join(temp.path, 'reports', 'tokens.json')).existsSync(),
      isTrue,
    );
    expect(logs.join('\n'), contains('warning:'));
    expect(logs.join('\n'), contains('reports/tokens.json'));
  });

  test('supports a shared output directory', () async {
    final temp = createTempProject();
    addTearDown(() => temp.deleteSync(recursive: true));

    expect(
      await runCli(
        ['--token-output', 'generated', '--theme-output', 'generated'],
        root: temp,
        log: (_) {},
      ),
      0,
    );

    final output = Directory(p.join(temp.path, 'generated'));
    expect(File(p.join(output.path, 'nissan.dart')).existsSync(), isTrue);
    expect(
      File(p.join(output.path, 'theme_extension.dart')).existsSync(),
      isTrue,
    );
    final extensionSource = File(
      p.join(output.path, 'theme_extension.dart'),
    ).readAsStringSync();
    expect(extensionSource, contains("import 'types.dart';"));
    expect(
      await runCli(
        [
          '--token-output',
          'generated',
          '--theme-output',
          'generated',
          '--check',
        ],
        root: temp,
        log: (_) {},
      ),
      0,
    );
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
