// VaultItemEditScreen keeps its TextEditingControllers (title + one per
// dynamic field), the field schema, and dirty-tracking local -- those are
// genuinely tied to Flutter's widget lifecycle and to each other (fields
// and their controllers are created together in didChangeDependencies()
// using context.l10n, which a Notifier has no access to). What moves out
// here is exactly the domain/async part: the container-locked listener and
// the actual save (uniqueness resolution, rename-on-title-change, item
// persistence).
import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:vaultexplorer/core/providers/vault_engine_providers.dart';
import 'package:vaultexplorer/core/services/vault_items_changed_signal.dart';
import 'package:vaultexplorer/core/utils/raw_entry.dart';
import 'package:vaultexplorer/core/utils/totp_engine.dart';
import 'package:vaultexplorer/core/models/mounted_container.dart';
import 'package:vaultexplorer/data/models/vault_item.dart';
import 'package:vaultexplorer/data/services/file_operation_service.dart';
import 'package:vaultexplorer/data/services/vault_items_service.dart';

part 'vault_item_edit_controller.g.dart';

class VaultItemEditState {
  final bool isContainerLocked;
  final bool saving;

  const VaultItemEditState({
    this.isContainerLocked = false,
    this.saving = false,
  });
}

@riverpod
class VaultItemEdit extends _$VaultItemEdit {
  @override
  VaultItemEditState build(int volId) {
    void onContainerLocked(int lockedVolId) {
      if (lockedVolId == volId) {
        state = VaultItemEditState(isContainerLocked: true, saving: state.saving);
      }
    }

    final engineEvents = ref.read(vaultEngineEventsProvider);
    engineEvents.addContainerLockedListener(onContainerLocked);
    ref.onDispose(
      () => engineEvents.removeContainerLockedListener(onContainerLocked),
    );

    return const VaultItemEditState();
  }

  /// The form doesn't show the app's own keys (passkey, app associations), so
  /// keep them. A null [customFields] means the caller didn't edit those;
  /// otherwise it's the complete list, and a missing one was deleted.
  Map<String, String> _mergeFields(
    VaultItem existing,
    Map<String, String> fieldMap,
    Map<String, String>? customFields,
  ) {
    final merged = {...existing.fields};
    if (customFields != null) {
      for (final field in existing.customFields()) {
        merged.remove(field.key);
      }
    }
    merged
      ..addAll(fieldMap)
      ..addAll(customFields ?? const {});
    // A login's code settings aren't on the form, and describe the old secret.
    final secret = fieldMap['totp_secret'];
    if (existing.type == VaultItemType.password &&
        secret != null &&
        secret != (existing.fields['totp_secret'] ?? '').trim()) {
      kTotpSettingKeys.forEach(merged.remove);
    }
    return merged;
  }

  /// Applies the edits the form keeps apart from its single-value fields.
  static void _applyLoginExtras(
    Map<String, String> fields,
    List<String>? extraWebsites,
    Set<int> removedPasskeys,
  ) {
    if (extraWebsites != null) {
      setWebsites(fields, [fields[kUrlFieldKey] ?? '', ...extraWebsites]);
    }
    removePasskeys(fields, removedPasskeys);
  }

  /// Runs validation-adjacent-but-not-validation logic: resolves a unique
  /// on-disk name, renames on-disk if an existing item's title changed,
  /// and persists the item. Returns the final saved path on success, null
  /// on failure -- the widget (which owns the TextEditingControllers this
  /// needs as plain values) decides what to do with either outcome.
  Future<String?> save({
    required MountedContainer container,
    required VaultItemType type,
    required VaultItem? existing,
    required String? filePath,
    required String currentDirPath,
    required String newTitle,
    required Map<String, String> fieldMap,
    Map<String, String>? customFields,
    Set<String>? hiddenFields,
    List<String>? extraWebsites,
    Set<int> removedPasskeys = const {},
    List<ItemAttachment>? attachments,
  }) async {
    final fileIoApi = ref.read(vaultFileIoApiProvider);
    state = VaultItemEditState(
      isContainerLocked: state.isContainerLocked,
      saving: true,
    );
    try {
      final isNew = existing == null;
      String finalPath = filePath ?? '';
      String? renamedFrom;

      final destDirPath = isNew
          ? currentDirPath
          : (filePath!.contains('/')
                ? filePath.substring(0, filePath.lastIndexOf('/'))
                : '');

      final existingRaw =
          await fileIoApi.listDirectory(container, destDirPath) ?? [];
      final existingNames = existingRaw
          .where((e) => !e.startsWith('System:'))
          .map((e) => RawEntry.parse(e).name.toLowerCase())
          .toSet();

      if (isNew) {
        final desiredName = '$newTitle.${type.name}';
        final uniqueName = FileOperationService.makeUniqueName(
          desiredName,
          existingNames,
        );
        finalPath = destDirPath.isEmpty
            ? uniqueName
            : '$destDirPath/$uniqueName';
      } else if (existing.title != newTitle) {
        final oldPath = filePath!;
        final oldName = oldPath.contains('/')
            ? oldPath.substring(oldPath.lastIndexOf('/') + 1)
            : oldPath;

        final namesExcludingSelf = existingNames.difference({
          oldName.toLowerCase(),
        });

        final desiredName = '$newTitle.${type.name}';
        final uniqueName = FileOperationService.makeUniqueName(
          desiredName,
          namesExcludingSelf,
        );
        final newPath = destDirPath.isEmpty
            ? uniqueName
            : '$destDirPath/$uniqueName';

        final renamed = await fileIoApi.renameFile(container, oldPath, newPath);
        // Saving on would leave the old item beside a second one under the new
        // name. A change of case only is different: where names ignore case the
        // rename can be refused, and writing the new name replaces the same file.
        if (!renamed && oldName.toLowerCase() != uniqueName.toLowerCase()) {
          return null;
        }
        finalPath = newPath;
        renamedFrom = oldPath;
      }

      final fields = isNew
          ? {...fieldMap, ...?customFields}
          : _mergeFields(existing, fieldMap, customFields);
      _applyLoginExtras(fields, extraWebsites, removedPasskeys);
      final item = (existing ?? VaultItem.create(type, newTitle)).copyWithFields(
        fields,
        newTitle,
        newHiddenFields: hiddenFields,
        newAttachments: attachments,
      );

      final ok = await ref
          .read(vaultItemsServiceProvider)
          .saveItem(container, finalPath, item);

      // A rename stands even if the save after it failed.
      if (ok || renamedFrom != null) {
        VaultItemsChangedSignal.notify(container, paths: [?renamedFrom, finalPath]);
      }

      return ok ? finalPath : null;
    } finally {
      if (ref.mounted) {
        state = VaultItemEditState(
          isContainerLocked: state.isContainerLocked,
          saving: false,
        );
      }
    }
  }
}
