/// Shared secret-input helpers for CLI commands: never accepts passwords on argv; supports interactive
/// no-echo prompt (with Ctrl-C echo recovery), stdin, environment variable, file, or explicit empty.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'protocol.dart';

Future<Uint8List> readPassword({
  required String label,
  String? envName,
  String? filePath,
  bool fromStdin = false,
  bool none = false,
  bool confirm = false,
}) async {
  if ([envName != null, filePath != null, fromStdin, none].where((b) => b).length > 1) {
    throw ApiError(ResultCode.invalidArgs, 'Choose only one way to provide the password for $label');
  }
  if (none) return Uint8List(0);
  if (envName != null) {
    final value = Platform.environment[envName];
    if (value == null) throw ApiError(ResultCode.invalidArgs, 'Environment variable $envName is not set');
    return utf8.encode(value);
  }
  if (filePath != null) return readFirstLine(File(filePath).openRead());
  if (fromStdin) return readFirstLine(stdin);

  if (!stdin.hasTerminal) {
    throw ApiError(
      ResultCode.invalidArgs,
      'No terminal to ask on for $label: use the --*-stdin, --*-env or --*-file option',
    );
  }
  final first = await promptSecret('$label: ');
  if (!confirm) return first;
  final second = await promptSecret('Confirm $label: ');
  if (!_bytesEqual(first, second)) {
    wipeBytes(first);
    wipeBytes(second);
    throw ApiError(ResultCode.invalidArgs, 'Passwords do not match');
  }
  wipeBytes(second);
  return first;
}

Future<Uint8List> promptSecret(String prompt) async {
  stderr.write(prompt);
  stdin.echoMode = false;
  // Ctrl-C at the prompt must not leave the terminal mute.
  final interrupt = ProcessSignal.sigint.watch().listen((_) {
    stdin.echoMode = true;
    stderr.writeln();
    exit(130);
  });
  try {
    return await readFirstLine(stdin);
  } finally {
    stdin.echoMode = true;
    stderr.writeln();
    await interrupt.cancel();
  }
}

Future<Uint8List> readFirstLine(Stream<List<int>> input) async {
  final collected = BytesBuilder();
  await for (final chunk in input) {
    final newline = chunk.indexOf(10);
    if (newline < 0) {
      collected.add(chunk);
      if (collected.length > 1 << 16) throw ApiError(ResultCode.invalidArgs, 'The password is too long');
      continue;
    }
    collected.add(chunk.sublist(0, newline));
    break;
  }
  final line = collected.takeBytes();
  return line.isNotEmpty && line.last == 13 ? line.sublist(0, line.length - 1) : line;
}

void wipeBytes(Uint8List bytes) => bytes.fillRange(0, bytes.length, 0);

bool _bytesEqual(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}
