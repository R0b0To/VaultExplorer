// ContainerSplitterSheet was a plain StatefulWidget holding both the
// split-mode and join-mode form state directly as State fields. No family
// key needed -- only one instance of this modal sheet is ever open at a
// time, same shape as QuickPasswordGeneratorSheet/StorageAnalyzerScreen.
//
// The two TextEditingControllers (`_customSizeCtrl`, `_outputNameCtrl`)
// stay local in the widget -- genuinely ephemeral text input. The output
// name field does get programmatically seeded after a pick, so
// [pickFirstPart] returns the derived name directly for the widget to
// apply, rather than routing it through state + ref.listen (simpler for a
// single button-driven action, same shape as LockGateScreen's
// `checkPassword()` returning a value the widget acts on immediately).
//
// `SplitJoinMode` moved here (was a private top-level enum in the screen
// file) since both the controller's state and the widget's UI need it --
// Dart's `_`-privacy doesn't cross files, same reason VaultInfoLoadState
// lives in its controller file instead of the screen.
import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart' show logSwallowed;
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/features/tools/models/tool_models.dart';
import 'package:vaultexplorer/features/tools/services/container_tool_service.dart';
import 'package:vaultexplorer/features/tools/services/tool_default_folder_service.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

part 'container_splitter_controller.g.dart';

enum SplitJoinMode { split, join }

class ContainerSplitterState {
  final SplitJoinMode mode;
  final bool busy;
  final String? error;
  final int? progressDone;
  final int? progressTotal;

  final String? sourceUri;
  final String? sourceName;
  final String? destPath;
  final String? destName;
  final String? destTreeUri;
  final ChunkSizePreset preset;

  final String? firstPartUri;
  final String? firstPartName;
  final String? joinDestPath;
  final String? joinDestName;
  final String? joinDestTreeUri;

  /// The folder saved as the default for the split output / the joined
  /// container, usable or not (see [ToolDefaultFolder]).
  final ToolDefaultFolder? splitDefaultFolder;
  final ToolDefaultFolder? joinDefaultFolder;

  /// A saved default whose folder can no longer be written to.
  final bool splitDefaultUnavailable;
  final bool joinDefaultUnavailable;

  /// The chosen output folder of the mode is that mode's saved default.
  bool get splitDestinationIsDefault =>
      (destPath != null || destTreeUri != null) &&
      (splitDefaultFolder?.matches(path: destPath, treeUri: destTreeUri) ?? false);
  bool get joinDestinationIsDefault =>
      (joinDestPath != null || joinDestTreeUri != null) &&
      (joinDefaultFolder?.matches(path: joinDestPath, treeUri: joinDestTreeUri) ?? false);

  const ContainerSplitterState({
    this.mode = SplitJoinMode.split,
    this.busy = false,
    this.error,
    this.progressDone,
    this.progressTotal,
    this.sourceUri,
    this.sourceName,
    this.destPath,
    this.destName,
    this.destTreeUri,
    this.preset = ChunkSizePreset.cloud8mb,
    this.firstPartUri,
    this.firstPartName,
    this.joinDestPath,
    this.joinDestName,
    this.joinDestTreeUri,
    this.splitDefaultFolder,
    this.joinDefaultFolder,
    this.splitDefaultUnavailable = false,
    this.joinDefaultUnavailable = false,
  });

  ContainerSplitterState _copy({
    SplitJoinMode? mode,
    bool? busy,
    String? error,
    bool clearError = false,
    int? progressDone,
    int? progressTotal,
    bool resetProgress = false,
    String? sourceUri,
    String? sourceName,
    String? destPath,
    String? destName,
    String? destTreeUri,
    bool setSplitDestination = false,
    ChunkSizePreset? preset,
    String? firstPartUri,
    String? firstPartName,
    String? joinDestPath,
    String? joinDestName,
    String? joinDestTreeUri,
    bool setJoinDestination = false,
    ToolDefaultFolder? splitDefaultFolder,
    bool setSplitDefaultFolder = false,
    ToolDefaultFolder? joinDefaultFolder,
    bool setJoinDefaultFolder = false,
    bool? splitDefaultUnavailable,
    bool? joinDefaultUnavailable,
  }) => ContainerSplitterState(
    mode: mode ?? this.mode,
    busy: busy ?? this.busy,
    error: clearError ? null : (error ?? this.error),
    progressDone: resetProgress ? progressDone : (progressDone ?? this.progressDone),
    progressTotal: resetProgress ? progressTotal : (progressTotal ?? this.progressTotal),
    sourceUri: sourceUri ?? this.sourceUri,
    sourceName: sourceName ?? this.sourceName,
    destPath: setSplitDestination ? destPath : (destPath ?? this.destPath),
    destName: setSplitDestination ? destName : (destName ?? this.destName),
    destTreeUri: setSplitDestination ? destTreeUri : (destTreeUri ?? this.destTreeUri),
    preset: preset ?? this.preset,
    firstPartUri: firstPartUri ?? this.firstPartUri,
    firstPartName: firstPartName ?? this.firstPartName,
    joinDestPath: setJoinDestination ? joinDestPath : (joinDestPath ?? this.joinDestPath),
    joinDestName: setJoinDestination ? joinDestName : (joinDestName ?? this.joinDestName),
    joinDestTreeUri: setJoinDestination ? joinDestTreeUri : (joinDestTreeUri ?? this.joinDestTreeUri),
    splitDefaultFolder: setSplitDefaultFolder ? splitDefaultFolder : (splitDefaultFolder ?? this.splitDefaultFolder),
    joinDefaultFolder: setJoinDefaultFolder ? joinDefaultFolder : (joinDefaultFolder ?? this.joinDefaultFolder),
    splitDefaultUnavailable: splitDefaultUnavailable ?? this.splitDefaultUnavailable,
    joinDefaultUnavailable: joinDefaultUnavailable ?? this.joinDefaultUnavailable,
  );
}

@riverpod
class ContainerSplitter extends _$ContainerSplitter {
  @override
  ContainerSplitterState build() {
    // The saved default folders are read right after build and pre-select
    // the output folder of each mode.
    unawaited(Future<void>.microtask(_loadDefaultFolders));
    return const ContainerSplitterState();
  }

  static ToolFolderScope _scopeOf(SplitJoinMode mode) =>
      mode == SplitJoinMode.split
          ? ToolFolderScope.splitOutput
          : ToolFolderScope.joinOutput;

  Future<void> _loadDefaultFolders() async {
    try {
      for (final mode in SplitJoinMode.values) {
        if (!ref.mounted) return;
        final service = ref.read(toolDefaultFolderServiceProvider);
        final saved = await service.read(_scopeOf(mode));
        if (saved == null || !ref.mounted) continue;
        final usable = await service.isUsable(saved);
        if (!ref.mounted) return;
        if (mode == SplitJoinMode.split) {
          final preselect = usable && state.destPath == null && state.destTreeUri == null;
          state = state._copy(
            splitDefaultFolder: saved,
            setSplitDefaultFolder: true,
            splitDefaultUnavailable: !usable,
            // Never replaces a folder that is already chosen.
            destPath: preselect ? saved.path : null,
            destName: preselect ? saved.displayName : null,
            destTreeUri: preselect ? saved.treeUri : null,
          );
        } else {
          final preselect =
              usable && state.joinDestPath == null && state.joinDestTreeUri == null;
          state = state._copy(
            joinDefaultFolder: saved,
            setJoinDefaultFolder: true,
            joinDefaultUnavailable: !usable,
            joinDestPath: preselect ? saved.path : null,
            joinDestName: preselect ? saved.displayName : null,
            joinDestTreeUri: preselect ? saved.treeUri : null,
          );
        }
      }
    } catch (e) {
      logSwallowed('ContainerSplitter._loadDefaultFolders', e);
    }
  }

  /// Saves the output folder chosen for [mode] as its default, or forgets the
  /// saved one. The chosen folder stays as it is either way.
  Future<void> setDefaultFolderEnabled(SplitJoinMode mode, bool enabled) async {
    final service = ref.read(toolDefaultFolderServiceProvider);
    final scope = _scopeOf(mode);
    final isSplit = mode == SplitJoinMode.split;
    if (enabled) {
      final path = isSplit ? state.destPath : state.joinDestPath;
      final tree = isSplit ? state.destTreeUri : state.joinDestTreeUri;
      final name = isSplit ? state.destName : state.joinDestName;
      if (path == null && tree == null) return;
      final folder = ToolDefaultFolder(
        path: path,
        treeUri: tree,
        displayName: name ?? '',
      );
      if (!await service.save(scope, folder) || !ref.mounted) return;
      state = isSplit
          ? state._copy(
              splitDefaultFolder: folder,
              setSplitDefaultFolder: true,
              splitDefaultUnavailable: false,
            )
          : state._copy(
              joinDefaultFolder: folder,
              setJoinDefaultFolder: true,
              joinDefaultUnavailable: false,
            );
    } else {
      await service.clear(scope);
      if (!ref.mounted) return;
      state = isSplit
          ? state._copy(
              splitDefaultFolder: null,
              setSplitDefaultFolder: true,
              splitDefaultUnavailable: false,
            )
          : state._copy(
              joinDefaultFolder: null,
              setJoinDefaultFolder: true,
              joinDefaultUnavailable: false,
            );
    }
  }

  /// Goes back to the saved default after a different folder was chosen.
  void useDefaultFolder(SplitJoinMode mode) {
    if (mode == SplitJoinMode.split) {
      final saved = state.splitDefaultFolder;
      if (saved == null || state.splitDefaultUnavailable) return;
      state = state._copy(
        setSplitDestination: true,
        destPath: saved.path,
        destName: saved.displayName,
        destTreeUri: saved.treeUri,
        clearError: true,
      );
    } else {
      final saved = state.joinDefaultFolder;
      if (saved == null || state.joinDefaultUnavailable) return;
      state = state._copy(
        setJoinDestination: true,
        joinDestPath: saved.path,
        joinDestName: saved.displayName,
        joinDestTreeUri: saved.treeUri,
        clearError: true,
      );
    }
  }

  void setMode(SplitJoinMode mode) =>
      state = state._copy(mode: mode, clearError: true);

  void setPreset(ChunkSizePreset preset) =>
      state = state._copy(preset: preset);

  Future<void> pickSplitSource() async {
    final picked = await ref.read(vaultLifecycleApiProvider).pickContainer();
    if (picked == null || !ref.mounted) return;
    state = state._copy(
      sourceUri: picked.uri,
      sourceName: picked.displayName,
      clearError: true,
    );
  }

  Future<void> pickSplitDestination() async {
    final picked = await ref.read(vaultLifecycleApiProvider).pickExtractFolder();
    if (picked == null || !ref.mounted) return;
    state = state._copy(
      setSplitDestination: true,
      destPath: picked.path,
      destName: picked.displayName,
      destTreeUri: picked.treeUri,
      clearError: true,
    );
  }

  /// Returns the auto-derived output name (part-suffix stripped) so the
  /// widget can seed its `_outputNameCtrl`, or null if cancelled.
  Future<String?> pickFirstPart() async {
    final picked = await ref.read(vaultLifecycleApiProvider).pickContainer();
    if (picked == null || !ref.mounted) return null;
    state = state._copy(
      firstPartUri: picked.uri,
      firstPartName: picked.displayName,
      clearError: true,
    );
    return _stripPartSuffix(picked.displayName);
  }

  Future<void> pickJoinDestination() async {
    final picked = await ref.read(vaultLifecycleApiProvider).pickExtractFolder();
    if (picked == null || !ref.mounted) return;
    state = state._copy(
      setJoinDestination: true,
      joinDestPath: picked.path,
      joinDestName: picked.displayName,
      joinDestTreeUri: picked.treeUri,
      clearError: true,
    );
  }

  static String _stripPartSuffix(String name) {
    final dotMatch = RegExp(r'\.(\d{3}|part\d+)$', caseSensitive: false);
    return name.replaceFirst(dotMatch, '');
  }

  static int? _resolvedChunkSizeBytes(ChunkSizePreset preset, String customSizeText) {
    if (preset != ChunkSizePreset.custom) {
      return preset.megabytes! * 1000 * 1000;
    }
    final mb = int.tryParse(customSizeText.trim());
    if (mb == null || mb <= 0) return null;
    return mb * 1000 * 1000;
  }

  /// Returns true on success (widget pops the sheet and shows a success
  /// snackbar); false on validation failure or error (message is left in
  /// [ContainerSplitterState.error] for the inline banner).
  Future<bool> runSplit({
    required String customSizeText,
    required AppLocalizations l10n,
  }) async {
    final source = state.sourceUri;
    final treeUri = state.destTreeUri;
    final dest = state.destPath ?? treeUri;
    final chunkBytes = _resolvedChunkSizeBytes(state.preset, customSizeText);

    if (source == null) {
      state = state._copy(error: l10n.noFileSelectedLabel);
      return false;
    }
    if (dest == null) {
      state = state._copy(error: l10n.noFolderSelectedLabel);
      return false;
    }
    if (chunkBytes == null) {
      state = state._copy(error: l10n.splitChunkSizeCustomLabel);
      return false;
    }

    state = state._copy(
      busy: true,
      clearError: true,
      resetProgress: true,
      progressDone: 0,
      progressTotal: null,
    );

    try {
      await ref.read(containerToolServiceProvider).splitContainer(
        sourceUri: source,
        destinationPath: dest,
        destinationTreeUri: treeUri,
        chunkSizeBytes: chunkBytes,
        onProgress: (done, total) {
          if (!ref.mounted) return;
          state = state._copy(progressDone: done, progressTotal: total);
        },
      );
      if (!ref.mounted) return false;
      state = state._copy(busy: false);
      return true;
    } on UnimplementedError {
      if (ref.mounted) {
        state = state._copy(busy: false, error: l10n.toolNotImplementedYetMessage);
      }
      return false;
    } catch (e) {
      if (ref.mounted) {
        state = state._copy(busy: false, error: '$e');
      }
      return false;
    }
  }

  /// Same contract as [runSplit].
  Future<bool> runJoin({
    required String outputNameText,
    required AppLocalizations l10n,
  }) async {
    final firstPart = state.firstPartUri;
    final treeUri = state.joinDestTreeUri;
    final destFolder = state.joinDestPath ?? treeUri;
    final outputName = outputNameText.trim();

    if (firstPart == null) {
      state = state._copy(error: l10n.noFileSelectedLabel);
      return false;
    }
    if (destFolder == null) {
      state = state._copy(error: l10n.noFolderSelectedLabel);
      return false;
    }
    if (outputName.isEmpty) {
      state = state._copy(error: l10n.joinOutputFileNameLabel);
      return false;
    }

    state = state._copy(
      busy: true,
      clearError: true,
      resetProgress: true,
      progressDone: 0,
      progressTotal: null,
    );

    try {
      await ref.read(containerToolServiceProvider).joinContainer(
        firstPartUri: firstPart,
        destinationPath: '$destFolder/$outputName',
        destinationTreeUri: treeUri,
        onProgress: (done, total) {
          if (!ref.mounted) return;
          state = state._copy(progressDone: done, progressTotal: total);
        },
      );
      if (!ref.mounted) return false;
      state = state._copy(busy: false);
      return true;
    } on UnimplementedError {
      if (ref.mounted) {
        state = state._copy(busy: false, error: l10n.toolNotImplementedYetMessage);
      }
      return false;
    } catch (e) {
      if (ref.mounted) {
        state = state._copy(busy: false, error: '$e');
      }
      return false;
    }
  }
}
