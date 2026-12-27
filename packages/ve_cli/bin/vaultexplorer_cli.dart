import 'dart:io';

import 'package:ve_cli/src/cli.dart';

Future<void> main(List<String> args) async {
  final status = await runCli(args);
  try {
    await stdout.flush();
    await stderr.flush();
  } on Object {
    // A closed pipe.
  }
  // Signal watchers would otherwise keep the process alive.
  exit(status);
}
