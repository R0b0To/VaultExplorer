import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/hold_trigger.dart';
import 'package:vaultexplorer/features/decoy/vault_title_hold.dart';

/// Confirms turning Mask Mode on, once the person has done the hold that gets
/// them back out of it. The real gesture has no visible affordance and the
/// disguise can't reach the Mask Mode switch, so a misread instruction would
/// lock them out. Resolves to false when cancelled or dismissed.
Future<bool> showMaskUnlockPracticeDialog(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => const _MaskUnlockPracticeDialog(),
  );
  return confirmed ?? false;
}

class _MaskUnlockPracticeDialog extends StatefulWidget {
  const _MaskUnlockPracticeDialog();

  @override
  State<_MaskUnlockPracticeDialog> createState() =>
      _MaskUnlockPracticeDialogState();
}

class _MaskUnlockPracticeDialogState extends State<_MaskUnlockPracticeDialog>
    with SingleTickerProviderStateMixin {
  // The same timer and duration as HiddenVaultTrigger, so what passes here
  // passes on the disguise too.
  late final _hold = HoldTrigger(
    duration: kVaultTitleHoldDuration,
    onComplete: _succeed,
  );

  late final _progress = AnimationController(
    vsync: this,
    duration: kVaultTitleHoldDuration,
    // Without this, "remove animations" shortens the bar to a fraction of a
    // second while the hold still takes the full duration.
    animationBehavior: AnimationBehavior.preserve,
  );

  bool _done = false;

  void _press() {
    if (_done) return;
    _hold.start();
    unawaited(_progress.forward(from: 0));
  }

  void _release() {
    if (_done) return;
    _hold.cancel();
    _progress.reset();
  }

  void _succeed() {
    unawaited(HapticFeedback.heavyImpact());
    _progress.value = 1;
    setState(() => _done = true);
  }

  @override
  void dispose() {
    _hold.dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final titleLabel = context.l10n.filesTabLabel;

    return AlertDialog(
      scrollable: true,
      title: Text(context.l10n.enableDiscreteModeTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(context.l10n.enableDiscreteModeMessage),
          const SizedBox(height: 12),
          Text(
            context.l10n.maskPracticePrompt(titleLabel),
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          // A stand-in for the disguise's top bar.
          GestureDetector(
            key: const ValueKey('maskPracticeTitle'),
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => _press(),
            onTapUp: (_) => _release(),
            onTapCancel: _release,
            child: Material(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            titleLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: cs.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          _done
                              ? Icons.check_circle_rounded
                              : Icons.arrow_drop_down_rounded,
                          size: 22,
                          color: cs.primary,
                        ),
                      ],
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _progress,
                    builder: (_, _) => LinearProgressIndicator(
                      value: _progress.value,
                      minHeight: 4,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _done
                ? context.l10n.maskPracticeDone
                : context.l10n.maskPracticeNote,
            style: textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(context.l10n.cancel),
        ),
        TextButton(
          onPressed: _done ? () => Navigator.pop(context, true) : null,
          child: Text(context.l10n.enable),
        ),
      ],
    );
  }
}
