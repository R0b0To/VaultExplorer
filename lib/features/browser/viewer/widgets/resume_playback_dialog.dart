import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';

class ResumePlaybackDialog {
  const ResumePlaybackDialog._();

  /// Shows the "continue from [position]?" prompt with a "don't ask again"
  /// checkbox. Returns `null` if the dialog was dismissed without picking
  /// either button -- the caller starts over and ignores the checkbox.
  /// Otherwise returns the button choice plus whether "don't ask again" was
  /// checked at the moment it was pressed, so the caller can remember that
  /// choice (Resume -> always, Start over -> never).
  static Future<({bool resume, bool dontAskAgain})?> show(
    BuildContext context, {
    required String position,
  }) async {
    bool dontAskAgain = false;
    final resume = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          title: Text(ctx.l10n.resumePlaybackPromptTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ctx.l10n.resumePlaybackPromptMessage(position)),
              const SizedBox(height: 16),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => setDialogState(() => dontAskAgain = !dontAskAgain),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: dontAskAgain,
                          onChanged: (val) => setDialogState(
                            () => dontAskAgain = val ?? false,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          ctx.l10n.dontAskAgain,
                          style: Theme.of(ctx).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx, false),
              child: Text(ctx.l10n.resumePlaybackStartOver),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogCtx, true),
              child: Text(ctx.l10n.resumePlaybackResume),
            ),
          ],
        ),
      ),
    );
    if (resume == null) return null;
    return (resume: resume, dontAskAgain: dontAskAgain);
  }
}
