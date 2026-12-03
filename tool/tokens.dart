import 'dart:io';

import 'tokens/cli.dart';

Future<void> main(List<String> arguments) async {
  exitCode = await runCli(arguments);
}
