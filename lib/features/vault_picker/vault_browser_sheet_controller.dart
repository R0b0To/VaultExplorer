import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/utils/raw_entry.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';

part 'vault_browser_sheet_controller.g.dart';

@immutable
class VaultBrowserParams {
  final List<MountedContainer> mountedContainers;
  final MountedContainer initialContainer;
  final String initialPath;

  const VaultBrowserParams({
    required this.mountedContainers,
    required this.initialContainer,
    this.initialPath = '',
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VaultBrowserParams &&
          listEquals(other.mountedContainers, mountedContainers) &&
          other.initialContainer == initialContainer &&
          other.initialPath == initialPath;

  @override
  int get hashCode => Object.hash(
        Object.hashAll(mountedContainers),
        initialContainer,
        initialPath,
      );
}

class VaultBrowserState {
  final MountedContainer selectedContainer;
  final List<String> pathStack;
  final List<RawEntry> rawEntries;
  final bool loading;

  String get currentPath => pathStack.isEmpty ? '' : pathStack.last;

  const VaultBrowserState({
    required this.selectedContainer,
    this.pathStack = const [''],
    this.rawEntries = const [],
    this.loading = false,
  });

  VaultBrowserState _copy({
    MountedContainer? selectedContainer,
    List<String>? pathStack,
    List<RawEntry>? rawEntries,
    bool? loading,
  }) => VaultBrowserState(
    selectedContainer: selectedContainer ?? this.selectedContainer,
    pathStack: pathStack ?? this.pathStack,
    rawEntries: rawEntries ?? this.rawEntries,
    loading: loading ?? this.loading,
  );
}

/// Expands a relative [initialPath] (such as `'Docs/Work'`) into the full
/// breadcrumb stack starting at the container root (`['', 'Docs', 'Docs/Work']`).
List<String> buildInitialPathStack(String initialPath) {
  final parts = initialPath
      .split('/')
      .where((segment) => segment.isNotEmpty)
      .toList();
  final stack = <String>[''];
  var current = '';
  for (final part in parts) {
    current = current.isEmpty ? part : '$current/$part';
    stack.add(current);
  }
  return stack;
}

@riverpod
class VaultBrowserController extends _$VaultBrowserController {
  final Map<String, List<RawEntry>> _cache = {};

  @override
  VaultBrowserState build(VaultBrowserParams params) {
    final pathStack = buildInitialPathStack(params.initialPath);
    final initialPath = pathStack.last;
    final state = VaultBrowserState(
      selectedContainer: params.initialContainer,
      pathStack: pathStack,
      loading: true,
    );
    Future.microtask(() => loadDirectory(initialPath));
    return state;
  }

  Future<void> loadDirectory(String path, {bool refresh = false}) async {
    if (!refresh && _cache.containsKey(path)) {
      state = state._copy(rawEntries: _cache[path]!, loading: false);
      return;
    }
    state = state._copy(loading: true);
    final container = state.selectedContainer;
    // A slow listing can finish after the person has moved on. Showing it
    // then would pair its names with the wrong folder's path.
    bool sameVault() => ref.mounted && state.selectedContainer == container;
    try {
      final rawList = await ref
          .read(vaultFileIoApiProvider)
          .listDirectory(container, path, refresh: refresh);
      final entries = RawEntry.parseAll(rawList ?? []);
      if (!sameVault()) return;
      _cache[path] = entries;
      if (state.currentPath != path) return;
      state = state._copy(rawEntries: entries, loading: false);
    } catch (_) {
      if (sameVault() && state.currentPath == path) {
        state = state._copy(rawEntries: const [], loading: false);
      }
    }
  }

  void switchVault(MountedContainer container) {
    if (container == state.selectedContainer) return;
    _cache.clear();
    state = state._copy(
      selectedContainer: container,
      pathStack: const [''],
      rawEntries: const [],
      loading: true,
    );
    loadDirectory('');
  }

  void navigateToFolder(String folderName) {
    final newPath = state.currentPath.isEmpty
        ? folderName
        : '${state.currentPath}/$folderName';
    final newStack = List<String>.from(state.pathStack)..add(newPath);
    state = state._copy(pathStack: newStack, loading: true);
    loadDirectory(newPath);
  }

  void navigateUp() {
    if (state.pathStack.length > 1) {
      final newStack = List<String>.from(state.pathStack)..removeLast();
      state = state._copy(pathStack: newStack, loading: true);
      loadDirectory(newStack.last);
    }
  }

  void jumpTo(int index) {
    if (index >= state.pathStack.length - 1) return;
    final newStack = state.pathStack.sublist(0, index + 1);
    state = state._copy(pathStack: newStack, loading: true);
    loadDirectory(newStack.last);
  }
}