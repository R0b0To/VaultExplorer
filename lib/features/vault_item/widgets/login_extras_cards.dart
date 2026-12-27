import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/core/extensions/l10n_extension.dart';
import 'package:vaultexplorer/core/utils/format_utils.dart';
import 'package:vaultexplorer/core/widgets/common_widgets.dart';
import 'package:vaultexplorer/data/models/login_extras.dart';

/// The passkeys of a login in the editor. Websites create them, so the only
/// thing to do with one here is to remove it.
class PasskeyCard extends StatelessWidget {
  final List<LoginPasskey> passkeys;
  final ValueChanged<LoginPasskey> onRemove;

  const PasskeyCard({super.key, required this.passkeys, required this.onRemove});

  @override
  Widget build(BuildContext context) => AppCard.rows(
        dividerIndent: 16,
        children: [
          for (final passkey in passkeys)
            ListTile(
              leading: const Icon(Icons.key_rounded),
              title: Text(
                passkey.relyingParty.isEmpty ? context.l10n.fieldPasskey : passkey.relyingParty,
              ),
              subtitle: passkey.username.isEmpty ? null : Text(passkey.username),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => onRemove(passkey),
                tooltip: context.l10n.remove,
              ),
            ),
        ],
      );
}

/// The files attached to an item, each with one action.
class AttachmentCard extends StatelessWidget {
  final List<ItemAttachment> attachments;
  final IconData actionIcon;
  final String actionTooltip;
  final ValueChanged<ItemAttachment> onAction;

  const AttachmentCard({
    super.key,
    required this.attachments,
    required this.actionIcon,
    required this.actionTooltip,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) => AppCard.rows(
        dividerIndent: 16,
        children: [
          for (final attachment in attachments)
            ListTile(
              leading: const Icon(Icons.attach_file_rounded),
              title: Text(attachment.name, maxLines: 2, overflow: TextOverflow.ellipsis),
              subtitle: Text(formatBytes(attachment.size)),
              trailing: IconButton(
                icon: Icon(actionIcon),
                onPressed: () => onAction(attachment),
                tooltip: actionTooltip,
              ),
            ),
        ],
      );
}
