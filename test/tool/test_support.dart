import 'dart:io';

import 'package:path/path.dart' as p;

String get repoRoot => Directory.current.path;

String get repoTokensDir => p.join(repoRoot, 'tokens');

/// Copies the repository token export into a throwaway project root.
Directory createTempProject() {
  final temp = Directory.systemTemp.createTempSync('figma_code_test_');
  _copyDirectory(
    Directory(repoTokensDir),
    Directory(p.join(temp.path, 'tokens')),
  );
  File(
    p.join(repoRoot, 'pubspec.yaml'),
  ).copySync(p.join(temp.path, 'pubspec.yaml'));
  return temp;
}

void _copyDirectory(Directory source, Directory target) {
  target.createSync(recursive: true);
  for (final entity in source.listSync(recursive: true)) {
    final relative = p.relative(entity.path, from: source.path);
    final destination = p.join(target.path, relative);
    if (entity is Directory) {
      Directory(destination).createSync(recursive: true);
    } else if (entity is File) {
      File(destination)
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(entity.readAsBytesSync());
    }
  }
}
