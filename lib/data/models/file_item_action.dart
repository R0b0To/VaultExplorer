import 'package:material_ui/material_ui.dart';
import 'package:vaultexplorer/data/models/keyboard_shortcut_bindings.dart';
import 'package:vaultexplorer/l10n/generated/app_localizations.dart';

/// An action offered for a file or folder, in the item actions sheet and in
/// the selection bar's overflow menu.
///
/// The declaration order is the default order. It is chosen so that, with
/// nothing customised, both surfaces list their actions exactly as they did
/// before this was configurable. [goToLocation] and [copyPath] came later:
/// the first leads (it is what a search result's menu is opened for), the
/// second sits with the other utility rows just above [delete]. [info] was
/// fixed at the bottom of every menu before it became orderable, so it is
/// last (in a group of its own) to keep that default.
///
/// In the item sheet an action is either one of the *quick* actions, laid out
/// as a horizontal row of icon-over-label buttons, or a list row. Which
/// actions are quick is the user's choice (see [defaultQuickActions] and
/// [maxQuickActions]); every action works in either place.
enum FileItemAction {
  goToLocation,
  openInNewTab,
  openInNewWindow,
  extract,
  openWith,
  share,
  editImage,
  editVideo,
  editAudio,
  editMetadata,
  rename,
  copy,
  move,
  archive,
  exportToDevice,
  encrypt,
  decrypt,
  docProvider,
  syncSettings,
  pin,
  bookmark,
  copyPath,
  delete,
  info;

  /// The actions in the item sheet's quick row until the user changes it.
  static const Set<FileItemAction> defaultQuickActions = {
    FileItemAction.share,
    FileItemAction.copy,
    FileItemAction.move,
    FileItemAction.delete,
  };

  /// The key that does this in the file list on a desktop, written with Ctrl
  /// for the primary modifier, or null where there is none.
  String? get shortcut => switch (this) {
    FileItemAction.rename => 'F2',
    FileItemAction.copy => 'Ctrl+C',
    FileItemAction.move => 'Ctrl+X',
    FileItemAction.delete => 'Del',
    _ => null,
  };

  /// The live key label for this action under [bindings], or null if none or
  /// unbound.
  String? shortcutIn(
    KeyboardShortcutBindings bindings, {
    required bool isMac,
  }) {
    final action = switch (this) {
      FileItemAction.rename => ShortcutAction.browserRename,
      FileItemAction.copy => ShortcutAction.browserCopy,
      FileItemAction.move => ShortcutAction.browserCut,
      FileItemAction.delete => ShortcutAction.browserDelete,
      _ => null,
    };
    return action == null ? null : bindings.tooltipLabel(action, isMac: isMac);
  }

  /// How many actions the quick row can hold. Each button needs at least
  /// 48dp, so this many still fit on a 360dp-wide phone.
  static const int maxQuickActions = 5;

  /// Visual group of a list row in the item sheet. A small gap separates two
  /// neighbouring rows of different groups, which reproduces the original
  /// grouping while the order is the default one and degrades gracefully
  /// when the user mixes groups. The numbers follow the default order.
  int get group => switch (this) {
    FileItemAction.goToLocation ||
    FileItemAction.openInNewTab ||
    FileItemAction.openInNewWindow => 0,
    FileItemAction.extract => 1,
    FileItemAction.openWith ||
    FileItemAction.share ||
    FileItemAction.editImage ||
    FileItemAction.editVideo ||
    FileItemAction.editAudio ||
    FileItemAction.editMetadata => 2,
    FileItemAction.rename ||
    FileItemAction.copy ||
    FileItemAction.move ||
    FileItemAction.archive => 3,
    FileItemAction.exportToDevice ||
    FileItemAction.encrypt ||
    FileItemAction.decrypt ||
    FileItemAction.docProvider ||
    FileItemAction.syncSettings => 4,
    FileItemAction.pin ||
    FileItemAction.bookmark ||
    FileItemAction.copyPath => 5,
    FileItemAction.delete => 6,
    FileItemAction.info => 7,
  };

  IconData get icon => switch (this) {
    FileItemAction.goToLocation => Icons.folder_open_rounded,
    FileItemAction.openInNewTab => Icons.tab_rounded,
    FileItemAction.openInNewWindow => Icons.launch_rounded,
    FileItemAction.extract => Icons.unarchive_outlined,
    FileItemAction.openWith => Icons.open_in_new_rounded,
    FileItemAction.share => Icons.share_rounded,
    FileItemAction.editImage => Icons.edit_outlined,
    FileItemAction.editVideo => Icons.content_cut_rounded,
    FileItemAction.editAudio => Icons.graphic_eq_rounded,
    FileItemAction.editMetadata => Icons.sell_outlined,
    FileItemAction.rename => Icons.drive_file_rename_outline_rounded,
    FileItemAction.copy => Icons.copy_rounded,
    FileItemAction.move => Icons.cut_rounded,
    FileItemAction.archive => Icons.archive_outlined,
    FileItemAction.exportToDevice => Icons.drive_folder_upload_rounded,
    FileItemAction.encrypt => Icons.lock_outline_rounded,
    FileItemAction.decrypt => Icons.lock_open_rounded,
    FileItemAction.docProvider => Icons.folder_shared_outlined,
    FileItemAction.syncSettings => Icons.sync_rounded,
    FileItemAction.pin => Icons.push_pin_rounded,
    FileItemAction.bookmark => Icons.star_rounded,
    FileItemAction.copyPath => Icons.link_rounded,
    FileItemAction.delete => Icons.delete_outline_rounded,
    FileItemAction.info => Icons.info_outline_rounded,
  };

  /// Label used in the settings list. Reuses the strings the menus already
  /// show; actions whose menu label flips with state (pin/unpin, ...) use
  /// their neutral form.
  String getLocalizedLabel(AppLocalizations l10n) => switch (this) {
    FileItemAction.goToLocation => l10n.goToLocationAction,
    FileItemAction.openInNewTab => l10n.browserTabOpenInNewTab,
    FileItemAction.openInNewWindow => l10n.browserTabOpenInNewWindow,
    FileItemAction.extract => l10n.extract,
    FileItemAction.openWith => l10n.openWithAppAction,
    FileItemAction.share => l10n.shareAction,
    FileItemAction.editImage => l10n.editImageAction,
    FileItemAction.editVideo => l10n.videoEditorEditAction,
    FileItemAction.editAudio => l10n.audioEditorEditAction,
    FileItemAction.editMetadata => l10n.editMetadataAction,
    FileItemAction.rename => l10n.renameAction,
    FileItemAction.copy => l10n.copy,
    FileItemAction.move => l10n.moveAction,
    FileItemAction.archive => l10n.archiveSelectionAction,
    FileItemAction.exportToDevice => l10n.exportToDeviceAction,
    FileItemAction.encrypt => l10n.cryptoDirectionEncrypt,
    FileItemAction.decrypt => l10n.cryptoDirectionDecrypt,
    FileItemAction.docProvider => l10n.exposeAsDocumentProviderMenu,
    FileItemAction.syncSettings => l10n.autoSyncMenuAction,
    FileItemAction.pin => l10n.pinAction,
    FileItemAction.bookmark => l10n.bookmarkAction,
    FileItemAction.copyPath => l10n.copyPathAction,
    FileItemAction.delete => l10n.delete,
    FileItemAction.info => l10n.fileInfoAction,
  };

  String toJson() => name;

  static FileItemAction? fromJson(String? value) {
    for (final a in FileItemAction.values) {
      if (a.name == value) return a;
    }
    return null;
  }
}
