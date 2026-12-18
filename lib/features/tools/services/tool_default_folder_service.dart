import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vaultexplorer/core/api/channel_methods.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/utils/ve_log.dart';
import 'package:vaultexplorer/data/services/app_secure_storage.dart';

/// A folder as the system folder picker returns it.
typedef ToolFolderPick = ({String? path, String displayName, String? treeUri});

/// The tool outputs that can remember a default destination folder.
///
/// Each one keeps its own default: the folder a person wants encrypted files
/// in is rarely the one they want header backups or split parts in. Split and
/// Join are separate entries for the same reason (parts vs. a joined
/// container).
enum ToolFolderScope {
  singleFileCrypto('single_file_crypto'),
  splitOutput('split_output'),
  joinOutput('join_output'),
  hashManifestExport('hash_manifest_export'),
  keyfileExport('keyfile_export'),
  headerBackupExport('header_backup_export'),
  passwordExport('password_export');

  /// Stable id used in the storage key. Never rename one: it would orphan the
  /// folder people already saved.
  final String id;
  const ToolFolderScope(this.id);
}

/// A device folder a tool should offer as its destination.
///
/// This is exactly what the system folder picker hands back: a raw [path]
/// (always on desktop, best effort on Android), an Android SAF [treeUri] whose
/// persistable permission was taken when the folder was picked, and the name
/// to show. A folder inside a vault is deliberately not covered: a vault is
/// only reachable while it is unlocked, so it cannot be a standing default.
@immutable
class ToolDefaultFolder {
  final String? path;
  final String? treeUri;
  final String displayName;

  const ToolDefaultFolder({
    required this.path,
    required this.treeUri,
    required this.displayName,
  });

  /// What to open or write to: the SAF tree when there is one (it works
  /// without "All files access"), else the raw path.
  String? get location {
    final tree = treeUri;
    if (tree != null && tree.isNotEmpty) return tree;
    final raw = path;
    return (raw != null && raw.isNotEmpty) ? raw : null;
  }

  /// True when [path] / [treeUri] (as returned by the folder picker) point at
  /// this same folder.
  bool matches({String? path, String? treeUri}) {
    final mine = location;
    if (mine == null) return false;
    final theirs = (treeUri != null && treeUri.isNotEmpty) ? treeUri : path;
    return theirs != null && theirs == mine;
  }

  Map<String, dynamic> toJson() => {
    if (path != null) 'path': path,
    if (treeUri != null) 'treeUri': treeUri,
    'displayName': displayName,
  };

  static ToolDefaultFolder? tryParse(String? source) {
    if (source == null || source.isEmpty) return null;
    try {
      final json = jsonDecode(source);
      if (json is! Map) return null;
      final path = json['path'];
      final tree = json['treeUri'];
      final name = json['displayName'];
      final folder = ToolDefaultFolder(
        path: path is String && path.isNotEmpty ? path : null,
        treeUri: tree is String && tree.isNotEmpty ? tree : null,
        displayName: name is String ? name : '',
      );
      return folder.location == null ? null : folder;
    } catch (e) {
      // Never log the value: it carries a folder URI.
      VeLog.w('ToolDefaultFolder', 'unreadable stored folder (${e.runtimeType})');
      return null;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is ToolDefaultFolder &&
      other.path == path &&
      other.treeUri == treeUri &&
      other.displayName == displayName;

  @override
  int get hashCode => Object.hash(path, treeUri, displayName);
}

/// Saves the default folder of each tool in the app's secure storage.
///
/// A SAF tree URI (and the permission behind it) belongs to this device, so,
/// like the sync target bindings, these are never part of a settings export.
class ToolDefaultFolderStore {
  final AppSecureStorage _storage;
  const ToolDefaultFolderStore(this._storage);

  static String _key(ToolFolderScope scope) =>
      'vexp_tool_default_folder:${scope.id}';

  Future<ToolDefaultFolder?> read(ToolFolderScope scope) async {
    try {
      return ToolDefaultFolder.tryParse(
        await _storage.read(key: _key(scope)),
      );
    } catch (e) {
      VeLog.w('ToolDefaultFolder', 'read failed for ${scope.id}', e);
      return null;
    }
  }

  Future<void> write(ToolFolderScope scope, ToolDefaultFolder folder) =>
      _storage.write(key: _key(scope), value: jsonEncode(folder.toJson()));

  Future<void> clear(ToolFolderScope scope) =>
      _storage.delete(key: _key(scope));
}

/// What a tool needs to offer, check, save and forget its default folder.
class ToolDefaultFolderService {
  final ToolDefaultFolderStore _store;
  final MethodChannel _channel;

  const ToolDefaultFolderService(this._store, this._channel);

  /// The folder saved for [scope], whether or not it can still be used.
  Future<ToolDefaultFolder?> read(ToolFolderScope scope) => _store.read(scope);

  /// Saves [folder] as the default of [scope]. False when it could not be
  /// stored; the caller then leaves its state as it was.
  Future<bool> save(ToolFolderScope scope, ToolDefaultFolder folder) async {
    try {
      await _store.write(scope, folder);
      return true;
    } catch (e) {
      VeLog.w('ToolDefaultFolder', 'save failed for ${scope.id}', e);
      return false;
    }
  }

  Future<void> clear(ToolFolderScope scope) async {
    try {
      await _store.clear(scope);
    } catch (e) {
      VeLog.w('ToolDefaultFolder', 'clear failed for ${scope.id}', e);
    }
  }

  /// True when [folder] can be written to right now.
  ///
  /// A saved folder can stop working: the permission was revoked in system
  /// settings, the folder was deleted, or it lives on an SD card or USB drive
  /// that is not attached. A SAF folder is probed natively (the same probe
  /// the external storage locations use); a raw path must still be a
  /// directory.
  Future<bool> isUsable(ToolDefaultFolder folder) async {
    final location = folder.location;
    if (location == null) return false;
    try {
      if (location.startsWith('content://')) {
        final ok = await _channel.invokeMethod<bool>(
          ChannelMethods.safCheckTreeAccess,
          {'treeUri': location},
        );
        return ok ?? false;
      }
      return Directory(location).existsSync();
    } catch (e) {
      VeLog.w('ToolDefaultFolder', 'usability probe failed (${e.runtimeType})');
      return false;
    }
  }
}

final toolDefaultFolderStoreProvider = Provider<ToolDefaultFolderStore>(
  (ref) => ToolDefaultFolderStore(ref.watch(appSecureStorageProvider)),
);

final toolDefaultFolderServiceProvider = Provider<ToolDefaultFolderService>(
  (ref) => ToolDefaultFolderService(
    ref.watch(toolDefaultFolderStoreProvider),
    ref.watch(vaultEngineChannelProvider),
  ),
);
