import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/api/vault_engine_types.dart' show KeyfileRef;
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/services/session_lock_hooks.dart';
import 'package:vaultexplorer/core/theme/app_theme.dart';

/// The "keyfiles" picker card — backs unlock sheets, container config, and creation flows.
class KeyfilesPicker extends ConsumerWidget {
  final List<KeyfileRef> keyfiles;
  final bool picking;
  final FutureOr<void> Function() onPick;
  final ValueChanged<KeyfileRef> onRemove;
  final bool enabled;
  final bool addEnabled;

  const KeyfilesPicker({
    super.key,
    required this.keyfiles,
    required this.picking,
    required this.onPick,
    required this.onRemove,
    this.enabled = true,
    this.addEnabled = true,
  });

  Future<void> _pickWithLockHeld(WidgetRef ref) async {
    Future<void> pick() async => await onPick();
    final lock = ref.read(sessionLockHooksProvider);
    await (lock == null ? pick() : lock.withLockSuppression(pick));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = context.colors;
    final textTheme = context.typography;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.insert_drive_file_outlined,
                size: AppIconSize.small,
                color: cs.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.keyfilesOptionalLabel,
                  style: textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
               FilledButton.tonalIcon(
                onPressed: (enabled && addEnabled && !picking)
                    ? () => _pickWithLockHeld(ref)
                    : null,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  backgroundColor: cs.surfaceContainerHighest,
                  foregroundColor: cs.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                icon: picking
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add_rounded, size: AppIconSize.small),
                label: Text(
                  context.l10n.addFile,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (keyfiles.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: keyfiles
                  .map(
                    (k) => InputChip(
                      avatar: Icon(
                        Icons.description_outlined,
                        size: 16,
                        color: cs.primary,
                      ),
                      label: Text(
                        k.displayName,
                        style: textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onDeleted: enabled ? () => onRemove(k) : null,
                      deleteIconColor: cs.error,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        side: BorderSide.none,
                      ),
                      backgroundColor: cs.surfaceContainerHighest,
                    ),
                  )
                  .toList(),
            ),
          ]
        ],
      ),
    );
  }
}
