/// Creates a throwaway vault for scripts/test_cli_e2e.py:
///
///     make_test_vault <path> <fat|exfat|ntfs|ext4|gocryptfs|cryptomator|cryfs> <password>
///
/// Containers are small VeraCrypt files with PIM 1, which unlocks fast. Not for real data.
library;

import 'dart:convert';
import 'dart:io';

import 'package:ve_cli/src/paths.dart';
import 'package:ve_engine/ve_native.dart';

void main(List<String> args) {
  if (args.length != 3) {
    stderr.writeln('usage: make_test_vault <path> <filesystem or folder format> <password>');
    exit(2);
  }
  final [path, kind, password] = args;
  final ve = VeNative.open();
  const folderFormats = {'gocryptfs': veFvGocryptfs, 'cryptomator': veFvCryptomator, 'cryfs': veFvCryfs};
  final int rc;
  String? message;
  if (folderFormats[kind] case final format?) {
    Directory(path).createSync(recursive: true);
    Directory(folderVaultStateDir()).createSync(recursive: true);
    final result = ve.fvCreate(
      format: format,
      root: path,
      password: utf8.encode(password),
      localStateDir: folderVaultStateDir(),
      tempDir: Directory.systemTemp.path,
    );
    rc = result.rc;
    message = result.message;
  } else {
    rc = ve.createContainer(
      path: path,
      password: utf8.encode(password),
      pim: 1,
      sizeBytes: 24 << 20,
      fileSystem: kind,
      quickFormat: true,
    );
  }
  if (rc != veOk) stderr.writeln('creation failed: $rc ${message ?? ''}');
  exit(rc == veOk ? 0 : 1);
}
