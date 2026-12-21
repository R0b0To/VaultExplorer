import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/core/api/vault_lifecycle_api.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';

part 'vault_items_service.g.dart';

/// No internal mutable state -> exposed as a pure keep-alive provider per
/// the migration plan's Phase 3 rule, not a Notifier.
@Riverpod(keepAlive: true)
VaultItemsService vaultItemsService(Ref ref) => VaultItemsService(
  ref.watch(vaultFileIoApiProvider),
  ref.watch(vaultLifecycleApiProvider),
);

/// Reads/writes a single JSON-encoded [VaultItem] inside a mounted
/// container. Was a hand-rolled `._()`/`.instance` singleton; now
/// constructor-injected with the two VaultXxxApi slices it needs.
class VaultItemsService {
  final VaultFileIoApi _fileIo;
  final VaultLifecycleApi _lifecycle;
  const VaultItemsService(this._fileIo, this._lifecycle);

  Future<VaultItem?> loadItem(MountedContainer container, String path) async {
    try {
      final size = await _fileIo.getFileSize(container, path);
      if (size <= 0) return null;

      final bytes = await _fileIo.readFileChunk(container, path, 0, size);
      if (bytes == null || bytes.isEmpty) return null;

      final json = jsonDecode(utf8.decode(bytes));
      return VaultItem.fromJson(json);
    } catch (e) {
      return null;
    }
  }

  /// Saves [item] at [path]; true on success. Use [trySaveItem] when the
  /// caller can show why a save failed.
  Future<bool> saveItem(
    MountedContainer container,
    String path,
    VaultItem item,
  ) async => (await trySaveItem(container, path, item)) == null;

  /// Saves [item] at [path] (write to `<path>.tmp`, commit, replace).
  /// Returns null on success, otherwise which step failed and the engine's
  /// error code if it raised one. The failure never carries the item's
  /// contents or its path, so it is safe to log and to show.
  Future<VaultItemSaveFailure?> trySaveItem(
    MountedContainer container,
    String path,
    VaultItem item,
  ) async {
    var step = VaultItemSaveStep.write;
    VaultItemSaveFailure fail([Object? error]) {
      final failure = VaultItemSaveFailure(step, _errorCode(error));
      VeLog.w('VaultItems', 'save failed: ${failure.message}');
      return failure;
    }

    try {
      final jsonStr = jsonEncode(item.toJson());
      final bytes = Uint8List.fromList(utf8.encode(jsonStr));

      final tmpPath = '$path.tmp';
      // Clears a leftover from an interrupted save; "nothing to delete" is the normal answer.
      await _fileIo.deleteFile(container, tmpPath);

      if (!await _fileIo.writeFileChunk(container, tmpPath, 0, bytes)) return fail();
      step = VaultItemSaveStep.commit;
      if (!await _lifecycle.finishWrite(container, tmpPath)) return fail();

      step = VaultItemSaveStep.replace;
      final replacedExisting = await _fileIo.deleteFile(container, path);
      if (!await _fileIo.renameFile(container, tmpPath, path)) {
        // For a new item the temporary file is only clutter (and, in a
        // folder that is full, it holds on to the room the next save needs),
        // so it goes. When an existing item was just removed it is the only
        // copy of the data left, and stays for recovery.
        if (!replacedExisting) await _fileIo.deleteFile(container, tmpPath);
        return fail();
      }
      return null;
    } catch (e) {
      return fail(e);
    }
  }

  /// The engine's error code for a thrown [error] (e.g. `READ_ONLY`,
  /// `NOT_MOUNTED`), else the exception's type. Never its message, which
  /// for some errors can echo a path.
  static String? _errorCode(Object? error) => switch (error) {
    null => null,
    PlatformException(:final code) => code,
    _ => error.runtimeType.toString(),
  };
}

/// The step of [VaultItemsService.trySaveItem] that failed.
enum VaultItemSaveStep { write, commit, replace }

/// Why an item could not be saved: the step, and the engine's error code
/// when it raised one. Holds nothing from the item itself.
class VaultItemSaveFailure {
  final VaultItemSaveStep step;
  final String? code;
  const VaultItemSaveFailure(this.step, this.code);

  /// Short English reason, in the style of the import screen's other
  /// (not yet localised) per-item messages.
  String get message {
    final what = switch (step) {
      VaultItemSaveStep.write => 'the vault refused the write',
      VaultItemSaveStep.commit => 'the write could not be committed',
      VaultItemSaveStep.replace => 'the saved file could not be moved into place',
    };
    return switch (code) {
      null => what,
      'READ_ONLY' => '$what: the vault is open read-only',
      'NOT_MOUNTED' || 'NOT_UNLOCKED' => '$what: the vault is no longer unlocked',
      final c => '$what ($c)',
    };
  }
}
