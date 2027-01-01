import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/core/api/vault_file_io_api.dart';
import 'package:vaultexplorer/core/api/vault_lifecycle_api.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/services/vault_items_changed_signal.dart';
import 'package:vaultexplorer/core/utils/totp_engine.dart';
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

  /// [sizeHint] is the size a directory listing just reported, which saves
  /// asking for it. A listing can lag behind its file, so if that read does not
  /// parse it is retried with the file's size.
  Future<VaultItem?> loadItem(
    MountedContainer container,
    String path, {
    int sizeHint = 0,
  }) async {
    if (sizeHint > 0) {
      final item = await _read(container, path, sizeHint);
      if (item != null) return item;
    }
    try {
      return await _read(container, path, await _fileIo.getFileSize(container, path));
    } catch (e) {
      return null;
    }
  }

  Future<VaultItem?> _read(MountedContainer container, String path, int size) async {
    try {
      if (size <= 0) return null;

      final bytes = await _fileIo.readFileChunk(container, path, 0, size);
      if (bytes == null || bytes.isEmpty) return null;

      final json = jsonDecode(utf8.decode(bytes));
      return VaultItem.fromJson(json);
    } catch (e) {
      return null;
    }
  }

  /// Moves an HOTP item's counter on by one and writes it back: what "generate
  /// the next code" means for a counter-based item. Re-reads the item first so
  /// a concurrent edit isn't overwritten with the caller's older copy.
  ///
  /// False, changing nothing, if the vault is read-only or the write fails --
  /// the counter must never appear to advance without having been saved, or
  /// the next unlock would show an already-used code.
  Future<bool> advanceHotpCounter(
    MountedContainer container,
    String path,
    VaultItem fallback,
  ) async {
    if (container.readOnly) return false;
    final fresh = await loadItem(container, path) ?? fallback;
    final counter = TotpConfig.fromFields(fresh.fields).counter;
    final fields = Map<String, String>.from(fresh.fields)
      ..['hotp_counter'] = '${counter + 1}';
    final updated = fresh.copyWithFields(fields, fresh.title);
    if (!await saveItem(container, path, updated)) return false;
    VaultItemsChangedSignal.notify(container, paths: [path]);
    return true;
  }

  /// Saves [item] at [path]; true on success. Use [trySaveItem] when the
  /// caller can show why a save failed.
  Future<bool> saveItem(
    MountedContainer container,
    String path,
    VaultItem item,
  ) async => (await trySaveItem(container, path, item)) == null;

  /// A temporary name beside [path] that fits where `<path>.tmp` does not: it
  /// takes one entry of a full FAT12/16 top folder (8.3, lower case), and stays
  /// within the name limit when [path]'s own name is at it.
  static String _shortTmpPath(String path) {
    final folder = path.substring(0, path.lastIndexOf('/') + 1);
    final hash = (path.hashCode & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
    return '${folder}ve$hash.tmp';
  }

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

      var tmpPath = '$path.tmp';
      // Clears a leftover from an interrupted save; "nothing to delete" is the normal answer.
      await _fileIo.deleteFile(container, tmpPath);

      if (!await _fileIo.writeFileChunk(container, tmpPath, 0, bytes)) {
        // Whatever the failed attempt left behind is only clutter.
        await _fileIo.deleteFile(container, tmpPath);
        tmpPath = _shortTmpPath(path);
        await _fileIo.deleteFile(container, tmpPath);
        if (!await _fileIo.writeFileChunk(container, tmpPath, 0, bytes)) {
          await _fileIo.deleteFile(container, tmpPath);
          return fail();
        }
      }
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
